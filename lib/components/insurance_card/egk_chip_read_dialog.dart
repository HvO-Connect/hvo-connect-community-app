import 'dart:async';

import 'package:app/components/app_logger.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

import 'egk_chip_data.dart';
import 'egk_chip_reader.dart';
import 'insurance_card_scan_result.dart';

// Waits for the card and reads its chip.
// Returns the values, or null on cancel.
class EgkChipReadDialog extends StatefulWidget {
  final EgkChipReader? reader;
  final Duration pollInterval;

  const EgkChipReadDialog({super.key, this.reader, this.pollInterval = const Duration(seconds: 1)});

  @override
  State<EgkChipReadDialog> createState() => _EgkChipReadDialogState();
}

class _EgkChipReadDialogState extends State<EgkChipReadDialog> {
  // If reading takes longer than this, a card is in the reader.
  static const Duration _readingAfter = Duration(milliseconds: 300);

  late final EgkChipReader _reader = widget.reader ?? EgkChipReader();
  EgkChipError _waitingFor = EgkChipError.noCard;
  EgkChipError? _stoppedBy;
  bool _reading = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  Future<void> _run() async {
    while (!_closed) {
      final readingTimer = Timer(_readingAfter, () {
        if (!_closed) setState(() => _reading = true);
      });
      try {
        final result = egkChipResult(await _reader.read());
        readingTimer.cancel();
        if (_closed || !mounted) return;
        Navigator.of(context).pop<InsuranceCardScanResult>(result);
        return;
      } on EgkChipException catch (e) {
        readingTimer.cancel();
        if (_closed) return;
        if (e.error == EgkChipError.noCard || e.error == EgkChipError.noReader) {
          setState(() {
            _reading = false;
            _waitingFor = e.error;
          });
          await Future.delayed(widget.pollInterval);
          continue;
        }
        _stop(e.error);
        return;
      } on FormatException {
        readingTimer.cancel();
        if (!_closed) _stop(EgkChipError.failed);
        return;
      }
    }
  }

  void _stop(EgkChipError error) {
    AppLogger.w('eGK chip: read stopped ($error)');
    setState(() {
      _reading = false;
      _stoppedBy = error;
    });
  }

  void _retry() {
    setState(() {
      _stoppedBy = null;
      _waitingFor = EgkChipError.noCard;
    });
    _run();
  }

  String _message(AppLocalizations l10n, EgkChipError error) => switch (error) {
    EgkChipError.noCard => l10n.egkChipInsertCard,
    EgkChipError.noReader => l10n.egkChipNoReader,
    EgkChipError.permissionDenied => l10n.egkChipPermissionDenied,
    EgkChipError.notEgk => l10n.egkChipNotEgk,
    EgkChipError.unsupportedReader => l10n.egkChipUnsupportedReader,
    EgkChipError.authRequired => l10n.egkChipAuthRequired,
    EgkChipError.failed => l10n.egkChipFailed,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stoppedBy = _stoppedBy;
    return AlertDialog(
      key: const Key('egk-chip-read-dialog'),
      title: Text(l10n.egkChipTitle),
      content: stoppedBy != null
          ? Text(
              _message(l10n, stoppedBy),
              key: const Key('egk-chip-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          : Row(
              children: [
                const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
                const SizedBox(width: 16),
                Expanded(child: Text(_reading ? l10n.egkChipReading : _message(l10n, _waitingFor))),
              ],
            ),
      actions: [
        TextButton(
          onPressed: () {
            _closed = true;
            Navigator.of(context).pop();
          },
          child: Text(l10n.cancel),
        ),
        if (stoppedBy != null) FilledButton(onPressed: _retry, child: Text(l10n.egkChipRetry)),
      ],
    );
  }
}
