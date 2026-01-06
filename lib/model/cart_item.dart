class CartItem {
  int foodId;
  String name;
  String image;
  double price;
  int quantity;
  String? note;

  CartItem({
    required this.foodId,
    required this.name,
    required this.image,
    required this.price,
    this.quantity = 1,
    this.note = '',
  });


  Map<String, dynamic> toJson() => {
        'foodId': foodId,
        'name': name,
        'image': image,
        'price': price,
        'quantity': quantity,
        'note': note,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        foodId: json['foodId'],
        name: json['name'],
        image: json['image'],
        price: (json['price'] as num).toDouble(),
        quantity: json['quantity'] ?? 1,
        note: json['note'] ?? '',
      );
}
