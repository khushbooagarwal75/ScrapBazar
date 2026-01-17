import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, User?>(() {
  return AuthController();
});

class AuthController extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    if (isLoggedIn) {
      return await AuthService.getUser();
    }
    return null;
  }

  Future<void> login(String mobile, String otp) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await ApiService.login(mobile: mobile, otp: otp);
      if (response.success && response.data != null) {
        return response.data;
      } else {
        throw Exception(response.message ?? 'Login failed');
      }
    });
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    await ApiService.logout();
    state = const AsyncValue.data(null);
  }
}
