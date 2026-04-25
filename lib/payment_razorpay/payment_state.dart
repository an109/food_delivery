part of 'payment_bloc.dart';

abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}

class PaymentLoading extends PaymentState {}

class OrderCreated extends PaymentState {
  final Map<String, dynamic> orderData;

  const OrderCreated({required this.orderData});

  @override
  List<Object?> get props => [orderData];
}

class PaymentProcessing extends PaymentState {}

class PaymentCompleted extends PaymentState {
  final Map<String, dynamic> paymentData;

  const PaymentCompleted({required this.paymentData});

  @override
  List<Object?> get props => [paymentData];
}

class PaymentFailed extends PaymentState {
  final String error;

  const PaymentFailed({required this.error});

  @override
  List<Object?> get props => [error];
}