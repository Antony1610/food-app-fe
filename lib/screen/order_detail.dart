import 'package:flutter/material.dart';
import 'package:food_app/model/order.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderDetail extends StatefulWidget {
  final OrderModel order;
  const OrderDetail({super.key, required this.order});

  @override
  State<OrderDetail> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<OrderDetail> {
  double get subtotal {
    return widget.order.items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: myBody());
  }

  Widget myBody() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Order Details",
                    style: GoogleFonts.nunito(fontSize: 26),
                  ),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.pinkAccent,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "Time: ${widget.order.orderDate.toString()}",
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Order ID",
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.order.orderId,
                    style: GoogleFonts.nunito(fontSize: 18),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "Delivery Address",
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on, color: Colors.pinkAccent, size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.order.deliveryAddress,
                      style: GoogleFonts.nunito(fontSize: 16),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "Order Summary",
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildSummary(widget.order),
              SizedBox(height: 20),
              _buildTotalBill(widget.order),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(OrderModel order) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey, blurRadius: 15, offset: Offset(0, 5)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final item = order.items[index];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${item.quantity}x",
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.pinkAccent,
                  fontSize: 16,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.name,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                (item.price * item.quantity).toStringAsFixed(2),
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        },
        separatorBuilder: (context, index) => Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Divider(height: 1),
        ),
        itemCount: order.items.length,
      ),
    );
  }

  Widget _buildTotalBill(OrderModel order) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Subtotal", style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.bold),),
            Text('${subtotal.toString()}\$', style: GoogleFonts.nunito(fontSize: 16),),
          ],
        ),
        SizedBox(height: 8,),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Delivery Fee", style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.bold),),
            Text('2.50', style: GoogleFonts.nunito(fontSize: 16),),
          ],
        ),
        SizedBox(height: 8,),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Total", style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.bold),),
            Text('${order.totalBill}\$', style: GoogleFonts.nunito(fontSize: 16),),
          ],
        ),
        SizedBox(height: 8,),
      ],
    );
  }
}
