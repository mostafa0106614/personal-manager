import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String handle(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return "Connection timed out";

      case DioExceptionType.receiveTimeout:
        return "Server response timed out";

      case DioExceptionType.sendTimeout:
        return "Request timed out";

      case DioExceptionType.connectionError:
        return "Unable to connect. Check your internet connection";

      case DioExceptionType.badCertificate:
        return "Secure connection failed";

      case DioExceptionType.badResponse:
        return _handleBadResponse(error);

      case DioExceptionType.cancel:
        return "Request cancelled";

      default:
        return "Something went wrong";
    }
  }

  static String _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;

    final data = error.response?.data;

    if(data is Map<String , dynamic>){
      final errorCode = data['error_code'] ?? data['code'];

      switch (errorCode) {
        case 'invalid_credentials':
          return "Invalid email or password";

        case 'user_already_exists':
        case 'email_exists':
          return "This email is already exists";

        case 'weak_password':
          return "Password is t0o weak";

        case 'user_not_found':
          return "Invalid email or password";


      }

    }
    switch (statusCode) {
      case 400:
        return "Invalid request";

      case 401:
        return "Authentication required";

      case 403:
        return "Access denied";

      case 404:
        return "Resource not found";

      case 409:
        return "Data conflict";

      case 422:
        return "Unable to process request";

      case 429:
        return "Too many requests. Please try again later";

      case 500:
        return "Internal server error";

      case 503:
        return "Service temporarily unavailable";

      default:
        return "Server returned an error with status code ${statusCode ?? 'Unknown'}";
    }
  }
}
