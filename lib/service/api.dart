import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../models/purchase.dart';

class ApiService {
  // PENTING: 
  // - Pakai '10.0.2.2' jika kamu pakai Emulator Android.
  // - Pakai '127.0.0.1' jika kamu pakai Chrome (Web).
  // - Pakai IP Laptop (misal: '192.168.1.5') jika kamu pakai HP asli lewat WiFi.
  static const String baseUrl = 'http://127.0.0.1:8000/api'; 
  
  // ==========================================
  // 1. AUTH SECTION (POST)
  // ==========================================

  // HTTP POST: Login
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Accept': 'application/json'},
        body: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error Login: $e');
      return null;
    }
  }

  // HTTP POST: Signup/Register
  static Future<bool> signup(String name, String email, String password, String role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Accept': 'application/json'},
        body: {
          'name': name,
          'email': email,
          'password': password,
          'role': role, // Bisa diisi 'pengunjung' atau 'penyelenggara'
        },
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error Signup: $e');
      return false;
    }
  }

  // ==========================================
  // 2. EVENT SECTION (GET, POST, PUT, DELETE)
  // ==========================================

  // HTTP GET: Ambil List Event (Digunakan Pengunjung & Penyelenggara)
  static Future<List<EventModel>> fetchEvents() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/events'),
        headers: {'Accept': 'application/json'},
      );
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => EventModel.fromJson(data)).toList();
      }
      return [];
    } catch (e) {
      print('Error Fetch Events: $e');
      return [];
    }
  }

  // HTTP POST: Buat Event Baru (Penyelenggara)
  static Future<bool> createEvent(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/events'),
        headers: {'Accept': 'application/json'},
        body: data,
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error Create Event: $e');
      return false;
    }
  }

  // HTTP PUT: Update Event yang sudah ada (Penyelenggara)
  static Future<bool> updateEvent(dynamic id, Map<String, dynamic> data) async {
  try {
    final response = await http.put(
      Uri.parse('$baseUrl/events/$id'),
      headers: {'Accept': 'application/json'},
      body: data,
    );
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
  }

  // HTTP DELETE: Hapus Event (Penyelenggara)
  static Future<bool> deleteEvent(dynamic id) async {
  try {
    final response = await http.delete(
      Uri.parse('$baseUrl/events/$id'),
      headers: {'Accept': 'application/json'},
    );
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
  }

  // ==========================================
  // 3. PURCHASE SECTION (POST)
  // ==========================================

  // HTTP POST: Simpan Pembelian Tiket (Pengunjung)
  static Future<bool> submitPurchase(Purchase purchase) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/purchase'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: json.encode(purchase.toJson()),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error Submit Purchase: $e');
      return false;
    }
  }
}