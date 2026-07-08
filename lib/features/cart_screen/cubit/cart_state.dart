import 'package:ecommerce_app/features/cart_screen/models/cart_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}

class CartEmpty extends CartState {}

class CartLoaded extends CartState {
  final List<CartProductModel> products;
  final double subTotal;
  final double discountedTotal;

  CartLoaded({
    required this.products,
    required this.subTotal,
    required this.discountedTotal,
  });
}
