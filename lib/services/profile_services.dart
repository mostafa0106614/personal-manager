import 'package:dio/dio.dart';
import 'package:test1/core/network/dio_client.dart';
import 'package:test1/data/profile_model.dart';
import 'package:test1/core/storage/secure_storage.dart';

class ProfileServices {
  final Dio _dio = DioClient.dio;
  Future<ProfileModel> getProfile() async {
      final accessToken = await SecureStorage.getAccessToken();
      if(accessToken == null || accessToken.isEmpty){
        throw Exception('No active session found');
      }
      final response = await _dio.get<List<dynamic>>(
          '/rest/v1/profiles',
          queryParameters: {
            'select' : '*'
          },
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      final data = response.data;
      if(data == null || data.isEmpty){
        throw Exception('Profile not found');
      }
      return ProfileModel.fromJson(data.first);



  }
}
