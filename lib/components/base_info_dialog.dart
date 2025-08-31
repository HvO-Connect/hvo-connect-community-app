import 'package:flutter/material.dart';

class BaseInfoDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final VoidCallback onConfirm;

  const BaseInfoDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmText,
    required this.onConfirm,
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
          color: Theme.of(context).dialogBackgroundColor,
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

            Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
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

  const InfoIconButton({
    super.key,
    required this.dialogTitle,
    required this.dialogContent,
    this.confirmText = 'OK',
  });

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
          ),
        );
      },
    );
  }
}
