import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_app/model/cart_item.dart';
import 'package:food_app/model/order.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<String> placeOrder(String uid, List<CartItem> items, double totalBill, String address, String phone) async {
    try{
      DocumentReference orderRef = await _db.collection('users').doc(uid).collection('orders').doc();
      List<Map<String, dynamic>> itemsMap = items.map((item) {
        return {
          'foodId' : item.foodId,
          'name' : item.name,
          'image' : item.image,
          'price' : item.price,
          'quantity' : item.quantity,
          'note' : item.note ?? '',
        };
      }
    ).toList();
    Map<String, dynamic> orderData = {
      'orderId' : orderRef.id,
      'userId' : uid,
      'totalBill' : totalBill,
      'status' : 'Pending',
      'orderDate' : FieldValue.serverTimestamp(),
      'items' : itemsMap,
      'deliveryAddress': address,
      'phoneNumber': phone,
    };
    await orderRef.set(orderData);
    return orderRef.id;
    } catch (e){
      rethrow;
    }
  }
  Stream<List<OrderModel>> getMyOrder(String uid){
    return _db.collection('users').doc(uid).collection('orders').orderBy('orderDate').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromSnapShot(doc)).toList();
    });
  } 
}