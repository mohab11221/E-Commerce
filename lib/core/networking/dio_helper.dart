import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/networking/api_endpoints.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioHelper {
   Dio? dio;
DioHelper(){dio ??= Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        receiveDataWhenStatusError: true,
      ),
    );
    dio!.interceptors.add(PrettyDioLogger());
    }
   
    

    
  

   Future<Response?> getRequest({
    required String endPoint,
    required Map<String, dynamic> query,
  }) async {
    try {
      Response response = await dio!.get(endPoint, queryParameters: query);
      return response;
    } catch (e) {
      log(e.toString());
    }
    return null;
  }

   Future<Response?> postRequest({
    required String endPoint,
    required Map<String, dynamic> data,
  }) async {
    try {
      Response response = await dio!.post(endPoint, data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

   Future<Response?> putRequest({
    required String endPoint,
    required Map<String, dynamic> data,
  }) async {
    try {
      Response response = await dio!.put(endPoint, data: data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

   Future<Response?> deleteRequest({
    required String endPoint,
  }) async {
    try {
      Response response = await dio!.delete(endPoint);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
