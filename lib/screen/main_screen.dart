import 'package:flutter/material.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/account_tab.dart';
import 'package:food_app/screen/cart_tab.dart';
import 'package:food_app/screen/home_tab.dart';
import 'package:food_app/screen/order_tab.dart';
import 'package:google_fonts/google_fonts.dart';

class MainScreen extends StatefulWidget {
  final UserModel? user;
  final int initialIndex;
  const MainScreen({super.key, required this.user, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      HomeTab(user: widget.user),
      CartTab(user: widget.user),
      OrderTab(user: widget.user),
      AccountTab(user: widget.user),
    ];
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: GoogleFonts.nunito(
          textStyle: TextStyle(fontSize: 12),
        ),
        unselectedLabelStyle: GoogleFonts.nunito(
          textStyle: TextStyle(fontSize: 13),
        ),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Cart",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: "Order"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
