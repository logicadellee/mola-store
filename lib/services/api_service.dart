import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class ApiService {
  static const String baseUrl = 'https://mola.forloop.my.id/api';

  static const String apiKey = 'moL@-2026';

  static Future<Map<String, String>> headers({bool withToken = false}) async {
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

  static Future<dynamic> get(String endpoint, {bool withToken = false}) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await headers(withToken: withToken),
    );

    return _handleResponse(response);
  }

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

  // MULTIPART UNTUK UPLOAD GAMBAR
  static Future<dynamic> multipart(
    String endpoint, {
    Map<String, dynamic> data = const {},
    required XFile image,
    String fileField = 'image',
    bool withToken = true,
    bool isUpdate = false,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    final requestHeaders = await headers(withToken: withToken);

    requestHeaders.remove('Content-Type');

    if (withToken && !requestHeaders.containsKey('Authorization')) {
      throw Exception('Silakan login kembali');
    }

    request.headers.addAll(requestHeaders);

    data.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value is bool
            ? (value ? '1' : '0')
            : value.toString();
      }
    });

    if (isUpdate) {
      request.fields['_method'] = 'PUT';
    }

    final bytes = await image.readAsBytes();

    final mimeType =
        lookupMimeType(image.name, headerBytes: bytes) ??
        'application/octet-stream';

    const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];

    if (!allowedTypes.contains(mimeType)) {
      throw Exception('Gunakan gambar JPG, JPEG, PNG, atau WEBP');
    }

    final mimeParts = mimeType.split('/');

    request.files.add(
      http.MultipartFile.fromBytes(
        fileField,
        bytes,
        filename: image.name,
        contentType: MediaType(mimeParts[0], mimeParts[1]),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  // AVATAR MILIK BAGIAN ELLA
  static Future<dynamic> uploadAvatar(XFile image) async {
    if (await image.length() > 2 * 1024 * 1024) {
      throw Exception('Ukuran avatar maksimal 2 MB');
    }

    return multipart(
      '/profile/avatar',
      image: image,
      fileField: 'avatar',
      withToken: true,
    );
  }

  static Future<dynamic> deleteAvatar() {
    return delete('/profile/avatar', withToken: true);
  }

  static dynamic _handleResponse(http.Response response) {
    final success = response.statusCode >= 200 && response.statusCode < 300;

    if (response.body.isEmpty) {
      if (success) return {};

      throw Exception('Terjadi kesalahan: ${response.statusCode}');
    }

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respons server bukan JSON yang valid '
        '(${response.statusCode})',
      );
    }

    if (success && !(body is Map && body['success'] == false)) {
      return body;
    }

    throw Exception(
      body is Map
          ? body['message']?.toString() ??
                'Terjadi kesalahan: ${response.statusCode}'
          : 'Terjadi kesalahan: ${response.statusCode}',
    );
  }
}
