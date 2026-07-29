import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isGuest = false;
  int? _userId;
  String? _userName;
  String? _userEmail;
  List<TransactionModel> _transactions = [];
  bool _isLoadingTransactions = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  int? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoadingTransactions => _isLoadingTransactions;

  /**
   * Log in user.
   */
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await ApiService.login(email, password);
    
    if (response['status'] == 'success') {
      _isLoggedIn = true;
      _isGuest = false;
      _userId = response['data']['id'];
      _userName = response['data']['name'];
      _userEmail = response['data']['email'];
      
      // Save session to SharedPreferences (Internal Storage)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', _userId!);
      await prefs.setString('userName', _userName!);
      await prefs.setString('userEmail', _userEmail!);
      
      notifyListeners();
      
      // Load user transactions
      fetchTransactions();
    }
    return response;
  }

  /**
   * Register user.
   */
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    return await ApiService.register(name, email, password);
  }

  /**
   * Enable guest session.
   */
  void loginAsGuest() {
    _isLoggedIn = false;
    _isGuest = true;
    _userId = null;
    _userName = 'Tamu (Guest)';
    _userEmail = 'guest@solesteps.com';
    _transactions = [];
    notifyListeners();
  }

  /**
   * Fetch order history for the active user.
   */
  Future<void> fetchTransactions() async {
    if (_userId == null) return;
    
    _isLoadingTransactions = true;
    notifyListeners();
    
    try {
      _transactions = await ApiService.fetchUserTransactions(_userId!);
    } catch (e) {
      print('Gagal mengambil data transaksi: $e');
    } finally {
      _isLoadingTransactions = false;
      notifyListeners();
    }
  }

  /**
   * Reset session on logout.
   */
  void logout() async {
    _isLoggedIn = false;
    _isGuest = false;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _transactions = [];
    notifyListeners();
    
    // Clear session from SharedPreferences (Internal Storage)
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('userEmail');
  }

  /**
   * Try auto-login by restoring session from SharedPreferences.
   */
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userId')) return false;

    _userId = prefs.getInt('userId');
    _userName = prefs.getString('userName');
    _userEmail = prefs.getString('userEmail');
    _isLoggedIn = true;
    _isGuest = false;
    
    notifyListeners();
    
    // Load user transactions in background
    fetchTransactions();
    return true;
  }
}
