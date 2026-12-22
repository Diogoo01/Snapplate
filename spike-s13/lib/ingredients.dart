import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:http/http.dart' as http;

/// One ingredient, as defined by evals/schema.json.
class Ingredient {
  const Ingredient(this.name, this.amount, this.unit, this.confidence);

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    final quantity = json['quantity'] as Map<String, dynamic>;
    return Ingredient(
      json['name'] as String,
      quantity['amount'] as num,
      quantity['unit'] as String,
      (json['confidence'] as num).toDouble(),
    );
  }

  final String name;
  final num amount;
  final String unit;
  final double confidence;
}

class BackendException implements Exception {
  const BackendException(this.status, this.body);

  final int status;
  final String body;

  @override
  String toString() => 'HTTP $status: $body';
}

abstract interface class IngredientService {
  Future<List<Ingredient>> identify(
    Uint8List photo,
    String mimeType, {
    bool withAppCheck = true,
  });
}

/// Sample data for the browser: the Worker only accepts the Android app.
class SampleIngredientService implements IngredientService {
  const SampleIngredientService();

  @override
  Future<List<Ingredient>> identify(
    Uint8List photo,
    String mimeType, {
    bool withAppCheck = true,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      Ingredient('ovo', 6, 'unidade', 0.98),
      Ingredient('leite', 1, 'l', 0.95),
      Ingredient('queijo', 200, 'g', 0.55),
    ];
  }
}

/// The spike S12 Cloudflare Worker, protected by App Check (ADR-013).
class WorkerIngredientService implements IngredientService {
  const WorkerIngredientService();

  static final _url = Uri.parse(
    'https://snapplate-spike-api.snapplate-spike-api.workers.dev/identify',
  );

  @override
  Future<List<Ingredient>> identify(
    Uint8List photo,
    String mimeType, {
    bool withAppCheck = true,
  }) async {
    final token = withAppCheck
        ? await FirebaseAppCheck.instance.getLimitedUseToken()
        : null;
    final response = await http
        .post(
          _url,
          headers: {
            'Content-Type': 'text/plain',
            'X-Photo-Type': mimeType,
            'X-Firebase-AppCheck': ?token,
          },
          body: base64Encode(photo),
        )
        .timeout(const Duration(seconds: 60));
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode != 200) {
      throw BackendException(response.statusCode, text);
    }
    final json = jsonDecode(text) as Map<String, dynamic>;
    return [
      for (final item in json['ingredients'] as List)
        Ingredient.fromJson(item as Map<String, dynamic>),
    ];
  }
}
