import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/item.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:5000/api';
  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }


  static Future<List<Item>> getAllItems() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/items'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Item.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load items');
    }
  }

  static Future<void> addItem(Item item) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/items'),
      headers: _headers(),
      body: jsonEncode(item.toJson()),
    );
    if (response.statusCode != 201) { // 201 for Created
      throw Exception('Failed to add item');
    }
  }

  static Future<void> updateItem(int id, Item item) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/items/$id'),
      headers: _headers(),
      body: jsonEncode(item.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update item');
    }
  }

  static Future<void> deleteItem(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/items/$id'),
      headers: _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete item');
    }
  }

  static Future<void> updateStock(int id, int change, String transactionType) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/items/stock/$id'),
      headers: _headers(),
      body: jsonEncode({
        'change': change,
        'transactionType': transactionType,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update stock');
    }
  }

  static Future<List<dynamic>> getWeeklyReport() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/items/report/weekly'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to generate weekly report');
    }
  }

  static Future<List<dynamic>> getDailyIssuance() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/items/report/daily-issuance'),
      headers: _headers(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load daily issuance');
    }
  }

  static Future<List<dynamic>> getItemHistory(int id) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/items/$id/history'),
      headers: _headers(),
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Failed to load history');
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({ 'email': email, 'password': password }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Login failed');
  }

  static Future<void> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({ 'name': name, 'email': email, 'password': password }),
    );
    if (response.statusCode != 201) {
      throw Exception('Registration failed');
    }
  }

  static Map<String, String> _headers() {
    final base = { 'Content-Type': 'application/json' };
    if (_token != null) {
      return { ...base, 'Authorization': 'Bearer $_token' };
    }
    return base;
  }
}