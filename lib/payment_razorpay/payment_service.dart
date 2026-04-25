import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  late Razorpay _razorpay;
  final Function(Map<String, dynamic>) onSuccess;
  final Function(String) onError;

  PaymentService({
    required this.onSuccess,
    required this.onError,
  }) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout({
    required double amount,
    required String orderId,
    required String email,
    required String contact,
    String name = "Your App Name",
  }) {
    var options = {
      'key': 'rzp_test_SLV8RHw0NA9wdi', // Replace with your Razorpay test key
      'amount': (amount * 100).toInt(), // Amount in paise
      'order_id': orderId,
      'name': name,
      'description': 'Payment for your order',
      'timeout': 120, // in seconds
      'prefill': {
        'contact': contact,
        'email': email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      onError(e.toString());
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    onSuccess({
      'paymentId': response.paymentId,
      'orderId': response.orderId,
      'signature': response.signature,
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    onError(response.message ?? 'Payment failed');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    onError('External wallet selected: ${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}