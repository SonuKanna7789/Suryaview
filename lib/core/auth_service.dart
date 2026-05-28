import 'package:dio/dio.dart';
import 'api_service.dart';
import 'constants.dart';

// ── DTOs ──────────────────────────────────────────────────────────────────────

class RegisterRequest {
  final String name;
  final String phone;
  final String password;
  final String? email;
  final String language;

  const RegisterRequest({
    required this.name,
    required this.phone,
    required this.password,
    this.email,
    this.language = 'te',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'password': password,
        if (email != null) 'email': email,
        'language': language,
      };
}

class LoginRequest {
  final String phone;
  final String password;

  const LoginRequest({required this.phone, required this.password});

  Map<String, dynamic> toJson() => {'phone': phone, 'password': password};
}

class AuthUser {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String language;
  final String role;
  final bool isVerified;
  final String? profilePhotoUrl;
  final DateTime createdAt;

  const AuthUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.language,
    required this.role,
    required this.isVerified,
    this.profilePhotoUrl,
    required this.createdAt,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String?,
        language: json['language'] as String,
        role: json['role'] as String,
        isVerified: json['isVerified'] as bool,
        profilePhotoUrl: json['profilePhotoUrl'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class AuthResult {
  final String token;
  final AuthUser user;

  const AuthResult({required this.token, required this.user});
}

// ── Service ───────────────────────────────────────────────────────────────────

class AuthService {
  final ApiService _api;

  AuthService({ApiService? api}) : _api = api ?? apiService;

  Future<AuthResult> register(RegisterRequest request) async {
    try {
      final response = await _api.post(
        ApiEndpoints.register,
        data: request.toJson(),
      );
      final token = response.data['token'] as String;
      await _api.saveToken(token);
      return AuthResult(
        token: token,
        user: AuthUser.fromJson(response.data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw _toMessage(e);
    }
  }

  Future<AuthResult> login(LoginRequest request) async {
    try {
      final response = await _api.post(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      final token = response.data['token'] as String;
      await _api.saveToken(token);
      return AuthResult(
        token: token,
        user: AuthUser.fromJson(response.data['user'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw _toMessage(e);
    }
  }

  Future<AuthUser> me() async {
    try {
      final response = await _api.get(ApiEndpoints.me);
      return AuthUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _toMessage(e);
    }
  }

  Future<void> logout() => _api.clearToken();

  // Pulls the { message: "..." } body the API always sends on errors.
  String _toMessage(DioException e) {
    final body = e.response?.data;
    if (body is Map && body.containsKey('message')) {
      return body['message'] as String;
    }
    return e.message ?? 'Something went wrong';
  }
}

final authService = AuthService();
