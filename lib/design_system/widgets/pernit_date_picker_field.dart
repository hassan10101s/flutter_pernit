import 'package:flutter/material.dart';

class PernitDatePickerField extends StatelessWidget {
  final String label;
  final String hint;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;
  final String? errorText;
  final String? clearLabel;

  const PernitDatePickerField({
    super.key,
    required this.label,
    required this.hint,
    this.selectedDate,
    required this.onDateSelected,
    this.errorText,
    this.clearLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          readOnly: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: const Icon(Icons.event_outlined),
            suffixIcon: selectedDate != null
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => onDateSelected(null),
                  )
                : null,
            errorText: errorText,
          ),
          controller: TextEditingController(
            text: selectedDate != null
                ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'
                : '',
          ),
          onTap: () async {
            FocusScope.of(context).unfocus();
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) {
              onDateSelected(date);
            }
          },
        ),
      ],
    );
  }
}
