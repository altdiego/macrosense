import 'dart:convert';
import 'package:http/http.dart' as http;

class BarcodeResult {
  final String name;
  final String? brand;
  final int caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final String? category;

  BarcodeResult({
    required this.name,
    this.brand,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.category,
  });
}

class BarcodeService {
  static const _baseUrl = 'https://world.openfoodfacts.org/api/v0/product';

  static Future<BarcodeResult?> lookup(String barcode) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$barcode.json'),
        headers: {'User-Agent': 'MacroSense/1.0 (Android)'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return null;

      final data = json.decode(response.body) as Map<String, dynamic>;
      if (data['status'] != 1) return null;

      final product = data['product'] as Map<String, dynamic>? ?? {};
      final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};

      final name = product['product_name'] as String? ?? '';
      final brand = product['brands'] as String?;

      if (name.isEmpty) return null;

      final calories = _parseInt(nutriments, 'energy-kcal_100g') ??
          _parseInt(nutriments, 'energy_100g');
      if (calories == null || calories <= 0) return null;

      final protein = _parseDouble(nutriments, 'proteins_100g');
      final carbs = _parseDouble(nutriments, 'carbohydrates_100g');
      final fat = _parseDouble(nutriments, 'fat_100g');
      final category = product['categories'] as String?;

      return BarcodeResult(
        name: name,
        brand: brand,
        caloriesPer100g: calories,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fatPer100g: fat,
        category: category,
      );
    } catch (_) {
      return null;
    }
  }

  static int? _parseInt(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString());
  }

  static double _parseDouble(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v == null) return 0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}