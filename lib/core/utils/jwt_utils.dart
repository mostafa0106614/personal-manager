import 'dart:convert';

class JwtUtils {
  static String? _getClaim(String token, String claim) {
    final parts = token.split('.');

    if (parts.length != 3) return null;

    try {
      final normalized = base64Url.normalize(parts[1]);
      final bytes = base64Url.decode(normalized);
      final payload = utf8.decode(bytes);
      final data = jsonDecode(payload);

      if (data is! Map<String, dynamic>) return null;

      final value = data[claim];

      if (value is! String || value.isEmpty) return null;

      return value;
    } on FormatException {
      return null;
    }
  }

  static String? getUserId(String token) {
    return _getClaim(token, 'sub');
  }

  static String? getSessionId(String token) {
    return _getClaim(token, 'session_id');
  }
}