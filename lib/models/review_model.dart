class ReviewModel {
  final String id;
  final String username;
  final int rating;
  final String text;

  ReviewModel({
    required this.id,
    required this.username,
    required this.rating,
    required this.text,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id'] ?? '',
      username: json['username'] ?? 'Agen Rahasia',
      rating: json['rating'] ?? 5,
      text: json['text'] ?? '',
    );
  }
}