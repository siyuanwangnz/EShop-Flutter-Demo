import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.brand,
    required this.category,
    required this.price,
    required this.countInStock,
    required this.rating,
    required this.numReviews,
  });

  final String id;
  final String name;
  final String image;
  final String description;
  final String brand;
  final String category;
  final double price;
  final int countInStock;
  final double rating;
  final int numReviews;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['_id'] ?? json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    image: (json['image'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    brand: (json['brand'] ?? '').toString(),
    category: (json['category'] ?? '').toString(),
    price: (json['price'] as num?)?.toDouble() ?? 0,
    countInStock: (json['countInStock'] as num?)?.toInt() ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    numReviews: (json['numReviews'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    image,
    description,
    brand,
    category,
    price,
    countInStock,
    rating,
    numReviews,
  ];
}
