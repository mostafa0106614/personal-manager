import 'package:dio/dio.dart';
import 'package:test1/core/network/dio_client.dart';
import 'package:test1/data/profile_model.dart';

class ProfileServices {
  final Dio _dio = DioClient.dio;
  Future<ProfileModel> getProfile() async {

      final response = await _dio.get<List<dynamic>>(
          '/rest/v1/profiles',
          queryParameters: {
            'select' : '*'
          },
      );
      final data = response.data;
      if(data == null || data.isEmpty){
        throw Exception('Profile not found');
      }
      return ProfileModel.fromJson(data.first);



  }
}
