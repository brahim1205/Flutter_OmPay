import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import '../models/user.dart';
import '../models/transaction.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late final Dio _dio;

  factory ApiService() {
    return _instance;
  }

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectionTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.addAll([
      // Auth interceptor
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _getAuthToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token expired, try refresh
            final newToken = await _refreshToken();
            if (newToken != null) {
              error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
              final response = await _dio.fetch(error.requestOptions);
              handler.resolve(response);
              return;
            }
          }
          handler.next(error);
        },
      ),

      // Logging interceptor (only in debug mode)
      if (kDebugMode)
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
        ),
    ]);
  }

  Future<String?> _getAuthToken() async {
    // TODO: Implement token retrieval from secure storage
    return null;
  }

  Future<String?> _refreshToken() async {
    // TODO: Implement token refresh logic
    return null;
  }

  // Generic GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  // Generic POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  // Generic PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  // Generic DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  // Auth endpoints
  Future<Map<String, dynamic>> register({
    required String name,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    final response = await post('/auth/register', data: {
      'name': name,
      'phoneNumber': phoneNumber,
      'password': password,
      'email': email,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> login({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await post('/auth/login', data: {
      'phoneNumber': phoneNumber,
      'password': password,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> verifyOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    final response = await post('/auth/verify-otp', data: {
      'phoneNumber': phoneNumber,
      'otp': otp,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> sendOTP({
    required String phoneNumber,
  }) async {
    final response = await post('/auth/send-otp', data: {
      'phoneNumber': phoneNumber,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  }) async {
    final response = await post('/auth/refresh', data: {
      'refreshToken': refreshToken,
    });

    return response.data;
  }

  // Transaction endpoints
  Future<Map<String, dynamic>> createTransaction({
    required String type,
    required double amount,
    required String description,
    String? recipientPhone,
    String? recipientName,
  }) async {
    final response = await post('/transactions', data: {
      'type': type,
      'amount': amount,
      'description': description,
      'recipientPhone': recipientPhone,
      'recipientName': recipientName,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> getUserTransactions({
    int page = 1,
    int limit = 20,
    String? type,
    String? status,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };

    if (type != null) queryParams['type'] = type;
    if (status != null) queryParams['status'] = status;
    if (dateFrom != null) queryParams['dateFrom'] = dateFrom.toIso8601String();
    if (dateTo != null) queryParams['dateTo'] = dateTo.toIso8601String();

    final response = await get('/transactions', queryParameters: queryParams);
    return response.data;
  }

  Future<Map<String, dynamic>> getTransactionStats() async {
    final response = await get('/transactions/stats');
    return response.data;
  }

  Future<Map<String, dynamic>> cancelTransaction(String transactionId) async {
    final response = await put('/transactions/$transactionId/cancel');
    return response.data;
  }

  // Wallet endpoints
  Future<Map<String, dynamic>> getWalletBalance() async {
    final response = await get('/wallet/balance');
    return response.data;
  }

  Future<Map<String, dynamic>> rechargeWallet({
    required String method,
    required double amount,
    String? phoneNumber,
    String? cardNumber,
  }) async {
    final response = await post('/wallet/recharge', data: {
      'method': method,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'cardNumber': cardNumber,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> withdrawMoney({
    required double amount,
    required String agentCode,
  }) async {
    final response = await post('/wallet/withdraw', data: {
      'amount': amount,
      'agentCode': agentCode,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> transferMoney({
    required String recipientPhone,
    required double amount,
    required String description,
  }) async {
    final response = await post('/wallet/transfer', data: {
      'recipientPhone': recipientPhone,
      'amount': amount,
      'description': description,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> getWalletHistory({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await get('/wallet/history', queryParameters: {
      'page': page,
      'limit': limit,
    });

    return response.data;
  }

  Future<Map<String, dynamic>> getWalletStats() async {
    final response = await get('/wallet/stats');
    return response.data;
  }

  // Error handling
  String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Délai de connexion dépassé. Vérifiez votre connexion internet.';
        case DioExceptionType.sendTimeout:
          return 'Délai d\'envoi dépassé. Réessayez.';
        case DioExceptionType.receiveTimeout:
          return 'Délai de réception dépassé. Réessayez.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final data = error.response?.data;

          if (statusCode == 400) {
            return data?['message'] ?? 'Données invalides';
          } else if (statusCode == 401) {
            return 'Session expirée. Reconnectez-vous.';
          } else if (statusCode == 403) {
            return 'Accès non autorisé';
          } else if (statusCode == 404) {
            return 'Service non trouvé';
          } else if (statusCode == 409) {
            return data?['message'] ?? 'Conflit de données';
          } else if (statusCode == 500) {
            return 'Erreur serveur. Réessayez plus tard.';
          }
          return 'Erreur serveur (${statusCode})';
        case DioExceptionType.cancel:
          return 'Requête annulée';
        default:
          return 'Erreur réseau. Vérifiez votre connexion.';
      }
    }

    return error?.toString() ?? 'Erreur inconnue';
  }
}