import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/networking/api_endpoints.dart';
import 'package:ecommerce_app/core/networking/dio_helper.dart';
import 'package:ecommerce_app/features/home_screen/models/products_model.dart';

class ProductRepo {
  final DioHelper _dioHelper;
  ProductRepo(this._dioHelper);

  Future<Either<String, ProductModel>> getProductById(int productId) async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint: "${ApiEndpoints.products}/$productId",
        query: {},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final product = ProductModel.fromJson(response.data);
        return Right(product);
      } else {
        return Left("Failed to fetch product details");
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
