import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class BaseDialog extends StatefulWidget {
  final String title;
  final dynamic content;
  final bool enableSearch;
  final bool Function(Widget widget, String query)? searchCriteria;
  final VoidCallback? onSave;
  final VoidCallback? onClose;
  final String? saveButtonText;

  const BaseDialog({
    super.key,
    required this.title,
    required this.content,
    this.enableSearch = false,
    this.searchCriteria,
    this.onSave,
    this.onClose,
    this.saveButtonText,
  });

  @override
  _BaseDialogState createState() => _BaseDialogState();
}

class _BaseDialogState extends State<BaseDialog> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isList = widget.content is List<Widget>;

    final filteredContent = isList && widget.enableSearch && widget.searchCriteria != null
        ? (widget.content as List<Widget>).where((widgetItem) {
      return widget.searchCriteria!(widgetItem, searchQuery);
    }).toList()
        : widget.content;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final dialogContent = Dialog(
      insetPadding: const EdgeInsets.all(16.0),
      child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 800, maxHeight: MediaQuery.of(context).size.height * 0.8,),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, kIsWeb ? 16 + bottomInset : 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.onClose != null)
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            const Divider(),

            if (widget.enableSearch && isList) ...[
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.search,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
            ],

            Flexible(
              child: isList
                  ? ListView(children: filteredContent as List<Widget>)
                  : SingleChildScrollView(child: filteredContent as Widget),
            ),

            if (widget.onSave != null)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(widget.saveButtonText ?? AppLocalizations.of(context)!.saveButton),
                  onPressed: widget.onSave,
                ),
              ),
          ],
        ),
      ),
    ),
    );

    return kIsWeb
        ? MediaQuery(
        data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero),
        child: dialogContent,
        )
        : dialogContent;
  }
}
