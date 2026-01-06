import 'package:flutter/material.dart';
import 'package:food_app/model/cart_item.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/checkout_screen.dart';
import 'package:food_app/service/cart_service.dart';
import 'package:google_fonts/google_fonts.dart';

class CartTab extends StatefulWidget {
  final UserModel? user;
  const CartTab({super.key, required this.user});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  final CartService _cartService = CartService();
  void changQuantity(CartItem item, isIncrement) {
    if (!isIncrement && item.quantity <= 1) {
      _cartService.removeCartItem(widget.user!.uid, item.foodId);
      return;
    }
    int changeAmout = isIncrement ? 1 : -1;
    CartItem tempItem = CartItem(
      foodId: item.foodId,
      name: item.name,
      image: item.image,
      price: item.price,
      quantity: changeAmout,
      note: item.note,
    );
    _cartService.updateCartItem(widget.user!.uid, tempItem);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: myBody());
  }

  Widget myBody() {
    return StreamBuilder<List<CartItem>>(
      stream: _cartService.getCart(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Text(
                "Your cart is empty",
                style: GoogleFonts.nunito(fontSize: 18),
              ),
            ),
          );
        }
        final cartList = snapshot.data;
        double totalBill = 0;
        for (var i in cartList!) {
          totalBill += (i.price * i.quantity);
        }
        return Scaffold(
          backgroundColor: Colors.white,
          body: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Cart', style: GoogleFonts.nunito(fontSize: 30)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order', style: GoogleFonts.nunito(fontSize: 24)),
                    TextButton(
                      onPressed: () {
                        _cartService.clearCart(widget.user!.uid);
                      },
                      child: Text(
                        'Clear all',
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          color: Colors.pinkAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [_buildCartItem(cartList)],
                    ),
                  ),
                ),
                _buildCheckoutButton(cartList ,totalBill),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartItem(List<CartItem> cartList) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: cartList.length,
      itemBuilder: (BuildContext context, int index) {
        final item = cartList[index];
        return Container(
          margin: EdgeInsets.only(bottom: 20),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey,
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: NetworkImage(item.image),
                    fit: BoxFit.cover,
                    onError: (exception, StackTrace) {},
                  ),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.nunito(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: GoogleFonts.nunito(fontSize: 16),
                    ),
                    if (item.note != null && item.note!.isNotEmpty)
                       Text(
                        "Note: ${item.note}",
                        style: GoogleFonts.nunito(fontSize: 14, color: Colors.grey),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              SizedBox(width: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () => changQuantity(item, false),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Icon(Icons.remove, color: Colors.grey, size: 16),
                    ),
                  ),

                  SizedBox(width: 10),
                  Text(
                    '${item.quantity}',
                    style: GoogleFonts.nunito(fontSize: 14),
                  ),

                  SizedBox(width: 10),
                  InkWell(
                    onTap: () => changQuantity(item, true),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCheckoutButton(List<CartItem> items,double totalBill) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.pinkAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(items: items, totalBill: totalBill, user: widget.user!)));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Next Step",
                style: GoogleFonts.nunito(fontSize: 15, color: Colors.white),
              ),
              SizedBox(width: 20),
              Text(
                "\$${totalBill.toStringAsFixed(2)}",
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
