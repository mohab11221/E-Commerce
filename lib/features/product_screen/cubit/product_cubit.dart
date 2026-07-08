import 'package:ecommerce_app/features/product_screen/cubit/product_state.dart';
import 'package:ecommerce_app/features/product_screen/repo/product_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepo _productRepo;
  ProductCubit(this._productRepo) : super(ProductInitial());

  void loadProduct(int productId) async {
    emit(ProductLoading());

    final result = await _productRepo.getProductById(productId);
    result.fold(
      (error) => emit(ProductError(error)),
      (product) => emit(ProductLoaded(product)),
    );
  }
}
