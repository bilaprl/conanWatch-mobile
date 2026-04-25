import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/watchlist_model.dart';
import '../models/review_model.dart'; // Tambahan baru

class ApiService {
  static const String baseUrl = 'https://conan-watch-backend.vercel.app/api';

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['token'];
    } else {
      throw Exception('Gagal Login: Pastikan email dan password benar!');
    }
  }

  Future<List<WatchlistModel>> getWatchlist(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/watchlist'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => WatchlistModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data: Status ${response.statusCode}');
    }
  }

  // --- 2 FUNGSI BARU UNTUK REVIEW ---
  Future<List<ReviewModel>> getReviews(String movieId) async {
    final response = await http.get(Uri.parse('$baseUrl/reviews/$movieId'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => ReviewModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil feed intelijen');
    }
  }

  // --- FUNGSI REGISTER BARU ---
  Future<bool> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/auth/register',
      ), // Pastikan endpoint ini sesuai dengan backend-mu (bisa juga /signup)
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true; // Berhasil daftar
    } else {
      throw Exception(
        'Gagal membuat identitas. Email mungkin sudah terdaftar.',
      );
    }
  }

  // --- FUNGSI UPDATE STATUS WATCHLIST ---
  Future<bool> updateWatchlistStatus(
    String id,
    String status,
    String token,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/watchlist/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Gagal mengupdate status di server pusat.');
    }
  }

  Future<ReviewModel> addReview(
    String movieId,
    int rating,
    String text,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/reviews/add'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'movieId': movieId,
        'username': 'Mobile Agent', // Identitas default dari Flutter
        'rating': rating,
        'text': text,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return ReviewModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengirim laporan ke server');
    }
  }

  // --- FUNGSI ADD TO WATCHLIST (Pastikan hanya ada SATU fungsi ini di dalam ApiService) ---
  Future<bool> addToWatchlist(String movieId, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/watchlist/add'), // Menggunakan rute yang benar
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'movieId': movieId, 'status': 'pending'}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      throw Exception(
        'Gagal menambahkan kasus. Server merespons dengan kode: ${response.statusCode}',
      );
    }
  }
}
