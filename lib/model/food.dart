import 'dart:math';

class Food {
  int id;
  String name;
  String image;
  double price;
  double rating;
  int reviewCount;
  List<String> tags;
  String cuisine;
  List<String> mealType;

  Food({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.tags,
    required this.cuisine,
    required this.mealType,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    int id = json['id'];
    double generatedPrice;
    if (json['price'] != null) {
      generatedPrice = (json['price'] as num).toDouble();
    } else {
      var rng = Random(id); 
      generatedPrice = (2 + rng.nextInt(20)).toDouble(); 
    }

    return Food(
      id: id,
      name: json['name'],
      image: json['image'],
      price: generatedPrice,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      cuisine: json['cuisine'],
      mealType: List<String>.from(json['mealType'] ?? []),
    );
  }
}