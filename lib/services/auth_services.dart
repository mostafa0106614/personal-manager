import 'package:dio/dio.dart';
import 'package:test1/core/network/api_error_handler.dart';
import 'package:test1/core/network/dio_client.dart';

class AuthServices {
  final Dio _dio = DioClient.dio;

  Future<Response<Map<String,dynamic>>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try{
    final response = await _dio.post<Map<String , dynamic>>(
      '/auth/v1/signup',
      data: {
        "email" : email ,
        "password" : password,
        "data" : {
          "name" : name
        }
      }
    );
    return response ;} on DioException catch (error){
      throw Exception(ApiErrorHandler.handle(error));
    }
  }
}
