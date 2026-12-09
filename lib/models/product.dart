class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.description,
    required this.price,
    required this.currency,
    required this.image,
    required this.specs,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    name: json['name'] as String,
    category: json['category'] as String,
    subtitle: json['subtitle'] as String,
    description: json['description'] as String,
    price: json['price'] as int,
    currency: json['currency'] as String,
    image: json['image'] as String,
    specs: Map.unmodifiable(Map<String, String>.from(json['specs'] as Map)),
  );

  final int id;
  final String name;
  final String category;
  final String subtitle;
  final String description;
  final int price;
  final String currency;
  final String image;
  final Map<String, String> specs;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'subtitle': subtitle,
    'description': description,
    'price': price,
    'currency': currency,
    'image': image,
    'specs': specs,
  };
}

String formatPrice(int value, String currency) {
  final grouped = value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '$grouped $currency';
}
