import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:scrapbazar/const/api_const.dart';
import 'package:scrapbazar/const/api_const_endpoint.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = ApiConstant.baseUrl;

  static Future<Map<String, String>> _getHeaders({bool withAuth = false,}) async {
    final headers = {ApiConstant.contentType: ApiConstant.applicationJson};
    if (withAuth) {
      final token = await AuthService.getToken();
      if (token != null) {
        headers[ApiConstant.authorization] = 'Bearer $token';
      }
    }

    return headers;
  }

  static Future<ApiResponse<User>> login({
    required String mobile,
    required String otp,
  }) async {
    try {
      print('🔐 Login attempt: mobile=$mobile, otp=$otp');
      
      final response = await http.post(
        Uri.parse(baseUrl + ApiConstantEndpoint.login),
        headers: await _getHeaders(),
        body: jsonEncode({'mobile': mobile, 'otp': otp}),
      );

      print('📡 Login response status: ${response.statusCode}');
      print('📡 Login response body: ${response.body}');

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        User user;
        String? token;
        
        if (responseData['data'] != null) {
          user = User.fromJson(responseData['data']);
          token = responseData['data']['token'] ?? responseData['token'];
        } else if (responseData['user'] != null) {
          user = User.fromJson(responseData['user']);
          token = responseData['token'];
        } else {
          user = User.fromJson(responseData);
          token = responseData['token'];
        }

        // Save token if available
        if (token != null && token.isNotEmpty) {
          await AuthService.saveToken(token);
          user = user.copyWith(token: token);
        }

        // Save user data
        await AuthService.saveUser(user);

        print('✅ Login successful: user ID=${user.id}, name=${user.name}');

        return ApiResponse.success(
          user,
          message: responseData['message'] ?? 'Login successful',
          statusCode: response.statusCode,
        );
      } else {
        print('❌ Login failed: ${responseData['message']}');
        return ApiResponse.error(
          responseData['message'] ?? 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('❌ Login error: $e');
      return ApiResponse.error(
        'Network error: ${e.toString()}',
        statusCode: 500,
      );
    }
  }

  /// Fetch all products from API
  /// Must be called after successful login
  static Future<ApiResponse<List<Product>>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl + ApiConstantEndpoint.allProducts),
        headers: await _getHeaders(withAuth: true),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<Product> products = [];

        // Handle different response structures
        // API returns nested array [[{...}, {...}]]
        if (responseData is List) {
          if (responseData.isNotEmpty && responseData[0] is List) {
            // Handle nested array [[...]]
            products = Product.listFromJson(responseData[0]);
          } else if (responseData.isNotEmpty) {
            // Handle flat array [{...}, {...}]
            products = Product.listFromJson(responseData);
          }
          return ApiResponse.success(
            products,
            message: 'Products fetched successfully',
            statusCode: response.statusCode,
          );
        } else if (responseData is Map<String, dynamic>) {
          // Handle object response with data/products field
          if (responseData['data'] != null && responseData['data'] is List) {
            products = Product.listFromJson(responseData['data']);
          } else if (responseData['products'] != null &&
              responseData['products'] is List) {
            products = Product.listFromJson(responseData['products']);
          }
          return ApiResponse.success(
            products,
            message: responseData['message'] ?? 'Products fetched successfully',
            statusCode: response.statusCode,
          );
        }

        return ApiResponse.success(
          products,
          message: 'Products fetched successfully',
          statusCode: response.statusCode,
        );
      } else {
        String errorMessage = 'Failed to fetch products';
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? errorMessage;
        }
        return ApiResponse.error(
          errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(
        'Network error: ${e.toString()}',
        statusCode: 500,
      );
    }
  }

  /// Update user profile
  /// Uses the user ID from login response
  static Future<ApiResponse<User>> updateProfile({
    required int id,
    required String firstName,
    required String email,
  }) async {
    try {
      final body = <String, dynamic>{
        'id': id,
        'first_name': firstName,
        'email': email,
      };

      final response = await http.post(
        Uri.parse(baseUrl + ApiConstantEndpoint.updateProfile),
        headers: await _getHeaders(withAuth: true),
        body: jsonEncode(body),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User user;

        if (responseData['data'] != null) {
          user = User.fromJson(responseData['data']);
        } else if (responseData['user'] != null) {
          user = User.fromJson(responseData['user']);
        } else {
          user = User.fromJson(responseData);
        }

        // Note: Auth provider will handle saving the merged user data
        // to preserve all fields including user ID

        return ApiResponse.success(
          user,
          message: responseData['message'] ?? 'Profile updated successfully',
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          responseData['message'] ?? 'Failed to update profile',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(
        'Network error: ${e.toString()}',
        statusCode: 500,
      );
    }
  }

  /// Logout user - clear stored token and user data
  static Future<void> logout() async {
    await AuthService.clearToken();
  }
}
