import 'package:dio/dio.dart';



class DioClient {
  static const String _baseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String _publishableKey =
  String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      headers: {'apikey': _publishableKey},
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
}
