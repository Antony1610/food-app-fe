import 'package:flutter/material.dart';
import 'package:food_app/model/user.dart';

class AccountTab extends StatefulWidget {
  final UserModel? user;
  const AccountTab({super.key, required this.user});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}