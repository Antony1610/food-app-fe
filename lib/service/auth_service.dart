import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_app/model/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<UserModel?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final doc = await _db.collection("users").doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data() as Map<String, dynamic>, uid);
  }

  Future<UserModel?> getInformation() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection("users").doc(user.uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data() as Map<String, dynamic>, user.uid);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<UserModel?> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? birthDate,
    String? image,
    required Address address,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final user = UserModel(
      uid: uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone ?? "",
      birthDate: birthDate ?? "",
      image: image ?? "",
      address: address,
    );
    await _db.collection("users").doc(uid).set(user.toJson());
    return user;
  }

  String formatAddress(Address address) {
    List<String> parts = [];

    if (address.street.isNotEmpty) {
      parts.add(address.street);
    }
    if (address.ward.isNotEmpty) {
      parts.add(address.ward);
    }
    if (address.district.isNotEmpty) {
      parts.add(address.district);
    }
    if (address.city.isNotEmpty) {
      parts.add(address.city);
    }
    if (address.country.isNotEmpty) {
      parts.add(address.country);
    }

    // 2. Nối lại bằng dấu phẩy
    return parts.join(", ");
  }
}
