import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../models/purchase.dart';

class ApiService {
  // Base URL menggunakan JSONPlaceholder untuk simulasi
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  
  // 1️⃣ HTTP REQUEST #1: GET - Fetch Events
  static Future<List<EventModel>> fetchEvents() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        print('✅ HTTP GET /events - Success (${response.statusCode})');
        // Karena API dummy, kita return empty list
        // Nanti app akan fallback ke local data
        return [];
      } else {
        print('❌ HTTP GET /events - Failed (${response.statusCode})');
        return [];
      }
    } catch (e) {
      print('❌ HTTP GET /events - Error: $e');
      return [];
    }
  }

  // 2️⃣ HTTP REQUEST #2: POST - Submit Purchase
  static Future<bool> submitPurchase(Purchase purchase) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(purchase.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ HTTP POST /purchase - Success (${response.statusCode})');
        print('📦 Response: ${response.body}');
        return true;
      } else {
        print('❌ HTTP POST /purchase - Failed (${response.statusCode})');
        return false;
      }
    } catch (e) {
      print('❌ HTTP POST /purchase - Error: $e');
      return false;
    }
  }

  // 3️⃣ HTTP REQUEST #3: GET - Fetch Purchase History
  static Future<List<Purchase>> fetchPurchaseHistory() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        print('✅ HTTP GET /purchases - Success (${response.statusCode})');
        // Karena API dummy, return empty list
        // App akan pakai data local
        return [];
      } else {
        print('❌ HTTP GET /purchases - Failed (${response.statusCode})');
        return [];
      }
    } catch (e) {
      print('❌ HTTP GET /purchases - Error: $e');
      return [];
    }
  }

  // Helper: Test connection
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts/1'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}