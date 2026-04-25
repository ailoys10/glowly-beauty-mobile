// lib/models/product_model.dart

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String imageUrl;
  final double? rating;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.imageUrl,
    this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: double.tryParse(json['price'].toString()) ?? 0.0,
        stock: int.tryParse(json['stock'].toString()) ?? 0,
        category: json['category'] ?? 'Uncategorized',
        imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
        rating: json['rating'] != null
            ? double.tryParse(json['rating'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category': category,
        'image_url': imageUrl,
      };

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? imageUrl,
    double? rating,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        price: price ?? this.price,
        stock: stock ?? this.stock,
        category: category ?? this.category,
        imageUrl: imageUrl ?? this.imageUrl,
        rating: rating ?? this.rating,
      );

  String get formattedPrice {
    final f = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $f';
  }

  bool get isAvailable => stock > 0;

  static const List<String> categories = [
    'Skincare',
    'Makeup',
    'Hair Care',
    'Body Care',
    'Fragrance',
    'Tools & Accessories',
  ];
}
