import 'package:ecommerce_app/features/home_screen/cubit/home_state.dart';
import 'package:ecommerce_app/features/home_screen/models/categories_model.dart';
import 'package:ecommerce_app/features/home_screen/models/products_model.dart';
import 'package:ecommerce_app/features/home_screen/repo/home_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepo _homeRepo;
  HomeCubit(this._homeRepo) : super(HomeInitial());

  List<ProductModel> _allProducts = [];
  List<CategoryModel> _allCategories = [];

  void loadHomeData() async {
    emit(HomeLoading());

    final categoriesResult = await _homeRepo.getCategories();
    final productsResult = await _homeRepo.getProducts();

    String? categoriesError;
    String? productsError;

    categoriesResult.fold(
      (error) => categoriesError = error,
      (categories) => _allCategories = categories,
    );

    productsResult.fold(
      (error) => productsError = error,
      (response) => _allProducts = response.products,
    );

    if (productsError != null && categoriesError != null) {
      emit(HomeError(productsError!));
      return;
    }

    emit(HomeLoaded(
      products: _allProducts,
      categories: _allCategories,
    ));
  }

  /// Pull-to-refresh — reloads all data from the API
  Future<void> refreshHomeData() async {
    final categoriesResult = await _homeRepo.getCategories();
    final productsResult = await _homeRepo.getProducts();

    categoriesResult.fold(
      (_) {},
      (categories) => _allCategories = categories,
    );

    productsResult.fold(
      (_) {},
      (response) => _allProducts = response.products,
    );

    emit(HomeLoaded(
      products: _allProducts,
      categories: _allCategories,
    ));
  }

  void filterByCategory(String? categorySlug) async {
    if (categorySlug == null) {
      // "All" selected — show all products
      emit(HomeLoaded(
        products: _allProducts,
        categories: _allCategories,
        selectedCategory: null,
      ));
      return;
    }

    emit(HomeLoading());

    final result = await _homeRepo.getProductsByCategory(categorySlug);
    result.fold(
      (error) => emit(HomeError(error)),
      (response) => emit(HomeLoaded(
        products: response.products,
        categories: _allCategories,
        selectedCategory: categorySlug,
      )),
    );
  }

  void searchProducts(String query) async {
    if (query.trim().isEmpty) {
      // Empty query — go back to all products
      emit(HomeLoaded(
        products: _allProducts,
        categories: _allCategories,
      ));
      return;
    }

    emit(HomeLoading());

    final result = await _homeRepo.searchProducts(query);
    result.fold(
      (error) => emit(HomeError(error)),
      (response) => emit(HomeLoaded(
        products: response.products,
        categories: _allCategories,
        searchQuery: query,
      )),
    );
  }

  void clearSearch() {
    emit(HomeLoaded(
      products: _allProducts,
      categories: _allCategories,
    ));
  }
}
