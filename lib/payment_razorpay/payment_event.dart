part of 'payment_bloc.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class InitializePayment extends PaymentEvent {
  final double amount;
  final String currency;
  final String userId;

  const InitializePayment({
    required this.amount,
    required this.currency,
    required this.userId,
  });

  @override
  List<Object?> get props => [amount, currency, userId];
}

class StartPayment extends PaymentEvent {
  final Map<String, dynamic> orderData;

  const StartPayment({required this.orderData});

  @override
  List<Object?> get props => [orderData];
}

class PaymentSuccess extends PaymentEvent {
  final Map<String, dynamic> paymentData;

  const PaymentSuccess({required this.paymentData});

  @override
  List<Object?> get props => [paymentData];
}

class PaymentFailure extends PaymentEvent {
  final String error;

  const PaymentFailure({required this.error});

  @override
  List<Object?> get props => [error];
}

class ResetPayment extends PaymentEvent {}