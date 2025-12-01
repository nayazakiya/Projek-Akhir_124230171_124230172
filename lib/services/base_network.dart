import 'dart:convert';
import 'package:http/http.dart' as http;

class BaseNetwork {
  static const String baseUrl = 'https://api.jikan.moe/v4';

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final fullUrl = '$baseUrl/$endpoint';
    _debugPrint('GET $fullUrl');

    final response = await http.get(Uri.parse(fullUrl));

    _debugPrint('Status: ${response.statusCode}');
    _debugPrint('Body: ${response.body}');

    return _processResponse(response);
  }

  static Map<String, dynamic> _processResponse(http.Response response) {
    final body = response.body;
    if (body.isNotEmpty) {
      return json.decode(body) as Map<String, dynamic>;
    } else {
      _debugPrint('Response body kosong');
      return {'error': true};
    }
  }

  static void _debugPrint(String value) {
    
    print('[BASE_NETWORK] $value');
  }
}
