import 'package:ecommerce_app/features/home_screen/models/products_model.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}

class ProductLoaded extends ProductState {
  final ProductModel product;
  ProductLoaded(this.product);
}
