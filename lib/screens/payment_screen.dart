import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ecommerceapp/models/food_item.dart';

import '../payment_razorpay/payment_bloc.dart';

class PaymentScreen extends StatelessWidget {
  final double amount;
  final String currency;
  final String userId;
  final List<FoodItem> cartItems;

  const PaymentScreen({
    Key? key,
    required this.amount,
    required this.currency,
    required this.userId,
    required this.cartItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocProvider(
        create: (context) => PaymentBloc(),
        child: PaymentBody(
          amount: amount,
          currency: currency,
          userId: userId,
          cartItems: cartItems,
        ),
      ),
    );
  }
}

class PaymentBody extends StatefulWidget {
  final double amount;
  final String currency;
  final String userId;
  final List<FoodItem> cartItems;

  const PaymentBody({
    Key? key,
    required this.amount,
    required this.currency,
    required this.userId,
    required this.cartItems,
  }) : super(key: key);

  @override
  State<PaymentBody> createState() => _PaymentBodyState();
}

class _PaymentBodyState extends State<PaymentBody> {
  String selectedPaymentMethod = 'card';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentCompleted) {
          // Show success message and navigate back
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment Successful! Your order has been placed.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.pop(context, true); // Return true for success
        } else if (state is PaymentFailed) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment Failed: ${state.error}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Order Summary Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Items count
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Items'),
                          Text('${widget.cartItems.length} items'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Amount
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount'),
                          Text(
                            '${widget.currency} ${widget.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Payment Method Selection
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPaymentMethodOption(
                        'card',
                        'Credit/Debit Card',
                        Icons.credit_card,
                      ),
                      _buildPaymentMethodOption(
                        'upi',
                        'UPI',
                        Icons.qr_code_scanner,
                      ),
                      _buildPaymentMethodOption(
                        'wallet',
                        'Wallet',
                        Icons.account_balance_wallet,
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Pay Button
              if (state is PaymentLoading || state is PaymentProcessing)
                const Center(child: CircularProgressIndicator())
              else if (state is PaymentInitial)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<PaymentBloc>().add(
                        InitializePayment(
                          amount: widget.amount,
                          currency: widget.currency,
                          userId: widget.userId,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Pay Now',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                )
              else if (state is PaymentFailed)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<PaymentBloc>().add(ResetPayment());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Try Again',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethodOption(String value, String label, IconData icon) {
    return RadioListTile<String>(
      title: Row(
        children: [
          Icon(icon, color: Colors.orange.shade700),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
      value: value,
      groupValue: selectedPaymentMethod,
      onChanged: (val) {
        setState(() {
          selectedPaymentMethod = val!;
        });
      },
      activeColor: Colors.orange.shade700,
      contentPadding: EdgeInsets.zero,
    );
  }
}