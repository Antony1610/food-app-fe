import 'package:flutter/material.dart';
import 'package:food_app/model/cart_item.dart';
import 'package:food_app/model/food.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/service/cart_service.dart';
import 'package:google_fonts/google_fonts.dart';

class FoodDetail extends StatefulWidget {
  final Food food;
  final UserModel? user;
  const FoodDetail({super.key, required this.food, required this.user});
  @override
  State<FoodDetail> createState() => _FoodDetailState();
}

class _FoodDetailState extends State<FoodDetail> {
  int quantity = 1;
  bool _isLoading = false;
  TextEditingController noteCtrl = TextEditingController();
  Future<void> addToCart() async {
    setState(() {
      _isLoading = true;
    });
    CartItem item = CartItem(foodId: widget.food.id, name: widget.food.name, image: widget.food.image, price: widget.food.price, quantity: quantity, note: noteCtrl.text);
    await CartService().updateCartItem(widget.user!.uid, item);
    try{
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Đã thêm ${widget.food.name} vào giỏ!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }catch (e){
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red),
        );
      }
    }finally{
      if(mounted){
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    double totalPrice = quantity * food.price;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Stack(
              children: [
                Image.network(
                  food.image,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.fastfood, size: 180),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.pink,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    food.name,
                    style: GoogleFonts.nunito(fontSize: 24),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '\$${food.price.toStringAsFixed(0)}',
                    style: GoogleFonts.nunito(fontSize: 20),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Note", style: GoogleFonts.nunito(fontSize: 20)),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText:
                          "Add a note for the restaurant (e.g. no chili, less ice, extra sauce).",
                      hintStyle: GoogleFonts.nunito(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        if (quantity > 1) quantity = quantity - 1;
                        totalPrice = quantity * food.price;
                      });
                    },
                    icon: Icon(Icons.remove, color: Colors.black),
                  ),
                ),

                Text('$quantity', style: GoogleFonts.nunito(fontSize: 18)),
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.pinkAccent,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        quantity = quantity + 1;
                        totalPrice = quantity * food.price;
                      });
                    },
                    icon: Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(12),
        margin: EdgeInsets.only(bottom: 20),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              _isLoading ? null : addToCart();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
              )
            ),
            child: Text(
              "Add to cart - $totalPrice",
              style: GoogleFonts.nunito(fontSize: 20, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
