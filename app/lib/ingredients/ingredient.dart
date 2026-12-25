import 'package:flutter/foundation.dart';

/// Units allowed by evals/schema.json.
const ingredientUnits = ['unidade', 'g', 'kg', 'ml', 'l', 'embalagem'];

@immutable
class Ingredient {
  const Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
    this.confidence = 1,
  });

  /// Below this, the user has to confirm the ingredient.
  static const confidenceThreshold = 0.7;

  final String name;
  final double amount;
  final String unit;
  final double confidence;

  bool get needsConfirmation => confidence < confidenceThreshold;

  /// Edited or confirmed by the user, so there is no doubt left.
  Ingredient confirmed({String? name, double? amount, String? unit}) =>
      Ingredient(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        unit: unit ?? this.unit,
      );

  String get quantityLabel {
    final number = formatAmount(amount);
    return switch (unit) {
      'unidade' => number,
      'embalagem' => '$number emb.',
      _ => '$number $unit',
    };
  }
}

/// Portuguese decimal comma, without a trailing ",0".
String formatAmount(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString().replaceAll('.', ',');

/// Accepts "1,5" and "1.5". Null when it is not a positive number.
double? parseAmount(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite && value > 0 ? value : null;
}
