import 'package:flutter/material.dart';
import 'package:food_app/model/order.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/order_detail.dart';
import 'package:food_app/service/order_service.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderTab extends StatefulWidget {
  final UserModel? user;
  const OrderTab({super.key, required this.user});

  @override
  State<OrderTab> createState() => _OrderTabState();
}

class _OrderTabState extends State<OrderTab> {
  final List<String> _statusList = ["All", "Pending", "Delivered", "Cancelled"];
  String _selectedStatus = "All";
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: myBody());
  }

  Widget myBody() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('My Order', style: GoogleFonts.nunito(fontSize: 30)),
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
            _buildFilterBar(),
            SizedBox(height: 20),
            Expanded(child: _buildOrderCard()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final status = _statusList[index];
          final isSelected = _selectedStatus == status;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedStatus = status;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.pink : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: isSelected
                    ? null
                    : Border.all(color: Colors.grey.shade300),
              ),
              child: Center(
                child: Text(
                  status,
                  style: GoogleFonts.nunito(
                    color: isSelected ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (ctx, i) => SizedBox(width: 10),
        itemCount: _statusList.length,
      ),
    );
  }

  Widget _buildOrderCard() {
    return StreamBuilder<List<OrderModel>>(
      stream: OrderService().getMyOrder(widget.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Something went wrong"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 60, color: Colors.grey[300]),
              ],
            ),
          );
        }
        final orders = snapshot.data;
        final filteredOrders = orders?.where((order) {
          if (_selectedStatus == "All") return true;
          return order.status == _selectedStatus;
        }).toList();

        if (filteredOrders!.isEmpty) {
          return Center(
            child: Text(
              "No $_selectedStatus orders",
              style: GoogleFonts.nunito(color: Colors.grey),
            ),
          );
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildSingleOrder(order);
          },
          separatorBuilder: (ctx, i) => SizedBox(height: 15),
          itemCount: orders!.length,
        );
      },
    );
  }

  Widget _buildSingleOrder(OrderModel order) {
    Color statusColor = Colors.grey;
    if (order.status == "Pending") {
      statusColor = Colors.orange;
    } else if (order.status == "Delivered") {
      statusColor = Colors.green;
    } else {
      statusColor = Colors.red;
    }
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order #ID-${order.orderId.length > 8 ? order.orderId.substring(0, 8) : order.orderId}',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              order.status,
              style: GoogleFonts.nunito(fontSize: 12, color: Colors.white),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Placed on: ${order.orderDate.toString()}',
            style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Amount",
                    style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    "\$${order.totalBill.toStringAsFixed(2)}",
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetail()));
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.pinkAccent),
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Details',
                  style: GoogleFonts.nunito(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
