import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../screens/payment_screen.dart';

class CartBottomSheet extends StatefulWidget {
  final List<FoodItem> cartItems;
  final Function(int) onRemoveItem;
  final VoidCallback onCheckout;
  final String userId;

  const CartBottomSheet({
    super.key,
    required this.cartItems,
    required this.onRemoveItem,
    required this.onCheckout,
    required this.userId, // Required parameter
  });

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  double get subtotal {
    return widget.cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  double get tax => subtotal * 0.1;
  double get deliveryFee => 2.99;
  double get total => subtotal + tax + deliveryFee;

  void _updateQuantity(FoodItem item, bool increment) {
    setState(() {
      if (increment) {
        item.quantity++;
      } else {
        if (item.quantity > 1) {
          item.quantity--;
        }
      }
    });
  }

  // Add this method to handle checkout
  void _handleCheckout() {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          amount: total,
          currency: 'INR',
          userId: widget.userId,
          cartItems: widget.cartItems,
        ),
      ),
    ).then((paymentSuccess) {
      // ✅ VERY IMPORTANT
      if (!mounted) return;

      if (paymentSuccess == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order placed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        for (int i = widget.cartItems.length - 1; i >= 0; i--) {
          widget.onRemoveItem(i);
        }

        widget.onCheckout();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.screenHeight * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.borderRadius * 2),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: EdgeInsets.only(top: context.rh(1)),
            width: context.rw(20),
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          // Header
          Padding(
            padding: context.responsivePadding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Cart',
                  style: context.headlineSmall,
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    size: context.responsiveIconSize(),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Cart Items
          Expanded(
            child: widget.cartItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: context.rw(20),
                    color: Colors.grey.shade300,
                  ),
                  SizedBox(height: context.rh(2)),
                  Text(
                    'Your cart is empty',
                    style: context.titleMedium.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: context.rh(1)),
                  Text(
                    'Add items to get started',
                    style: context.bodyMedium.copyWith(
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: context.responsivePadding,
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];
                return Container(
                  margin: EdgeInsets.only(bottom: context.rh(2)),
                  child: Row(
                    children: [
                      // Item Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.imageUrl,
                          width: context.rw(15),
                          height: context.rw(15),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: context.rw(15),
                              height: context.rw(15),
                              color: Colors.grey.shade200,
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey.shade400,
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: context.rw(3)),
                      // Item Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: context.titleSmall,
                            ),
                            SizedBox(height: context.rh(0.5)),
                            Text(
                              '\$${item.price.toStringAsFixed(2)}',
                              style: context.bodyMedium.copyWith(
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: context.rh(0.5)),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.remove,
                                          size: context.responsiveIconSize(
                                            baseSize: 16,
                                          ),
                                        ),
                                        onPressed: () => _updateQuantity(item, false),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.all(context.rw(1)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: context.rw(2)),
                                        child: Text(
                                          '${item.quantity}',
                                          style: context.bodyMedium,
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.add,
                                          size: context.responsiveIconSize(
                                            baseSize: 16,
                                          ),
                                        ),
                                        onPressed: () => _updateQuantity(item, true),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.all(context.rw(1)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Remove Button
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: context.responsiveIconSize(baseSize: 20),
                          color: Colors.red,
                        ),
                        onPressed: () {
                          widget.onRemoveItem(index);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Bill Details
          if (widget.cartItems.isNotEmpty) ...[
            Container(
              padding: context.responsivePadding,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(context.borderRadius),
                ),
              ),
              child: Column(
                children: [
                  _buildBillRow(context, 'Subtotal', subtotal),
                  SizedBox(height: context.rh(1)),
                  _buildBillRow(context, 'Tax (10%)', tax),
                  SizedBox(height: context.rh(1)),
                  _buildBillRow(context, 'Delivery Fee', deliveryFee),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: context.rh(1.5)),
                    child: Divider(color: Colors.grey.shade300),
                  ),
                  _buildBillRow(context, 'Total', total, isTotal: true),
                  SizedBox(height: context.rh(2)),
                  SizedBox(
                    width: double.infinity,
                    height: context.formFieldHeight,
                    child: ElevatedButton(
                      onPressed: _handleCheckout, // Updated to use new method
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(context.borderRadius),
                        ),
                      ),
                      child: Text(
                        'Proceed to Checkout',
                        style: context.titleMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBillRow(BuildContext context, String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal ? context.titleSmall : context.bodyMedium,
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: isTotal
              ? context.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.orange.shade700,
          )
              : context.bodyMedium,
        ),
      ],
    );
  }
}