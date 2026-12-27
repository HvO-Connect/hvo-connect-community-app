import 'dart:async';

import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/sharing/protocol_share_models.dart';
import 'package:app/src/sharing/protocol_share_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Button that opens the share dialog. Hidden if sharing is not available.
class ProtocolShareButton extends StatefulWidget {
  final String protocolId;
  final ProtocolShareService? service;

  const ProtocolShareButton({super.key, required this.protocolId, this.service});

  @override
  State<ProtocolShareButton> createState() => _ProtocolShareButtonState();
}

class _ProtocolShareButtonState extends State<ProtocolShareButton> {
  late final ProtocolShareService _service = widget.service ?? ProtocolShareService();
  bool _enabled = false;

  @override
  void initState() {
    super.initState();
    _service.getConfig().then((config) {
      if (mounted) setState(() => _enabled = config.enabled);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: IconButton(
        icon: const Icon(Icons.share_outlined, size: 32),
        tooltip: AppLocalizations.of(context)!.shareProtocol,
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => ProtocolShareDialog(protocolId: widget.protocolId, service: _service),
        ),
      ),
    );
  }
}

String shareFailureText(AppLocalizations l, ShareFailure failure) {
  switch (failure) {
    case ShareFailure.disabled:
      return l.shareErrorDisabled;
    case ShareFailure.notAllowed:
      return l.shareErrorNotAllowed;
    case ShareFailure.notApproved:
      return l.shareErrorNotApproved;
    case ShareFailure.tooManyActive:
      return l.shareErrorTooMany;
    case ShareFailure.pdfUnavailable:
      return l.shareErrorPdfUnavailable;
    case ShareFailure.forbidden:
      return l.shareErrorForbidden;
    case ShareFailure.network:
      return l.shareErrorNetwork;
    case ShareFailure.unknown:
      return l.shareErrorUnknown;
  }
}

class _ShareView {
  final ProtocolShareSummary summary;
  final StoredShareCode? stored;

  const _ShareView(this.summary, this.stored);
}

// Shows the active shares of a protocol.
// The user can create and revoke shares here.
class ProtocolShareDialog extends StatefulWidget {
  final String protocolId;
  final ProtocolShareService service;
  final DateTime Function()? now;

  const ProtocolShareDialog({super.key, required this.protocolId, required this.service, this.now});

  @override
  State<ProtocolShareDialog> createState() => _ProtocolShareDialogState();
}

class _ProtocolShareDialogState extends State<ProtocolShareDialog> {
  static const _refreshEvery = 30;

  List<_ShareView> _shares = const [];
  // Shares whose QR code is currently shown.
  final Set<String> _qrVisible = {};
  ShareConfig _config = ShareConfig.disabled;
  bool _loading = true;
  bool _busy = false;
  ShareFailure? _failure;
  Timer? _ticker;
  int _ticks = 0;

  DateTime get _now => (widget.now ?? DateTime.now)().toUtc();

  @override
  void initState() {
    super.initState();
    _init();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    final config = await widget.service.getConfig();
    if (mounted) setState(() => _config = config);
    await _reload();
  }

  Future<void> _reload() async {
    try {
      await widget.service.purgeExpiredCodes();
      final active = await widget.service.listActive(widget.protocolId);
      final views = <_ShareView>[];
      for (final summary in active) {
        views.add(_ShareView(summary, await widget.service.storedCode(summary.id)));
      }
      if (!mounted) return;
      setState(() {
        _shares = views;
        _loading = false;
        _failure = null;
      });
    } on ShareException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failure = e.failure;
        });
      }
    }
  }

  void _onTick() {
    if (!mounted) return;
    _ticks++;
    final alive = _shares.where((s) => s.summary.expiresAt.isAfter(_now)).toList();
    if (alive.length != _shares.length) {
      setState(() => _shares = alive);
    } else {
      setState(() {});
    }
    if (_ticks % _refreshEvery == 0 && !_busy) _reload();
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await widget.service.create(widget.protocolId);
      await _reload();
    } on ShareException catch (e) {
      if (mounted) setState(() => _failure = e.failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _revoke(_ShareView view) async {
    setState(() => _busy = true);
    try {
      await widget.service.revoke(widget.protocolId, view.summary.id);
      if (mounted) {
        SuccessNotification(AppLocalizations.of(context)!.shareRevoked).show(context);
      }
      await _reload();
    } on ShareException catch (e) {
      if (mounted) setState(() => _failure = e.failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    InfoNotification(AppLocalizations.of(context)!.shareCopied).show(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l.shareProtocol),
      content: SizedBox(
        width: 460,
        child: _loading
            ? const SizedBox(height: 96, child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_shares.isEmpty)
                      Text(l.shareIntro(_config.validityMinutes, _config.maxDownloads)),
                    if (_failure != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          shareFailureText(l, _failure!),
                          key: const Key('share-error'),
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                    for (final view in _shares) _buildShare(context, l, view),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.shareClose)),
        FilledButton.icon(
          key: const Key('share-create'),
          onPressed: (_busy || _loading || !_config.enabled) ? null : _create,
          icon: _busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.add_link),
          label: Text(_shares.isEmpty ? l.shareCreate : l.shareCreateAnother),
        ),
      ],
    );
  }

  Widget _buildShare(BuildContext context, AppLocalizations l, _ShareView view) {
    final theme = Theme.of(context);
    final s = view.summary;
    final remaining = s.expiresAt.difference(_now);
    final mono = theme.textTheme.headlineMedium?.copyWith(
      fontFamily: 'monospace',
      fontWeight: FontWeight.bold,
      letterSpacing: 2,
    );

    Widget labelled(String label, Widget value, {String? copyText, Key? copyKey}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Row(
                children: [
                  Expanded(child: value),
                  if (copyText != null)
                    IconButton(
                      key: copyKey,
                      icon: const Icon(Icons.copy),
                      tooltip: l.shareCopy,
                      onPressed: () => _copy(copyText),
                    ),
                ],
              ),
            ],
          ),
        );

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            labelled(l.shareIdentifierLabel, SelectableText(s.kennung, style: mono),
                copyText: s.kennung, copyKey: const Key('copy-kennung')),
            if (view.stored != null) ...[
              labelled(l.shareCodeLabel,
                  SelectableText(formatShareCode(view.stored!.code), key: const Key('share-code'), style: mono),
                  copyText: view.stored!.code, copyKey: const Key('copy-code')),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l.shareCodeSeparateHint,
                    style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
              ),
              labelled(l.shareLinkLabel, SelectableText(view.stored!.link),
                  copyText: view.stored!.link, copyKey: const Key('copy-link')),
              _buildQr(context, l, s.id, view.stored!.link),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(l.shareCodeUnavailable,
                    key: const Key('code-unavailable'),
                    style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
              ),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(l.shareExpiresIn(formatRemainingTime(remaining)), key: const Key('share-countdown')),
                ),
                Text(l.shareRemainingDownloads(s.remainingDownloads), key: const Key('share-remaining')),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('revoke-${s.id}'),
                onPressed: _busy ? null : () => _revoke(view),
                icon: const Icon(Icons.link_off),
                label: Text(l.shareRevoke),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // QR code of the link. The access code is not included.
  // Always dark on white, so scanners can read it.
  Widget _buildQr(BuildContext context, AppLocalizations l, String shareId, String link) {
    final visible = _qrVisible.contains(shareId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            key: Key('toggle-qr-$shareId'),
            onPressed: () => setState(() => visible ? _qrVisible.remove(shareId) : _qrVisible.add(shareId)),
            icon: Icon(visible ? Icons.visibility_off_outlined : Icons.qr_code_2),
            label: Text(visible ? l.shareHideQr : l.shareShowQr),
          ),
          if (visible) ...[
            Center(
              child: Container(
                key: Key('share-qr-$shareId'),
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: QrImageView(
                  data: link,
                  size: 220,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                  dataModuleStyle:
                      const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.shareQrHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }
}
