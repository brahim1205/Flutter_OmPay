import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../../shared/services/storage_service.dart';
import '../constants/app_constants.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final User? user;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    User? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthNotifier(this._apiService) : super(const AuthState()) {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    final token = await StorageService.getString(AppConstants.tokenKey);
    final refreshToken = await StorageService.getString(AppConstants.refreshTokenKey);

    if (token != null && refreshToken != null) {
      // TODO: Validate token and refresh if needed
      // For now, assume user is authenticated
      state = state.copyWith(isAuthenticated: true);
    }
  }

  Future<void> register({
    required String name,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.register(
        name: name,
        phoneNumber: phoneNumber,
        password: password,
        email: email,
      );

      state = state.copyWith(
        isLoading: false,
        error: null,
      );

      // Registration successful, user needs to verify OTP
      return;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _apiService.getErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> login({
    required String phoneNumber,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.login(
        phoneNumber: phoneNumber,
        password: password,
      );

      final userData = response['data'];
      final user = User.fromJson(userData['user']);

      // Store tokens securely
      await StorageService.setString(AppConstants.tokenKey, userData['accessToken']);
      await StorageService.setString(AppConstants.refreshTokenKey, userData['refreshToken']);

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: user,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _apiService.getErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> verifyOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.verifyOTP(
        phoneNumber: phoneNumber,
        otp: otp,
      );

      state = state.copyWith(
        isLoading: false,
        error: null,
      );

      // OTP verified successfully
      return;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _apiService.getErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> sendOTP({
    required String phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _apiService.sendOTP(phoneNumber: phoneNumber);

      state = state.copyWith(
        isLoading: false,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _apiService.getErrorMessage(error),
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Call logout endpoint
      await _apiService.post('/auth/logout');

      // Clear stored tokens
      await StorageService.remove(AppConstants.tokenKey);
      await StorageService.remove(AppConstants.refreshTokenKey);

      state = const AuthState();
    } catch (error) {
      // Even if API call fails, clear local data
      await StorageService.remove(AppConstants.tokenKey);
      await StorageService.remove(AppConstants.refreshTokenKey);

      state = const AuthState();
    }
  }

  Future<void> refreshToken() async {
    try {
      final refreshToken = await StorageService.getString(AppConstants.refreshTokenKey);
      if (refreshToken == null) {
        throw Exception('No refresh token available');
      }

      final response = await _apiService.refreshToken(refreshToken: refreshToken);

      // Update stored access token
      await StorageService.setString(AppConstants.tokenKey, response['data']['accessToken']);
    } catch (error) {
      // If refresh fails, logout user
      await logout();
      rethrow;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiService = ApiService();
  return AuthNotifier(apiService);
});