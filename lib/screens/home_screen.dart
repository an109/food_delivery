import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../Notification_Service/notification_service.dart';
import '../models/food_item.dart';
import '../widgets/cart_bottom_sheet.dart';
import 'food_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final List<FoodItem> _cartItems = [];
  final TextEditingController _searchController = TextEditingController();


  @override
  void initState() {
    super.initState();
    // setupFirebase();
  }


  // void setupFirebase() async {
  //   await NotificationService.initialize();
  //
  //   FirebaseMessaging messaging = FirebaseMessaging.instance;
  //
  //   // Request permission
  //   await messaging.requestPermission();
  //
  //   // Get device token
  //   String? token = await messaging.getToken();
  //   print("FCM Token: $token");
  //
  //   // Foreground message
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     NotificationService.showNotification(message);
  //   });
  //
  //   // Background / click
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     print("Notification clicked");
  //   });
  // }

  // Sample food categories
  final List<String> _categories = [
    '  All   ',
    '  Pizza ',
    'Burgers ',
    '  Sushi ',
    ' Salads ',
    'Desserts',
    ' Drinks ',
  ];

  int _selectedCategory = 0;

  // Sample food items
  final List<FoodItem> _foodItems = [
    FoodItem(
      id: '1',
      name: 'Margherita Pizza',
      description: 'Classic pizza with tomato sauce, mozzarella, and basil',
      price: 12.99,
      imageUrl: 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500',
      rating: 4.5,
      category: 'Pizza',
      preparationTime: 20,
    ),
    FoodItem(
      id: '2',
      name: 'Chicken Burger',
      description: 'Grilled chicken patty with lettuce, tomato, and special sauce',
      price: 9.99,
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
      rating: 4.3,
      category: 'Burgers',
      preparationTime: 15,
    ),
    FoodItem(
      id: '3',
      name: 'California Roll',
      description: 'Crab, avocado, and cucumber roll with sesame seeds',
      price: 14.99,
      imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=500',
      rating: 4.7,
      category: 'Sushi',
      preparationTime: 25,
    ),
    FoodItem(
      id: '4',
      name: 'Caesar Salad',
      description: 'Fresh romaine lettuce with Caesar dressing and croutons',
      price: 8.99,
      imageUrl: 'https://images.unsplash.com/photo-1550304943-4f24f54ddde9?w=500',
      rating: 4.2,
      category: 'Salads',
      preparationTime: 10,
    ),
    FoodItem(
      id: '5',
      name: 'Chocolate Brownie',
      description: 'Warm chocolate brownie with vanilla ice cream',
      price: 6.99,
      imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',
      rating: 4.8,
      category: 'Desserts',
      preparationTime: 12,
    ),
    FoodItem(
      id: '6',
      name: 'Iced Caramel Latte',
      description: 'Espresso with milk and caramel syrup, served over ice',
      price: 4.99,
      imageUrl: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',
      rating: 4.4,
      category: 'Drinks',
      preparationTime: 5,
    ),
  ];

  List<FoodItem> get filteredItems {
    List<FoodItem> items;

    // Category filter
    if (_selectedCategory == 0) {
      items = _foodItems;
    } else {
      items = _foodItems
          .where((item) => item.category.trim() ==
          _categories[_selectedCategory].trim())
          .toList();
    }

    // 🔥 Search filter
    if (_searchController.text.isNotEmpty) {
      items = items
          .where((item) => item.name
          .toLowerCase()
          .contains(_searchController.text.toLowerCase()))
          .toList();
    }

    return items;
  }

  void _addToCart(FoodItem item) {
    setState(() {
      _cartItems.add(item);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} added to cart'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'VIEW CART',
          onPressed: _showCart,
        ),
      ),
    );
  }

  void _removeFromCart(int index) {
    setState(() {
      _cartItems.removeAt(index);
    });
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CartBottomSheet(
        cartItems: _cartItems,
        onRemoveItem: _removeFromCart,
        onCheckout: _checkout,
        userId: FirebaseAuth.instance.currentUser?.uid ?? '',
      ),
    );
  }

  void _checkout() {
    Navigator.pop(context); // Close bottom sheet
    double total = _cartItems.fold(0, (sum, item) => sum + item.price);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Placed!', style: context.titleLarge),
        content: Text(
          'Your order has been placed successfully.\nTotal: \$${total.toStringAsFixed(2)}',
          style: context.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _cartItems.clear();
              });
            },
            child: Text('OK', style: TextStyle(color: Colors.orange.shade700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deliver to',
              style: context.bodySmall.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            Row(
              children: [
                Text(
                  'Home',
                  style: context.titleMedium.copyWith(
                    color: Colors.black,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: context.responsiveIconSize(baseSize: 20),
                  color: Colors.orange.shade700,
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Badge(
              label: Text(
                _cartItems.length.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: context.responsiveIconSize(),
              ),
            ),
            onPressed: _showCart,
          ),
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              size: context.responsiveIconSize(),
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: context.responsivePadding,
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for food items...',
                prefixIcon: Icon(
                  Icons.search,
                  size: context.responsiveIconSize(baseSize: 20),
                  color: Colors.grey.shade600,
                ),
                suffixIcon: Icon(
                  Icons.tune,
                  size: context.responsiveIconSize(baseSize: 20),
                  color: Colors.orange.shade700,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(context.borderRadius),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.rw(4),
                  vertical: context.rh(1.5),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },

            ),
          ),

          // Categories
          Container(
            height: context.rh(8),
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: context.rw(4)),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = index;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: context.rw(3)),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.rw(4),
                      vertical: context.rh(1),
                    ),
                    decoration: BoxDecoration(
                      color: _selectedCategory == index
                          ? Colors.orange.shade700
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        _categories[index],
                        style: context.bodyMedium.copyWith(
                          color: _selectedCategory == index
                              ? Colors.white
                              : Colors.grey.shade700,
                          fontWeight: _selectedCategory == index
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Food Grid
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(context.rw(4)),
              physics: context.scrollPhysics,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: context.gridCount,
                childAspectRatio: 0.75,
                crossAxisSpacing: context.rw(3),
                mainAxisSpacing: context.rh(2),
              ),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                return FoodCard(
                  item: filteredItems[index],
                  onAddToCart: () => _addToCart(filteredItems[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}