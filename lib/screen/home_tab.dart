import 'package:flutter/material.dart';
import 'package:food_app/model/cart_item.dart';
import 'package:food_app/model/food.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/food_detail.dart';
import 'package:food_app/service/cart_service.dart';
import 'package:food_app/service/food_service.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeTab extends StatefulWidget {
  final UserModel? user;
  const HomeTab({super.key, this.user});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<Food> allFoods = [];
  List<String> categories = [];
  List<Food> displayFoods = [];
  List<dynamic> food = [];

  String selectedCategory = 'All';
  TextEditingController searchCtrl = TextEditingController();
  final List<Color> categoryColors = [
    Colors.red.shade300,
    Colors.green.shade300,
    Colors.orange.shade300,
    Colors.blue.shade300,
    Colors.purple.shade300,
    Colors.teal.shade300,
    Colors.brown.shade300,
    Colors.indigo.shade300,
  ];
  @override
  void initState() {
    super.initState();
    loadFood();
  }

  Future<void> addToCart(Food food) async {
    if (widget.user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please login to order")));
    }
    try {
      CartItem cartItem = CartItem(
        foodId: food.id,
        name: food.name,
        image: food.image,
        price: food.price,
        quantity: 1,
      );
      await CartService().updateCartItem(widget.user!.uid, cartItem);
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text("Added ${food.name} to cart!"),

            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Failed to add to cart!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  Future<void> loadFood() async {
    try {
      final data = await FoodService().getAllRecipes(limit: 50);
      if (mounted) {
        setState(() {
          allFoods = data;
        });
        print("Đã load được ${data.length} món ăn");
        await loadCategories();
      }
    } catch (e) {
      print("Lỗi khi load món ăn: $e");
    }
  }

  Future<void> loadCategories() async {
    if (allFoods.isEmpty) return;

    final Set<String> uniqueMealTypes = allFoods
        .expand((f) => f.mealType)
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toSet();

    final List<String> formattedMealTypes = uniqueMealTypes.map((c) {
      if (c.isEmpty) return "";
      return c[0].toUpperCase() + c.substring(1);
    }).toList();

    formattedMealTypes.sort();

    if (mounted) {
      setState(() {
        categories = ["All", ...formattedMealTypes];
        selectedCategory = "All";
      });

      filterFood();
      print("Danh sách categories (Meal Type): $categories");
      print("Sau khi lọc 'All': ${displayFoods.length} món được hiển thị");
    }
  }

  void filterFood() {
    setState(() {
      if (selectedCategory == "All") {
        displayFoods = List.from(allFoods);
      } else {
        displayFoods = allFoods.where((food) {
          return food.mealType
              .map((e) => e.toLowerCase())
              .contains(selectedCategory.toLowerCase());
        }).toList();
      }

      print(
        "Lọc theo: $selectedCategory → Hiển thị ${displayFoods.length} món",
      );
    });
  }

  void searchFood(String query) {
    setState(() {
      displayFoods = allFoods.where((food) {
        bool matchesCategory = true;
        if (selectedCategory != "All") {
          matchesCategory = food.mealType
              .map((e) => e.toLowerCase())
              .contains(selectedCategory.toLowerCase());
        }
        bool matchesSearch = query.isEmpty ||
            food.mealType.join('').toLowerCase().contains(query.toLowerCase()) ||
            food.name.toLowerCase().contains(query.toLowerCase()) ||
            food.cuisine.toLowerCase().contains(query.toLowerCase());
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      body: SafeArea(child: myBody()),
    );
  }

  Widget myBody() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: 40),
            searchBar(),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Today\'s Menu',
                style: GoogleFonts.nunito(
                  textStyle: TextStyle(fontSize: 30),
                ),
              ),
            ),
            SizedBox(height: 20),
            _buildCategories(),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Best Offers',
                style: GoogleFonts.nunito(
                  textStyle: TextStyle(fontSize: 25),
                ),
              ),
            ),
            SizedBox(height: 20),
            _buildFoodList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final user = widget.user;
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),  
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: user?.image != null
                ? NetworkImage(user!.image)
                : null,
            child: user?.image == null
                ? const Icon(Icons.person, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user != null
                    ? 'Welcome back, ${user.firstName}!'
                    : 'Welcome back!',
                style: GoogleFonts.nunito(
                  textStyle: TextStyle(fontSize: 25, color: Colors.black),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'How Hungry are you?',
                style: GoogleFonts.nunito(
                  textStyle: TextStyle(fontSize: 20, color: Colors.black),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget searchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        controller: searchCtrl,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade300,
          hoverColor: Colors.grey.shade300,
          hintText: 'Search',
          hintStyle: GoogleFonts.nunito(textStyle: TextStyle(fontSize: 16)),
          prefixIcon: Icon(Icons.search, size: 20, color: Colors.pink),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.white),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 8),
        ),
        onChanged: (value) {
          searchFood(value);
        },
      ),
    );
  }

  Widget _buildCategories() {
    if (categories.isEmpty) {
      return SizedBox(height: 60);
    }
    return Container(
      height: 125,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          String category = categories[index];
          bool isSelected = (selectedCategory == category);
          Color color = categoryColors[index % categoryColors.length];
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
                filterFood();
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 10),

              width: 100,
              decoration: BoxDecoration(
                color: isSelected ? Colors.pink.shade400 : color,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  category,
                  style: GoogleFonts.nunito(
                    textStyle: TextStyle(fontSize: 16),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoodList() {
    if (displayFoods.isEmpty) {
      return Center(child: Text('No food found!'));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: displayFoods.length,
      itemBuilder: (context, index) {
        final food = displayFoods[index];
        return _buildFoodCard(food);
      },
    );
  }

  Widget _buildFoodCard(Food food) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetail(food: food, user: widget.user),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade100,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                child: Stack(
                  children: [
                    Image.network(
                      food.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.star, color: Colors.orange, size: 14),
                            Text(
                              "${food.rating}",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${food.price.toStringAsFixed(2)}',
                        style: GoogleFonts.nunito(fontSize: 16),
                      ),
                      Container(
                        width: 30,
                        height: 30,
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.pink,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                          onPressed: () {
                            addToCart(food);
                          },
                          icon: Icon(Icons.add), color: Colors.white, iconSize: 20,),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
