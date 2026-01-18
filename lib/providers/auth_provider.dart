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

  Future<void> updateUser(int id, String firstName, String email) async {
    // Get current user data before updating
    final currentUser = state.value;
    
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await ApiService.updateProfile(
        id: id,
        firstName: firstName,
        email: email,
      );
      if (response.success && response.data != null) {
        // Merge the updated data with existing user data to preserve all fields
        // This ensures user ID and other fields are not lost
        final updatedUser = currentUser?.copyWith(
          id: response.data!.id ?? currentUser.id,
          name: response.data!.name ?? firstName,
          email: response.data!.email ?? email,
          mobile: response.data!.mobile ?? currentUser.mobile,
          address: response.data!.address ?? currentUser.address,
          city: response.data!.city ?? currentUser.city,
          state: response.data!.state ?? currentUser.state,
          pincode: response.data!.pincode ?? currentUser.pincode,
          token: response.data!.token ?? currentUser.token,
          profileImage: response.data!.profileImage ?? currentUser.profileImage,
          createdAt: response.data!.createdAt ?? currentUser.createdAt,
          updatedAt: response.data!.updatedAt ?? currentUser.updatedAt,
        ) ?? response.data;
        
        // Save the merged user data to local storage
        await AuthService.saveUser(updatedUser!);
        
        return updatedUser;
      } else {
        throw Exception(response.message ?? 'Failed to update profile');
      }
    });
  }

  Future<void> refreshUser() async {
    final user = await AuthService.getUser();
    if (user != null) {
      state = AsyncValue.data(user);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    await ApiService.logout();
    state = const AsyncValue.data(null);
  }
}
