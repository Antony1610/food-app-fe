import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_app/model/cart_item.dart';

class CartService{
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void> updateCartItem(String uid, CartItem item) async {
    final _docRef = _db.collection('users').doc(uid).collection('cart').doc(item.foodId.toString());
    final docSnapshot = await _docRef.get();
    if (docSnapshot.exists){
      Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
      int currentQuantity = data['quantity'] ?? 0;
      int newQuantity = currentQuantity + item.quantity;
      String? newNote = item.note ?? "";

      await _docRef.update({'quantity' : newQuantity, 'note' : newNote});
    }else{
      await _docRef.set(item.toJson());
    }
  }

  Future<void> removeCartItem(String uid, int foodId) async {
    await _db.collection('users').doc(uid).collection('cart').doc(foodId.toString()).delete();
  }
  Stream<List<CartItem>> getCart(String uid){
    return _db.collection('users').doc(uid).collection('cart').snapshots().map((e){
      return e.docs.map((doc){
        return CartItem.fromJson(doc.data());
      }).toList();
    });
  }
  Future<void> clearCart(String uid) async {
    var collection = _db.collection('users').doc(uid).collection('cart');
    var snapshot = await collection.get();
    for (var doc in snapshot.docs){
      await doc.reference.delete();
    }
  }
}