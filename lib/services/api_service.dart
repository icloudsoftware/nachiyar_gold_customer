import 'dart:convert';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:dio/dio.dart';

class ApiServices {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 15),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  static String _buildSecureUrl(String slug) {
    final base = ApiConstant.BASEURL.endsWith('/')
        ? ApiConstant.BASEURL
        : '${ApiConstant.BASEURL}/';
    final cleanSlug = slug.startsWith('/') ? slug.substring(1) : slug;
    final url = '$base$cleanSlug';
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw StateError('Only HTTPS API endpoints are permitted.');
    }
    return url;
  }

  static Map<String, dynamic> _parseResponseData(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    if (data is String && data.trim().isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    }
    return {'status': false, 'success': false, 'message': 'Invalid response'};
  }

  static Future<Map<String, dynamic>> get({required String slug}) async {
    try {
      final response = await _dio.get(_buildSecureUrl(slug));
      return _parseResponseData(response.data);
    } catch (_) {
      return {
        'status': false,
        'success': false,
        'message': 'Something Went Wrong',
      };
    }
  }

  static Future<Map<String, dynamic>> post({
    required String slug,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.post(
        _buildSecureUrl(slug),
        data: jsonEncode(body),
        options: Options(headers: const {'Content-Type': 'application/json'}),
      );
      return _parseResponseData(response.data);
    } catch (_) {
      return {
        'status': false,
        'success': false,
        'message': 'Unable to reach server. Please try again.',
      };
    }
  }
}
