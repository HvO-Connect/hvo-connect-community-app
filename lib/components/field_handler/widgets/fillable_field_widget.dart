import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'base_field_widget.dart';

abstract class FillableFieldWidget extends BaseFieldWidget{
  bool ableToDeactivateMandatory;

  FillableFieldWidget({
    required super.id,
    required super.name,
    required super.mandatory,
    required this.ableToDeactivateMandatory,
    super.deactivateMandatory = false,
    required super.category,
  });

  Map<String, dynamic> toJson();

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]);

  Widget buildBaseFieldWidget(BuildContext context, Widget fieldContent, {Function(String)? onValueChange}) {
    final notifier = Provider.of<MandatoryStatusNotifier>(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: StatefulBuilder(builder: (context, setState){
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (ableToDeactivateMandatory)
                    Tooltip(
                      message: deactivateMandatory
                          ? AppLocalizations.of(context)!.activateMandatory
                          : AppLocalizations.of(context)!.deactivateMandatory,
                      child: Transform.scale(
                        scale: 1,
                        child: Switch(
                          value: !deactivateMandatory,
                          activeColor: Colors.red,
                          inactiveThumbColor: Colors.grey,
                          onChanged: (value) async {
                            setState(() {
                                deactivateMandatory = !deactivateMandatory;
                                final field = category.elements.firstWhere((field) => field.id == id);
                                field.deactivateMandatory = deactivateMandatory;
                                notifier.updateOneStatuses(category);
                              });
                            },
                        ),
                      ),
                    ),
                  if (ableToDeactivateMandatory)
                    const SizedBox(width: 4),
                  if (mandatory && !deactivateMandatory)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.mandatoryFieldIconTooltip,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              fieldContent,
            ],
          );
        }
        )
      ),
    );
  }
}