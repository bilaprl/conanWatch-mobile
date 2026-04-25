import 'package:flutter/material.dart';
import '../models/watchlist_model.dart';
import '../services/api_service.dart';

class WatchlistProvider with ChangeNotifier {
  List<WatchlistModel> _watchlist = [];

  // THREE-STATE UI VARIABLES (Syarat Wajib Dosen)
  bool _isLoading = false;
  bool _isError = false;
  String _errorMessage = '';

  List<WatchlistModel> get watchlist => _watchlist;
  bool get isLoading => _isLoading;
  bool get isError => _isError;
  String get errorMessage => _errorMessage;

  // --- FUNGSI MARK AS SOLVED ---
  Future<bool> markAsSolved(String id, String token) async {
    try {
      // 1. Update status ke server pusat (Vercel/MongoDB)
      bool isSuccess = await ApiService().updateWatchlistStatus(
        id,
        'solved',
        token,
      );

      if (isSuccess) {
        // 2. SOLUSI TERBAIK: Ambil ulang data terbaru dari server secara "diam-diam"
        // Kita tidak memakai _isLoading = true di sini agar layar tidak berkedip.
        // Ini menjamin aplikasi dan database pusat 100% sinkron dan menghindari error 'final'.
        _watchlist = await ApiService().getWatchlist(token);

        // 3. Beritahu UI untuk segera memperbarui tampilan (pindah ke tab SOLVED)
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // Fungsi Mengambil Data dari API saat pertama kali buka halaman
  Future<void> fetchWatchlist(String token) async {
    _isLoading = true;
    _isError = false;
    notifyListeners();

    try {
      // Memanggil data asli dari backend
      _watchlist = await ApiService().getWatchlist(token);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _isError = true;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // --- FUNGSI TRACK NEW CASE (ADD TO WATCHLIST) ---
  Future<bool> addCaseToWatchlist(String movieId, String token) async {
    try {
      bool isSuccess = await ApiService().addToWatchlist(movieId, token);
      if (isSuccess) {
        // Ambil ulang data dari server secara diam-diam agar UI otomatis update
        _watchlist = await ApiService().getWatchlist(token);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }
}
