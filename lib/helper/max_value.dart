import 'package:flutter/services.dart';

class MaxValueFormatter extends TextInputFormatter {
  final double maxValue;

  MaxValueFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final newNumber = double.tryParse(newValue.text);
    if (newNumber == null) return oldValue;

    if (newNumber > maxValue) {
      return oldValue; // reject typing
    }

    return newValue;
  }
}