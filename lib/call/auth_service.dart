import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {

  static const String baseUrl = 'https://patent-syracuse-highlight-positions.trycloudflare.com';

  static Future<void> _send(
    String endpoint,
    String username,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'username': username.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> ||
        response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data is Map
            ? data['message']?.toString() ?? 'Request failed'
            : 'Invalid server response',
      );
    }
  }

  static Future<void> login(String username, String password) {
    return _send('login.php', username, password);
  }

  static Future<void> register(String username, String password) {
    return _send('register.php', username, password);
  }
}