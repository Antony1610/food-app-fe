import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_app/model/cart_item.dart';

class OrderModel {
  String orderId;
  String userId;
  double totalBill;
  String status;
  DateTime orderDate;
  List<CartItem> items;
  String deliveryAddress; 
  String phoneNumber;
  OrderModel({
    required this.orderId,
    required this.userId,
    required this.totalBill,
    required this.status,
    required this.orderDate,
    required this.items,
    required this.deliveryAddress,
    required this.phoneNumber
  });
  factory OrderModel.fromSnapShot(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      orderId: data['orderId'] ?? '',
      userId: data['userId'] ?? '',
      totalBill: (data['totalBill'] ?? 0).toDouble(),
      status: data['status'] ?? 'Pending',
      orderDate: data['orderDate'] != null
          ? (data['orderDate'] as Timestamp).toDate()
          : DateTime.now(),
      items:
          (data['items'] as List<dynamic>?)
              ?.map((item) => CartItem.fromJson(item))
              .toList() ??
          [],
      deliveryAddress: data['deliveryAddress'] ?? '', 
      phoneNumber: data['phoneNumber'] ?? '',
    );
  }
}
