import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BaseInfoDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final VoidCallback onConfirm;
  final String? link;
  final String? linkText;
  final VoidCallback? onLinkPressed;

  const BaseInfoDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmText,
    required this.onConfirm,
    this.link,
    this.linkText,
    this.onLinkPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16.0),
    child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: DialogThemeData().backgroundColor,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (link != null && onLinkPressed != null)
                  TextButton.icon(
                    onPressed: onLinkPressed,
                    icon: const Icon(Icons.open_in_new),
                    label: Text(linkText ?? 'Learn More'),
                  ),
                if (link == null || onLinkPressed == null)
                  const SizedBox.shrink(),
                ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(

                  ),
                  child: Text(confirmText),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class InfoIconButton extends StatelessWidget {
  final String dialogTitle;
  final String dialogContent;
  final String confirmText;
  final String? link;
  final String? linkText;

  const InfoIconButton({
    super.key,
    required this.dialogTitle,
    required this.dialogContent,
    this.confirmText = 'OK',
    this.link,
    this.linkText,
  });

  Future<void> _openLink() async {
    if (link != null) {
      final uri = Uri.parse(link!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.info_outline_rounded, color: Colors.deepOrangeAccent, size: 25,),
      onPressed: () {
        showDialog(
          context: context,
          builder: (ctx) => BaseInfoDialog(
            title: dialogTitle,
            content: dialogContent,
            confirmText: confirmText,
            onConfirm: () => Navigator.of(ctx).pop(),
            link: link,
            linkText: linkText,
            onLinkPressed: link != null ? _openLink : null,
          ),
        );
      },
    );
  }
}
