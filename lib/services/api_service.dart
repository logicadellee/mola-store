<<<<<<< HEAD

=======
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class ApiService {
  static const String baseUrl = 'https://mola.forloop.my.id/api';
  static const String apiKey = 'moL@-2026';

  // HEADER API
<<<<<<< HEAD
  static Future<Map<String, String>> headers({
    bool withToken = false,
  }) async {
=======
  static Future<Map<String, String>> headers({bool withToken = false}) async {
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    final result = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'api-key': apiKey,
    };

    if (withToken) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token != null && token.isNotEmpty) {
        result['Authorization'] = 'Bearer $token';
      }
    }

    return result;
  }

  // GET
<<<<<<< HEAD
  static Future<dynamic> get(
    String endpoint, {
    bool withToken = false,
  }) async {
=======
  static Future<dynamic> get(String endpoint, {bool withToken = false}) async {
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers(withToken: withToken),
    );

    return _handleResponse(response);
  }

  // POST
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool withToken = false,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers(withToken: withToken),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // PUT
  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    bool withToken = false,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers(withToken: withToken),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // DELETE
  static Future<dynamic> delete(
    String endpoint, {
    bool withToken = false,
  }) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers(withToken: withToken),
    );

    return _handleResponse(response);
  }

  // UPLOAD AVATAR
  static Future<dynamic> uploadAvatar(XFile image) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/profile/avatar'),
    );

    final requestHeaders = await headers(withToken: true);

    request.headers.addAll({
      'Accept': 'application/json',
      'api-key': apiKey,
      if (requestHeaders['Authorization'] != null)
        'Authorization': requestHeaders['Authorization']!,
    });

    final mimeType = lookupMimeType(image.name) ?? 'image/jpeg';
    final mimeParts = mimeType.split('/');

    request.files.add(
      http.MultipartFile.fromBytes(
        'avatar',
        await image.readAsBytes(),
        filename: image.name,
<<<<<<< HEAD
        contentType: MediaType(
          mimeParts[0],
          mimeParts[1],
        ),
=======
        contentType: MediaType(mimeParts[0], mimeParts[1]),
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  // DELETE AVATAR
  static Future<dynamic> deleteAvatar() async {
<<<<<<< HEAD
    return await delete(
      '/profile/avatar',
      withToken: true,
    );
=======
    return await delete('/profile/avatar', withToken: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
  }

  // RESPONSE HANDLER
  static dynamic _handleResponse(http.Response response) {
    if (response.body.isEmpty) {
<<<<<<< HEAD
      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {};
      }

      throw Exception(
        'Terjadi kesalahan: ${response.statusCode}',
      );
=======
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {};
      }

      throw Exception('Terjadi kesalahan: ${response.statusCode}');
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
    }

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Respons server bukan JSON yang valid');
    }

<<<<<<< HEAD
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
=======
    if (response.statusCode >= 200 && response.statusCode < 300) {
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
      return body;
    }

    throw Exception(
      body is Map
          ? body['message']?.toString() ??
<<<<<<< HEAD
              'Terjadi kesalahan: ${response.statusCode}'
=======
                'Terjadi kesalahan: ${response.statusCode}'
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
          : 'Terjadi kesalahan: ${response.statusCode}',
    );
  }
}
