import 'package:flutter/material.dart';
import 'package:food_app/model/cart_item.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/order_success_screen.dart';
import 'package:food_app/service/auth_service.dart';
import 'package:food_app/service/cart_service.dart';
import 'package:food_app/service/order_service.dart';
import 'package:google_fonts/google_fonts.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> items;
  final double totalBill;
  final UserModel user;
  const CheckoutScreen({
    super.key,
    required this.items,
    required this.totalBill,
    required this.user,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final OrderService _orderService = OrderService();
  final CartService _cartService = CartService();
  bool _isLoading = false;
  TextEditingController _address = TextEditingController();
  TextEditingController _phone = TextEditingController();
  double deliveryFee = 2.50;
  double get subtotal {
    return widget.items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }
  double get finalTotal => subtotal + deliveryFee;

  @override
  void initState() {
    super.initState();
    String formatAddress = AuthService().formatAddress(widget.user.address);
    _address = TextEditingController(text: formatAddress);
    _phone = TextEditingController(text: widget.user.phone);
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> placeOrder() async {
    setState(() {
      _isLoading = true;
    });
    try {
      String orderId = await _orderService.placeOrder(
        widget.user.uid,
        widget.items,
        finalTotal,
        _address.text,
        _phone.text,
      );
      await _cartService.clearCart(widget.user.uid);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderSuccessScreen(user: widget.user, orderId: orderId),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order Placed Successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.white, body: myBody());
  }

  Widget myBody() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Summary', style: GoogleFonts.nunito(fontSize: 30)),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.pink,
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            Expanded(
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "${item.name} x ${item.quantity}",
                            style: GoogleFonts.nunito(fontSize: 18),
                          ),
                        ),
                        Text(
                          '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                          style: GoogleFonts.nunito(fontSize: 18),
                        ),
                      ],
                    );
                  },
                  separatorBuilder: (ctx, i) => SizedBox(height: 10),
                  itemCount: widget.items.length,
                ),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold),),
                Text('\$${subtotal.toStringAsFixed(2)}', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold))
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Delivery Fee: ', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold),),
                Text('\$${deliveryFee.toStringAsFixed(2)}', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold))
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Delivery Time: ', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold),),
                Text('35-40 mins', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold))
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total:',
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${finalTotal.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            TextField(
              controller: _address,
              decoration: InputDecoration(
                labelText: "Address",
                
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),

            TextField(
              controller: _phone,
              decoration: InputDecoration(
                labelText: "Phone",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent
                ),
                onPressed: _isLoading ? null : placeOrder,
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Place Order",
                        style: GoogleFonts.nunito(fontSize: 18, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
