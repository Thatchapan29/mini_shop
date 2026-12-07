
class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final String thumbnail;

  const Product({
    required this.id,
    required this.title,
    this.description = '',
    this.category = '',
    required this.price,
    this.rating = 0,
    this.thumbnail = '',
  });

  // แปลง JSON เป็น Dart Object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      thumbnail: json['thumbnail'] as String? ?? '',
    );
  }

  // แปลง Dart Object เป็น JSON
  Map<String, dynamic> toJson() => {
    'title': title,
    'price': price,
    'category': category,
  };
}
