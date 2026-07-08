import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/networking/api_endpoints.dart';
import 'package:ecommerce_app/core/networking/dio_helper.dart';
import 'package:ecommerce_app/features/home_screen/models/categories_model.dart';
import 'package:ecommerce_app/features/home_screen/models/products_model.dart';

class HomeRepo {
  final DioHelper _dioHelper;
  HomeRepo(this._dioHelper);

  Future<Either<String, ProductsResponse>> getProducts() async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint: ApiEndpoints.products,
        query: {},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final productsResponse = ProductsResponse.fromJson(response.data);
        return Right(productsResponse);
      } else {
        return Left("Failed to fetch products");
      }
    } catch (error) {
      if (error is DioException) {
        log(error.response.toString());
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return Left(data['message']);
        }
      }
      return Left(error.toString());
    }
  }

  Future<Either<String, List<CategoryModel>>> getCategories() async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint: "${ApiEndpoints.products}${ApiEndpoints.categories}",
        query: {},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final List<CategoryModel> categories = (response.data as List)
            .map((e) => CategoryModel.fromJson(e))
            .toList();
        return Right(categories);
      } else {
        return Left("Failed to fetch categories");
      }
    } catch (error) {
      if (error is DioException) {
        log(error.response.toString());
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return Left(data['message']);
        }
      }
      return Left(error.toString());
    }
  }

  Future<Either<String, ProductsResponse>> getProductsByCategory(
      String categorySlug) async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint:
            "${ApiEndpoints.products}${ApiEndpoints.catProduct}/$categorySlug",
        query: {},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final productsResponse = ProductsResponse.fromJson(response.data);
        return Right(productsResponse);
      } else {
        return Left("Failed to fetch products by category");
      }
    } catch (error) {
      if (error is DioException) {
        log(error.response.toString());
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return Left(data['message']);
        }
      }
      return Left(error.toString());
    }
  }

  Future<Either<String, ProductsResponse>> searchProducts(String query) async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint: "${ApiEndpoints.products}${ApiEndpoints.searchProducts}",
        query: {'q': query},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final productsResponse = ProductsResponse.fromJson(response.data);
        return Right(productsResponse);
      } else {
        return Left("Failed to search products");
      }
    } catch (error) {
      if (error is DioException) {
        log(error.response.toString());
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return Left(data['message']);
        }
      }
      return Left(error.toString());
    }
  }
}
