import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  bool _isLoading = false;
  String _errorMessage = '';

  String? get token => _token;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fungsi Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners(); // Memberi tahu UI untuk menampilkan animasi Loading

    try {
      String tokenData = await ApiService().login(email, password);
      _token = tokenData;
      
      // Menyimpan token ke penyimpanan lokal HP (seperti Local Storage di web)
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', tokenData);
      
      _isLoading = false;
      notifyListeners();
      return true; // Login sukses
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false; // Login gagal
    }
  }

  // Fungsi Cek Sesi (Agar user tidak perlu login terus menerus)
  Future<void> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    notifyListeners();
  }

  // Fungsi Logout
  Future<void> logout() async {
    _token = null;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token'); // Menghapus token dari memori HP
    notifyListeners();
  }

  // --- FUNGSI REGISTER BARU ---
  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      bool isSuccess = await ApiService().register(username, email, password);
      _isLoading = false;
      notifyListeners();
      return isSuccess;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}