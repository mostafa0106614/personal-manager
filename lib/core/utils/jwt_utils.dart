import 'dart:convert';

class JwtUtils {
  static String? getUserId(String token) {
  final parts = token.split('.');
if (parts.length != 3) return null;
 

try{
      final normalized = base64Url.normalize(parts[1]);
      final bytes = base64Url.decode(normalized);
      final payload = utf8.decode(bytes);
      final data = jsonDecode(payload);
      if (data is! Map<String, dynamic>) return null;
      final userId = data['sub'];
      if (userId is! String || userId.isEmpty) return null;
      return userId;
    }on FormatException{
  return null;
}
  }
}
