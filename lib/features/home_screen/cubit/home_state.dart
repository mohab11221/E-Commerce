import 'package:ecommerce_app/features/home_screen/models/categories_model.dart';
import 'package:ecommerce_app/features/home_screen/models/products_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

class HomeLoaded extends HomeState {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final String? selectedCategory;
  final String? searchQuery;

  HomeLoaded({
    required this.products,
    required this.categories,
    this.selectedCategory,
    this.searchQuery,
  });

  HomeLoaded copyWith({
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return HomeLoaded(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
