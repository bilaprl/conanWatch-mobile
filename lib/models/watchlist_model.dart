class WatchlistModel {
  final String id;
  final String movieId;
  final String status;

  WatchlistModel({
    required this.id,
    required this.movieId,
    required this.status,
  });

  // Fungsi sakti untuk mengubah JSON dari Backend menjadi Objek Flutter
  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['_id'] ?? '',
      movieId: json['movieId'] ?? '',
      status: json['status'] ?? 'pending',
    );
  }
}
