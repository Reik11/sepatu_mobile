import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/shoe_model.dart';
import '../models/transaction_model.dart';

class ApiService {
  // Base URL dynamically resolves based on platform:
  // - Use localhost:8000 for Chrome Web Browser
  // - Use 10.0.2.2:8000 for Android Emulator
  static String get baseUrl => kIsWeb ? 'http://localhost:8000/api' : 'http://192.168.248.248:8000/api';

  /**
   * Fetch shoes from Laravel REST API.
   */
  static Future<List<ShoeModel>> fetchShoes({String? search, String? category}) async {
    try {
      String urlString = '$baseUrl/shoes';
      List<String> params = [];
      if (search != null && search.isNotEmpty) params.add('search=$search');
      if (category != null && category != 'All') params.add('category=$category');
      
      if (params.isNotEmpty) {
        urlString += '?' + params.join('&');
      }

      final response = await http.get(Uri.parse(urlString));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> shoeList = data['data'];
          return shoeList.map((item) => ShoeModel.fromJson(item)).toList();
        }
      }
      throw Exception('Gagal memuat katalog sepatu');
    } catch (e) {
      print('Error fetchShoes: $e');
      rethrow;
    }
  }

  /**
   * User registration.
   */
  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  /**
   * User login.
   */
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  /**
   * Submit transaction to API, including payment proof image file.
   */
  static Future<Map<String, dynamic>> submitTransaction({
    required String name,
    required String phone,
    required String address,
    required String courier,
    double? latitude,
    double? longitude,
    required double totalPrice,
    int? userId,
    required File receiptFile,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/transactions'));
      
      // Text Fields
      request.fields['customer_name'] = name;
      request.fields['customer_phone'] = phone;
      request.fields['shipping_address'] = address;
      request.fields['shipping_courier'] = courier;
      request.fields['total_price'] = totalPrice.toString();
      
      if (latitude != null) request.fields['latitude'] = latitude.toString();
      if (longitude != null) request.fields['longitude'] = longitude.toString();
      if (userId != null) request.fields['user_id'] = userId.toString();
      
      // JSON items array
      request.fields['items'] = json.encode(items);

      // Attach file
      String extension = receiptFile.path.split('.').last.toLowerCase();
      MediaType mediaType = MediaType('image', extension == 'png' ? 'png' : 'jpeg');
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'payment_proof',
          receiptFile.path,
          contentType: mediaType,
        )
      );

      // Send Request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return json.decode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Gagal mengirim transaksi: $e'};
    }
  }

  /**
   * Fetch transaction histories.
   */
  static Future<List<TransactionModel>> fetchUserTransactions(int userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/transactions/user/$userId'));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> txList = data['data'];
          return txList.map((item) => TransactionModel.fromJson(item)).toList();
        }
      }
      throw Exception('Gagal memuat riwayat transaksi');
    } catch (e) {
      print('Error fetchUserTransactions: $e');
      rethrow;
    }
  }
}
