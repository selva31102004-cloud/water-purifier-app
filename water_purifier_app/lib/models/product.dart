class Product {
  final String name;
  final String category;
  final int price;
  final String description;
  final String imageUrl;

  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.imageUrl = '',
  });

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        name: map['name'] as String,
        category: map['category'] as String,
        price: (map['price'] as num).toInt(),
        description: map['description'] as String,
        imageUrl: map['imageUrl'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
      };

  @override
  bool operator ==(Object other) => other is Product && other.name == name;

  @override
  int get hashCode => name.hashCode;
}