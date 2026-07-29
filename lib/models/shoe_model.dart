class ShoeModel {
  final int id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final List<int> sizes;
  final String imageUrl;
  final String description;
  final int stock;

  ShoeModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.sizes,
    required this.imageUrl,
    required this.description,
    required this.stock,
  });

  factory ShoeModel.fromJson(Map<String, dynamic> json) {
    // Parse sizes array safely
    List<int> parsedSizes = [];
    if (json['sizes'] != null) {
      if (json['sizes'] is List) {
        parsedSizes = (json['sizes'] as List).map((val) {
          if (val is int) return val;
          if (val is double) return val.toInt();
          return int.tryParse(val.toString()) ?? 0;
        }).where((val) => val != 0).toList();
      } else if (json['sizes'] is String) {
        try {
          String sizesStr = json['sizes'].toString().replaceAll('[', '').replaceAll(']', '');
          parsedSizes = sizesStr.split(',')
              .map((val) => int.tryParse(val.trim()) ?? 0)
              .where((val) => val != 0)
              .toList();
        } catch (_) {}
      }
    }

    return ShoeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      sizes: parsedSizes,
      imageUrl: json['image_url'] ?? '',
      description: json['description'] ?? '',
      stock: json['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'price': price,
      'sizes': sizes,
      'image_url': imageUrl,
      'description': description,
      'stock': stock,
    };
  }
}
