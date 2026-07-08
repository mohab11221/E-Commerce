import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/networking/api_endpoints.dart';
import 'package:ecommerce_app/core/networking/dio_helper.dart';
import 'package:ecommerce_app/features/cart_screen/models/cart_model.dart';

class CartRepo {
  final DioHelper _dioHelper;
  CartRepo(this._dioHelper);

  Future<Either<String, CartResponse>> getUserCart(int userId) async {
    try {
      final response = await _dioHelper.getRequest(
        endPoint: "${ApiEndpoints.carts}/user/$userId",
        query: {},
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final cartResponse = CartResponse.fromJson(response.data);
        return Right(cartResponse);
      } else {
        return Left("Failed to fetch cart");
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

  Future<Either<String, CartModel>> addCart({
    required int userId,
    required List<Map<String, dynamic>> products,
  }) async {
    try {
      final response = await _dioHelper.postRequest(
        endPoint: "${ApiEndpoints.carts}/add",
        data: {
          'userId': userId,
          'products': products,
        },
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final cart = CartModel.fromJson(response.data);
        return Right(cart);
      } else {
        return Left("Failed to add cart");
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

  Future<Either<String, CartModel>> updateCart({
    required int cartId,
    required List<Map<String, dynamic>> products,
    bool merge = true,
  }) async {
    try {
      final response = await _dioHelper.putRequest(
        endPoint: "${ApiEndpoints.carts}/$cartId",
        data: {
          'merge': merge,
          'products': products,
        },
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final cart = CartModel.fromJson(response.data);
        return Right(cart);
      } else {
        return Left("Failed to update cart");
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

  Future<Either<String, CartModel>> deleteCart(int cartId) async {
    try {
      final response = await _dioHelper.deleteRequest(
        endPoint: "${ApiEndpoints.carts}/$cartId",
      );

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        final cart = CartModel.fromJson(response.data);
        return Right(cart);
      } else {
        return Left("Failed to delete cart");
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
