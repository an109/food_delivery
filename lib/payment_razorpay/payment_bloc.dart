import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final Razorpay _razorpay = Razorpay();

  PaymentBloc() : super(PaymentInitial()) {
    print('🔄 PaymentBloc initialized');

    // Initialize Razorpay listeners
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    print('✅ Razorpay listeners registered');

    on<InitializePayment>(_onInitializePayment);
    on<StartPayment>(_onStartPayment);
    on<PaymentSuccess>(_onPaymentSuccess);
    on<PaymentFailure>(_onPaymentFailure);
    on<ResetPayment>(_onResetPayment);
  }

  Future<void> _onInitializePayment(
      InitializePayment event,
      Emitter<PaymentState> emit,
      ) async {
    print('📝 InitializePayment event received');
    emit(PaymentLoading());

    try {
      // Use this exact URL
      final String url = 'https://kesha-talkier-qiana.ngrok-free.dev/razorpay/create_order.php';
      print('🌐 Connecting to: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'amount': (event.amount * 100).toInt(),
          'currency': event.currency,
          'userId': event.userId,
        }),
      ).timeout(const Duration(seconds: 10));

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          print('✅ Order created successfully');
          // emit(OrderCreated(orderData: responseData['order']));
          // add(StartPayment(orderData: responseData['order']));
          final order = responseData['data']['order'];

          emit(OrderCreated(orderData: order));
          add(StartPayment(orderData: order));
        } else {
          print('❌ Failed: ${responseData['error']}');
          emit(PaymentFailed(error: responseData['error'] ?? 'Failed to create order'));
        }
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
        emit(PaymentFailed(error: 'Server error: ${response.statusCode}'));
      }
    } catch (e) {
      print('💥 Exception: $e');

      // More helpful error message
      String errorMessage = 'Connection failed. ';
      if (e.toString().contains('timed out')) {
        errorMessage += 'Timeout - XAMPP may not be running or firewall is blocking.';
      } else if (e.toString().contains('refused')) {
        errorMessage += 'Connection refused - Apache not running.';
      } else {
        errorMessage += e.toString();
      }

      emit(PaymentFailed(error: errorMessage));
    }
  }

  Future<void> _onStartPayment(
      StartPayment event,
      Emitter<PaymentState> emit,
      ) async {
    print('🚀 StartPayment event received');
    print('   Order ID: ${event.orderData['id']}');
    print('   Amount: ${event.orderData['amount']}');

    emit(PaymentProcessing());
    print('⏳ Emitted PaymentProcessing state');

    try {
      var options = {
        'key': 'rzp_test_SLV8RHw0NA9wdi', // Your Razorpay test key
        'amount': event.orderData['amount'],
        'order_id': event.orderData['id'],
        'name': 'Your App Name',
        'description': 'Payment for order',
        'timeout': 120, // in seconds
        'prefill': {
          'contact': '9876543210', // Get from user profile
          'email': 'user@example.com', // Get from user profile
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      print('💳 Opening Razorpay checkout with options:');
      print('   Key: ${options['key']}');
      print('   Order ID: ${options['order_id']}');
      print('   Amount: ${options['amount']}');
      print('   Name: ${options['name']}');

      _razorpay.open(options);
      print('✅ Razorpay checkout opened successfully');
    } catch (e) {
      print('💥 Exception in _onStartPayment: $e');
      print('   Stack trace: ${StackTrace.current}');
      emit(PaymentFailed(error: e.toString()));
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print('✅✅✅ PAYMENT SUCCESSFUL! ✅✅✅');
    print('   Payment ID: ${response.paymentId}');
    print('   Order ID: ${response.orderId}');
    print('   Signature: ${response.signature}');

    add(PaymentSuccess(paymentData: {
      'paymentId': response.paymentId,
      'orderId': response.orderId,
      'signature': response.signature,
    }));
    print('📤 Added PaymentSuccess event to bloc');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('❌❌❌ PAYMENT FAILED! ❌❌❌');
    print('   Error code: ${response.code}');
    print('   Error message: ${response.message}');

    add(PaymentFailure(error: response.message ?? 'Payment failed'));
    print('📤 Added PaymentFailure event to bloc');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('👛 External wallet selected');
    print('   Wallet name: ${response.walletName}');

    add(PaymentFailure(error: 'External wallet selected: ${response.walletName}'));
    print('📤 Added PaymentFailure event for external wallet');
  }


  Future<void> _onPaymentSuccess(
      PaymentSuccess event,
      Emitter<PaymentState> emit,
      ) async {
    print('🔍 Processing payment success verification');
    print('   Payment data: ${event.paymentData}');

    // Verify payment signature on your backend
    try {
      print('🌐 Verifying payment with backend...');
      print('   URL: https://kesha-talkier-qiana.ngrok-free.dev/razorpay/verify_payment.php');
      print('   Payload: ${json.encode(event.paymentData)}');

      final response = await http.post(
        Uri.parse('https://kesha-talkier-qiana.ngrok-free.dev/razorpay/verify_payment.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(event.paymentData),
      );

      print('📥 Verification response:');
      print('   Status code: ${response.statusCode}');
      print('   Response body: ${response.body}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        print('✅ Payment verified successfully!');
        emit(PaymentCompleted(paymentData: event.paymentData));
        print('📤 Emitted PaymentCompleted state');
      } else {
        print('❌ Payment verification failed');
        emit(const PaymentFailed(error: 'Payment verification failed'));
      }
    } catch (e) {
      print('💥 Exception in payment verification: $e');
      print('   Stack trace: ${StackTrace.current}');
      emit(PaymentFailed(error: 'Verification error: ${e.toString()}'));
    }
  }

  void _onPaymentFailure(
      PaymentFailure event,
      Emitter<PaymentState> emit,
      ) {
    print('❌ Payment failure handled');
    print('   Error: ${event.error}');

    emit(PaymentFailed(error: event.error));
    print('📤 Emitted PaymentFailed state');
  }

  void _onResetPayment(
      ResetPayment event,
      Emitter<PaymentState> emit,
      ) {
    print('🔄 Resetting payment state');
    emit(PaymentInitial());
    print('📤 Emitted PaymentInitial state');
  }

  @override
  Future<void> close() {
    print('🔚 Closing PaymentBloc and clearing Razorpay');
    _razorpay.clear(); // Clear Razorpay instance
    return super.close();
  }
}