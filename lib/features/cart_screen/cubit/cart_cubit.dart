import 'package:ecommerce_app/features/cart_screen/cubit/cart_state.dart';
import 'package:ecommerce_app/features/cart_screen/models/cart_model.dart';
import 'package:ecommerce_app/features/cart_screen/repo/cart_repo.dart';
import 'package:ecommerce_app/features/home_screen/models/products_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepo _cartRepo;
  CartCubit(this._cartRepo) : super(CartInitial());

  // Local cart products list
  final List<CartProductModel> _cartProducts = [];
  int _cartId = 0;

  List<CartProductModel> get cartProducts => _cartProducts;

  void loadUserCart(int userId) async {
    emit(CartLoading());

    final result = await _cartRepo.getUserCart(userId);
    result.fold(
      (error) => emit(CartError(error)),
      (cartResponse) {
        if (cartResponse.carts.isEmpty) {
          emit(CartEmpty());
          return;
        }

        final cart = cartResponse.carts.first;
        _cartId = cart.id;
        _cartProducts.clear();
        _cartProducts.addAll(cart.products);
        _emitCartState();
      },
    );
  }

  void addToCart(ProductModel product) {
    // Check if product already in cart
    final existingIndex =
        _cartProducts.indexWhere((item) => item.id == product.id);

    if (existingIndex != -1) {
      // Increase quantity
      _cartProducts[existingIndex].quantity += 1;
    } else {
      // Add new product
      _cartProducts.add(CartProductModel(
        id: product.id,
        title: product.title,
        price: product.price,
        quantity: 1,
        total: product.price,
        discountPercentage: product.discountPercentage,
        discountedTotal: product.price * (1 - product.discountPercentage / 100),
        thumbnail: product.thumbnail,
      ));
    }

    // Call API (simulated - won't persist on server)
    _syncCartWithApi();
    _emitCartState();
  }

  void updateQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeProduct(productId);
      return;
    }

    final index = _cartProducts.indexWhere((item) => item.id == productId);
    if (index != -1) {
      _cartProducts[index].quantity = newQuantity;
      _syncCartWithApi();
      _emitCartState();
    }
  }

  void removeProduct(int productId) {
    _cartProducts.removeWhere((item) => item.id == productId);

    if (_cartProducts.isEmpty) {
      emit(CartEmpty());
    } else {
      _syncCartWithApi();
      _emitCartState();
    }
  }

  void clearCart() {
    _cartProducts.clear();
    emit(CartEmpty());
  }

  void _emitCartState() {
    if (_cartProducts.isEmpty) {
      emit(CartEmpty());
      return;
    }

    double subTotal = 0;
    double discountedTotal = 0;
    for (var product in _cartProducts) {
      subTotal += product.price * product.quantity;
      discountedTotal +=
          product.price * product.quantity * (1 - product.discountPercentage / 100);
    }

    emit(CartLoaded(
      products: List.from(_cartProducts),
      subTotal: subTotal,
      discountedTotal: discountedTotal,
    ));
  }

  void _syncCartWithApi() async {
    final products = _cartProducts
        .map((p) => {'id': p.id, 'quantity': p.quantity})
        .toList();

    if (_cartId > 0) {
      // Update existing cart
      await _cartRepo.updateCart(
        cartId: _cartId,
        products: products,
        merge: false,
      );
    } else {
      // Add new cart
      final result = await _cartRepo.addCart(
        userId: 1, // Default user
        products: products,
      );
      result.fold(
        (_) {},
        (cart) => _cartId = cart.id,
      );
    }
  }
}
