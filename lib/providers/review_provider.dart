import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';

class ReviewProvider with ChangeNotifier {
  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String _errorMessage = '';

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String get errorMessage => _errorMessage;

  Future<void> fetchReviews(String movieId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _reviews = await ApiService().getReviews(movieId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addReview(String movieId, int rating, String text, String token) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      ReviewModel newReview = await ApiService().addReview(movieId, rating, text, token);
      _reviews.insert(0, newReview); // Memasukkan review baru ke paling atas
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}