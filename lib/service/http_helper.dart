// lib/services/http_helper.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class HttpHelper {
  // Singleton pattern
  static final HttpHelper _instance = HttpHelper._internal();
  factory HttpHelper() => _instance;
  HttpHelper._internal();

  // Base URL untuk semua request (bisa diganti sesuai kebutuhan)
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Helper untuk GET request
  static Future<Map<String, dynamic>> getRequest({
    required String endpoint,
    Map<String, String>? headers,
    BuildContext? context,
    String? successMessage,
    String? errorMessage,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // Show success snackbar jika ada context
        if (context != null && successMessage != null) {
          _showSnackbar(context, successMessage, Colors.green);
        }
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        if (context != null && errorMessage != null) {
          _showSnackbar(context, errorMessage, Colors.red);
        }
        return {'success': false, 'error': 'HTTP ${response.statusCode}'};
      }
    } catch (e) {
      if (context != null && errorMessage != null) {
        _showSnackbar(context, '$errorMessage: $e', Colors.red);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  // Helper untuk POST request
  static Future<Map<String, dynamic>> postRequest({
    required String endpoint,
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    BuildContext? context,
    String? successMessage,
    String? errorMessage,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (context != null && successMessage != null) {
          _showSnackbar(context, successMessage, Colors.green);
        }
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        if (context != null && errorMessage != null) {
          _showSnackbar(context, errorMessage, Colors.red);
        }
        return {'success': false, 'error': 'HTTP ${response.statusCode}'};
      }
    } catch (e) {
      if (context != null && errorMessage != null) {
        _showSnackbar(context, '$errorMessage: $e', Colors.red);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  // Helper untuk PUT request
  static Future<Map<String, dynamic>> putRequest({
    required String endpoint,
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    BuildContext? context,
    String? successMessage,
    String? errorMessage,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        if (context != null && successMessage != null) {
          _showSnackbar(context, successMessage, Colors.green);
        }
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        if (context != null && errorMessage != null) {
          _showSnackbar(context, errorMessage, Colors.red);
        }
        return {'success': false, 'error': 'HTTP ${response.statusCode}'};
      }
    } catch (e) {
      if (context != null && errorMessage != null) {
        _showSnackbar(context, '$errorMessage: $e', Colors.red);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  // Helper untuk DELETE request
  static Future<Map<String, dynamic>> deleteRequest({
    required String endpoint,
    Map<String, String>? headers,
    BuildContext? context,
    String? successMessage,
    String? errorMessage,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        if (context != null && successMessage != null) {
          _showSnackbar(context, successMessage, Colors.orange);
        }
        return {'success': true};
      } else {
        if (context != null && errorMessage != null) {
          _showSnackbar(context, errorMessage, Colors.red);
        }
        return {'success': false, 'error': 'HTTP ${response.statusCode}'};
      }
    } catch (e) {
      if (context != null && errorMessage != null) {
        _showSnackbar(context, '$errorMessage: $e', Colors.red);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  // Helper untuk menampilkan snackbar
  static void _showSnackbar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}