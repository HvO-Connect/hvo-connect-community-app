import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/notification_bar.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SubstanceCatalogImportSection extends StatefulWidget {
  const SubstanceCatalogImportSection({super.key});

  @override
  State<SubstanceCatalogImportSection> createState() =>
      _SubstanceCatalogImportSectionState();
}

class _SubstanceCatalogImportSectionState
    extends State<SubstanceCatalogImportSection> {
  static const String _templateAssetPath =
      'assets/files/substance_catalog_template.xlsx';

  bool _isDownloading = false;
  bool _isImporting = false;

  List<SubstanceCatalogImportRow> _rows = [];
  List<String> _errors = [];

  Future<void> _downloadTemplate() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      final byteData = await rootBundle.load(_templateAssetPath);
      final bytes = byteData.buffer.asUint8List();

      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'Substanzkatalog-Vorlage speichern',
        fileName: 'substance_catalog_template.xlsx',
        bytes: bytes,
      );

      if (savedPath == null) {
        return;
      }

      if (!mounted) return;

      InfoNotification(
        'Vorlage wurde bereitgestellt.',
      ).show(context);
    } catch (e, st) {
      AppLogger.e('Error downloading substance catalog template: $e\n$st');

      if (!mounted) return;

      ErrorNotification(
        'Vorlage konnte nicht heruntergeladen werden.',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Future<void> _pickAndReadXlsx() async {
    setState(() {
      _isImporting = true;
      _rows = [];
      _errors = [];
    });

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (file == null) {
        return;
      }

      if (!file.name.toLowerCase().endsWith('.xlsx')) {
        throw Exception('Nur XLSX-Dateien sind erlaubt.');
      }

      final Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        throw Exception('Datei konnte nicht gelesen werden.');
      }

      final parsedRows = _parseSubstanceCatalog(bytes);
      final errors = _validateRows(parsedRows);

      setState(() {
        _rows = parsedRows;
        _errors = errors;
      });

      if (!mounted) return;

      if (errors.isEmpty) {
        InfoNotification(
          'Substanzkatalog wurde gelesen.',
        ).show(context);
      } else {
        ErrorNotification(
          'Die Datei enthält Fehler.',
          Icons.error_outline,
        ).show(context);
      }

    } catch (e, st) {
      AppLogger.e('Error importing substance catalog: $e\n$st');

      if (!mounted) return;

      ErrorNotification(
        'XLSX-Datei konnte nicht gelesen werden.',
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  List<SubstanceCatalogImportRow> _parseSubstanceCatalog(Uint8List bytes) {
    final rows = _readXlsxSheetRows(
      bytes,
      sheetName: 'SubstanceCatalog',
    );

    if (rows.isEmpty) {
      return [];
    }

    final headers = rows.first.map((cell) => cell.trim()).toList();
    final result = <SubstanceCatalogImportRow>[];

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];

      if (_isEmptyStringRow(row)) {
        continue;
      }

      result.add(
        SubstanceCatalogImportRow(
          substanceId: _valueAt(row, headers, 'substance_id'),
          translationKey: _valueAt(row, headers, 'translation_key'),
          customName: _valueAt(row, headers, 'custom_name'),
          allowedDirections: _splitList(
            _valueAt(row, headers, 'allowed_directions'),
          ),
          active: _parseBool(
            _valueAt(row, headers, 'active'),
          ),
        ),
      );
    }

    return result;
  }

  List<String> _validateRows(List<SubstanceCatalogImportRow> rows) {
    final errors = <String>[];
    final seenIds = <String>{};

    if (rows.isEmpty) {
      errors.add('Die Datei enthält keine Substanzen.');
      return errors;
    }

    for (var i = 0; i < rows.length; i++) {
      final rowNumber = i + 2;
      final row = rows[i];

      final substanceId = row.substanceId.trim();
      final translationKey = row.translationKey.trim();
      final customName = row.customName.trim();

      if (substanceId.isEmpty) {
        errors.add('Zeile $rowNumber: substance_id fehlt.');
      }

      if (substanceId.isNotEmpty && !seenIds.add(substanceId)) {
        errors.add(
          'Zeile $rowNumber: substance_id ist doppelt: $substanceId.',
        );
      }

      if (translationKey.isEmpty && customName.isEmpty) {
        errors.add(
          'Zeile $rowNumber: translation_key oder custom_name muss gesetzt sein.',
        );
      }

      if (row.allowedDirections.isEmpty) {
        errors.add('Zeile $rowNumber: allowed_directions fehlt.');
      }

      for (final direction in row.allowedDirections) {
        if (direction != 'In' && direction != 'Out') {
          errors.add(
            'Zeile $rowNumber: Ungültige allowed_direction "$direction". Erlaubt sind In, Out oder In|Out.',
          );
        }
      }
    }

    return errors;
  }

  List<List<String>> _readXlsxSheetRows(
      Uint8List bytes, {
        required String sheetName,
      }) {
    final archive = ZipDecoder().decodeBytes(bytes);

    final sharedStrings = _readSharedStrings(archive);
    final worksheetPath = _findWorksheetPathByName(
      archive,
      sheetName,
    );

    final worksheetFile = _findArchiveFile(archive, worksheetPath);

    if (worksheetFile == null) {
      throw Exception('Worksheet-Datei "$worksheetPath" wurde nicht gefunden.');
    }

    final worksheetXml = utf8.decode(worksheetFile.readBytes()!);
    final document = XmlDocument.parse(worksheetXml);

    final result = <List<String>>[];

    for (final rowElement in document.findAllElements('row')) {
      final cellsByIndex = <int, String>{};
      var maxIndex = -1;
      var fallbackIndex = 0;

      for (final cellElement in rowElement.findElements('c')) {
        final ref = _getAttribute(cellElement, 'r');
        final columnIndex = ref == null || ref.isEmpty
            ? fallbackIndex
            : _columnIndexFromCellRef(ref);

        final value = _readCellValue(
          cellElement,
          sharedStrings,
        );

        cellsByIndex[columnIndex] = value;

        if (columnIndex > maxIndex) {
          maxIndex = columnIndex;
        }

        fallbackIndex++;
      }

      if (maxIndex < 0) {
        result.add([]);
        continue;
      }

      result.add(
        List.generate(
          maxIndex + 1,
              (index) => cellsByIndex[index] ?? '',
        ),
      );
    }

    return result;
  }

  List<String> _readSharedStrings(Archive archive) {
    final file = _findArchiveFile(archive, 'xl/sharedStrings.xml');

    if (file == null) {
      return [];
    }

    final xmlString = utf8.decode(file.readBytes()!);
    final document = XmlDocument.parse(xmlString);

    return document.findAllElements('si').map((si) {
      return si.findAllElements('t').map((t) => t.innerText).join();
    }).toList();
  }

  String _findWorksheetPathByName(
      Archive archive,
      String sheetName,
      ) {
    final workbookFile = _findArchiveFile(archive, 'xl/workbook.xml');

    if (workbookFile == null) {
      throw Exception('xl/workbook.xml wurde nicht gefunden.');
    }

    final workbookXml = utf8.decode(workbookFile.readBytes()!);
    final workbookDocument = XmlDocument.parse(workbookXml);

    String? relationId;

    for (final sheet in workbookDocument.findAllElements('sheet')) {
      final name = _getAttribute(sheet, 'name');

      if (name == sheetName) {
        relationId = _getAttribute(sheet, 'id');
        break;
      }
    }

    if (relationId == null || relationId.isEmpty) {
      throw Exception('Sheet "$sheetName" wurde nicht gefunden.');
    }

    final relsFile = _findArchiveFile(
      archive,
      'xl/_rels/workbook.xml.rels',
    );

    if (relsFile == null) {
      throw Exception('xl/_rels/workbook.xml.rels wurde nicht gefunden.');
    }

    final relsXml = utf8.decode(relsFile.readBytes()!);
    final relsDocument = XmlDocument.parse(relsXml);

    for (final relationship in relsDocument.findAllElements('Relationship')) {
      final id = _getAttribute(relationship, 'Id');

      if (id == relationId) {
        final target = _getAttribute(relationship, 'Target');

        if (target == null || target.isEmpty) {
          break;
        }

        if (target.startsWith('/')) {
          return target.substring(1);
        }

        if (target.startsWith('xl/')) {
          return target;
        }

        return 'xl/$target';
      }
    }

    throw Exception('Worksheet-Relation für "$sheetName" wurde nicht gefunden.');
  }

  String _readCellValue(
      XmlElement cellElement,
      List<String> sharedStrings,
      ) {
    final type = _getAttribute(cellElement, 't') ?? '';
    final rawValue = cellElement.getElement('v')?.innerText ?? '';

    if (type == 's') {
      final index = int.tryParse(rawValue);

      if (index == null || index < 0 || index >= sharedStrings.length) {
        return '';
      }

      return sharedStrings[index].trim();
    }

    if (type == 'inlineStr') {
      return cellElement.findAllElements('t').map((t) => t.innerText).join().trim();
    }

    if (type == 'b') {
      return rawValue == '1' ? 'true' : 'false';
    }

    return rawValue.trim();
  }

  ArchiveFile? _findArchiveFile(
      Archive archive,
      String path,
      ) {
    final normalizedPath = path.replaceAll('\\', '/');

    for (final file in archive) {
      if (file.name.replaceAll('\\', '/') == normalizedPath) {
        return file;
      }
    }

    return null;
  }

  String? _getAttribute(
      XmlElement element,
      String localName,
      ) {
    for (final attribute in element.attributes) {
      final name = attribute.name.toString();

      if (name == localName || name.split(':').last == localName) {
        return attribute.value;
      }
    }

    return null;
  }

  int _columnIndexFromCellRef(String cellRef) {
    final letters = cellRef.replaceAll(RegExp(r'[^A-Z]'), '');

    var result = 0;

    for (final codeUnit in letters.codeUnits) {
      result = result * 26 + (codeUnit - 64);
    }

    return result - 1;
  }

  String _valueAt(
      List<String> row,
      List<String> headers,
      String key,
      ) {
    final index = headers.indexOf(key);

    if (index == -1 || index >= row.length) {
      return '';
    }

    return row[index].trim();
  }

  List<String> _splitList(String value) {
    if (value.trim().isEmpty) {
      return [];
    }

    return value
        .split('|')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList();
  }

  bool _parseBool(String value) {
    return value.trim().toLowerCase() == 'true';
  }

  bool _isEmptyStringRow(List<String> row) {
    return row.every((cell) => cell.trim().isEmpty);
  }

  // The API can't store the catalog yet, so nothing is sent.
  void _sendToBackend() {
    InfoNotification(
      'Der Import ist noch nicht verfügbar.',
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasValidRows = _rows.isNotEmpty && _errors.isEmpty;

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.medication_liquid_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Vorlage herunterladen oder ausgefüllte XLSX-Datei lokal prüfen.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _isDownloading ? null : _downloadTemplate,
                  icon: _isDownloading
                      ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.download),
                  label: const Text('Vorlage Herunterladen'),
                ),
                ElevatedButton.icon(
                  onPressed: _isImporting ? null : _pickAndReadXlsx,
                  icon: _isImporting
                      ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.upload_file),
                  label: const Text('XLSX-Datei Hochladen'),
                ),
              ],
            ),
            if (_errors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Fehler',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              ..._errors.take(5).map(
                    (error) => Text(
                  '• $error',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
              if (_errors.length > 5)
                Text(
                  '… und ${_errors.length - 5} weitere Fehler.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
            ],
            if (_rows.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                hasValidRows
                    ? '${_rows.length} Einträge erkannt.'
                    : '${_rows.length} Einträge erkannt, aber mit Fehlern.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _rows.length > 100 ? 100 : _rows.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final row = _rows[index];

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        row.active
                            ? Icons.check_circle_outline
                            : Icons.block,
                        size: 20,
                      ),
                      title: Text(
                        row.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${row.substanceId} · ${row.allowedDirections.join('|')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),
              ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Es werden nur die ersten 100 Einträge angezeigt.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
            ],
            if (hasValidRows) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _sendToBackend,
                  icon: const Icon(Icons.data_object),
                  label: const Text('Daten übermitteln'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SubstanceCatalogImportRow {
  final String substanceId;
  final String translationKey;
  final String customName;
  final List<String> allowedDirections;
  final bool active;

  const SubstanceCatalogImportRow({
    required this.substanceId,
    required this.translationKey,
    required this.customName,
    required this.allowedDirections,
    required this.active,
  });

  String get displayName {
    if (translationKey.trim().isNotEmpty) {
      return translationKey;
    }

    return customName;
  }

  Map<String, dynamic> toJson() {
    return {
      'substanceId': substanceId,
      'translationKey': translationKey,
      'customName': customName,
      'allowedDirections': allowedDirections,
      'active': active,
    };
  }
}