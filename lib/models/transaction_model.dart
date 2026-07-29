import 'shoe_model.dart';

class TransactionModel {
  final int id;
  final String customerName;
  final String customerPhone;
  final String shippingAddress;
  final String shippingCourier;
  final double? latitude;
  final double? longitude;
  final double totalPrice;
  final String status;
  final String paymentProof;
  final String createdAt;
  final List<TransactionItemModel> items;

  TransactionModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.shippingAddress,
    required this.shippingCourier,
    this.latitude,
    this.longitude,
    required this.totalPrice,
    required this.status,
    required this.paymentProof,
    required this.createdAt,
    required this.items,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    List<TransactionItemModel> parsedItems = [];
    if (json['items'] != null && json['items'] is List) {
      parsedItems = (json['items'] as List)
          .map((item) => TransactionItemModel.fromJson(item))
          .toList();
    }

    return TransactionModel(
      id: json['id'] ?? 0,
      customerName: json['customer_name'] ?? '',
      customerPhone: json['customer_phone'] ?? '',
      shippingAddress: json['shipping_address'] ?? '',
      shippingCourier: json['shipping_courier'] ?? '',
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
      status: json['status'] ?? 'pending',
      paymentProof: json['payment_proof'] ?? '',
      createdAt: json['created_at'] ?? '',
      items: parsedItems,
    );
  }
}

class TransactionItemModel {
  final int id;
  final int shoeSize;
  final int quantity;
  final double price;
  final ShoeModel? shoe;

  TransactionItemModel({
    required this.id,
    required this.shoeSize,
    required this.quantity,
    required this.price,
    this.shoe,
  });

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      id: json['id'] ?? 0,
      shoeSize: json['shoe_size'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      shoe: json['shoe'] != null ? ShoeModel.fromJson(json['shoe']) : null,
    );
  }
}
