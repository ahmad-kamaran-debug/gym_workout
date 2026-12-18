
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseStorage {
  static const String _key = 'purchased_workouts';

  // Save purchased workouts
  static Future<void> savePurchases(
    List<Map<String, dynamic>> purchases,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final String data = jsonEncode(purchases);

    await prefs.setString(_key, data);
  }

  // Load purchased workouts
  static Future<List<Map<String, dynamic>>> loadPurchases() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(_key);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  // Clear all purchased workouts
  static Future<void> clearPurchases() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}
