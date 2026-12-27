import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/field_catalog_loader.dart';
import 'package:app/components/http_request.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/db/database_service.dart';
import 'package:http/http.dart' as http;

// Returns the book to store, or null when the stored one is current.
Future<StoredCatalog?> syncAddressBook({
  required StoredCatalog? stored,
  required Future<String> Function() fetchVersion,
  required Future<String> Function() fetchBook,
}) async {
  final versionJson = jsonDecode(await fetchVersion());
  final version = versionJson is Map ? versionJson['version'] : null;
  if (version is! String) throw Exception('Adressliste: Version unlesbar.');
  if (stored?.version == version) return null;

  final body = await fetchBook();
  final book = AddressBook.tryParse(body);
  if (book == null) throw Exception('Adressliste unlesbar.');
  return StoredCatalog(version: book.version, json: body);
}

// Keeps the address book available offline.
class AddressBookLoader {
  static const String _boxName = 'address_book';
  static const String _key = 'book';

  static Future<AddressBook?>? _cached;
  static Future<void>? _inFlightRefresh;

  final HttpRequest _apiService = HttpRequest();

  // If the backend is not reachable, the stored list stays valid.
  Future<void> refresh() async {
    final running = _inFlightRefresh;
    if (running != null) return running;

    final refresh = _refreshInternal();
    _inFlightRefresh = refresh;
    try {
      await refresh;
    } catch (e) {
      AppLogger.w('AddressBookLoader: $e');
    } finally {
      _inFlightRefresh = null;
      _cached = null;
    }
  }

  Future<void> _refreshInternal() async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox(_boxName);

    final update = await syncAddressBook(
      stored: StoredCatalog.fromMap(await box.get(_key)),
      fetchVersion: () async =>
          (await _apiService.sendRequest(method: HttpMethod.GET, endpoint: '/address-book/version')).body,
      fetchBook: () async =>
          (await _apiService.sendRequest(method: HttpMethod.GET, endpoint: '/address-book')).body,
    );

    if (update != null) {
      await box.put(_key, update.toMap());
    }
  }

  Future<AddressBook?> getAddressBook() => _cached ??= _read();

  Future<AddressBook?> _read() async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox(_boxName);
      final json = StoredCatalog.fromMap(await box.get(_key))?.json;
      return json == null ? null : AddressBook.tryParse(json);
    } catch (e) {
      AppLogger.e('Error loading address book: $e');
      _cached = null;
      return null;
    }
  }
}

class AddressBookImportError {
  final int? line;
  final String? column;
  final String code;
  // Exceeded limit of characters, rows or bytes, else null.
  final int? limit;

  const AddressBookImportError({this.line, this.column, required this.code, this.limit});

  static AddressBookImportError? tryFromJson(dynamic json) {
    if (json is! Map || json['code'] is! String) return null;
    return AddressBookImportError(
      line: json['line'] is int ? json['line'] : null,
      column: json['column'] is String ? json['column'] : null,
      code: json['code'],
      limit: json['limit'] is int ? json['limit'] : null,
    );
  }
}

class AddressBookImportResult {
  final int count;
  // False when the file had exactly the current content.
  final bool changed;

  const AddressBookImportResult({required this.count, required this.changed});
}

// The file was rejected, nothing was saved.
class AddressBookImportException implements Exception {
  final List<AddressBookImportError> errors;

  const AddressBookImportException(this.errors);

  @override
  String toString() => 'AddressBookImportException(${errors.map((e) => e.code).join(', ')})';
}

AddressBookImportResult parseAddressBookImportResponse(int statusCode, String body) {
  final decoded = jsonDecode(body);
  if (statusCode == 200 && decoded is Map && decoded['count'] is int) {
    return AddressBookImportResult(count: decoded['count'], changed: decoded['changed'] != false);
  }
  if (statusCode == 400 && decoded is Map && decoded['errors'] is List) {
    throw AddressBookImportException(
      (decoded['errors'] as List).map(AddressBookImportError.tryFromJson).whereType<AddressBookImportError>().toList(),
    );
  }
  throw HttpException(statusCode, body);
}

class AddressBookService {
  static const int maxFileBytes = 1024 * 1024;

  // Replaces the whole address book. Throws when the file is rejected.
  Future<AddressBookImportResult> import(Uint8List bytes, String fileName) async {
    if (bytes.isEmpty) {
      throw const AddressBookImportException([AddressBookImportError(code: 'emptyFile')]);
    }
    if (bytes.length > maxFileBytes) {
      throw const AddressBookImportException([AddressBookImportError(code: 'fileTooLarge', limit: maxFileBytes)]);
    }

    final api = HttpRequest();
    final request = http.MultipartRequest('POST', await api.buildUrl('/address-book/import'))
      ..headers.addAll(await api.getHeaders())
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

    final response = await http.Response.fromStream(await request.send()).timeout(const Duration(seconds: 30));
    final result = parseAddressBookImportResponse(response.statusCode, response.body);

    await AddressBookLoader().refresh();
    return result;
  }
}

// Builds a readable error text with row and column.
String addressBookErrorText(AppLocalizations l10n, AddressBookImportError error) {
  final limit = error.limit?.toString() ?? '';
  final message = switch (error.code) {
    'emptyFile' => l10n.addressBookErrorEmptyFile,
    'fileTooLarge' => l10n.addressBookErrorFileTooLarge,
    'missingColumn' => l10n.addressBookErrorMissingColumn,
    'unknownColumn' => l10n.addressBookErrorUnknownColumn,
    'duplicateColumn' => l10n.addressBookErrorDuplicateColumn,
    'unterminatedQuote' => l10n.addressBookErrorUnterminatedQuote,
    'tooManyColumns' => l10n.addressBookErrorTooManyColumns,
    'required' => l10n.addressBookErrorRequired,
    'tooLong' => l10n.addressBookErrorTooLong(limit),
    'formula' => l10n.addressBookErrorFormula,
    'tooManyRows' => l10n.addressBookErrorTooManyRows(limit),
    _ => error.code,
  };

  final prefix = switch ((error.line, error.column)) {
    (final int line, final String column) => '${l10n.addressBookErrorLine(line)} – $column: ',
    (final int line, null) => '${l10n.addressBookErrorLine(line)}: ',
    (null, final String column) => '$column: ',
    _ => '',
  };
  return '$prefix$message';
}
