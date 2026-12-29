import 'package:flutter/material.dart';

class StockDateField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool enabled;
  const StockDateField({
    super.key,
    required this.controller,
    required this.label,
    this.enabled = true,
  });
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final date = DateTime.tryParse(value.text);
          final local = MaterialLocalizations.of(context);
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: !enabled
                ? null
                : () async {
                    final selected = await showDatePicker(
                      context: context,
                      helpText: label,
                      initialDate: date ?? DateTime.now(),
                      firstDate: DateTime(
                        date != null && date.year < 1900 ? date.year : 1900,
                      ),
                      lastDate: DateTime(
                        date != null && date.year > 2200 ? date.year : 2200,
                        12,
                        31,
                      ),
                      initialEntryMode: DatePickerEntryMode.calendarOnly,
                    );
                    if (selected != null && context.mounted) {
                      controller.text = selected
                          .toIso8601String()
                          .split('T')
                          .first;
                    }
                  },
            child: InputDecorator(
              decoration: InputDecoration(
                enabled: enabled,
                labelText: label,
                prefixIcon: const Icon(Icons.calendar_month_outlined),
                suffixIcon: date == null
                    ? const Icon(Icons.expand_more)
                    : IconButton(
                        tooltip: local.deleteButtonTooltip,
                        onPressed: enabled ? controller.clear : null,
                        icon: const Icon(Icons.close),
                      ),
              ),
              child: Text(
                date == null
                    ? local.datePickerHelpText
                    : local.formatFullDate(date),
              ),
            ),
          );
        },
      );
}
