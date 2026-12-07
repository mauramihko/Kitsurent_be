import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthUser {
  const AuthUser({required this.name, required this.email});

  final String name;
  final String email;
}

class UserProfileDetails {
  const UserProfileDetails({
    this.address = '',
    this.walletProvider = '',
    this.walletAccount = '',
  });

  final String address;
  final String walletProvider;
  final String walletAccount;

  bool get hasWallet => walletProvider.isNotEmpty && walletAccount.isNotEmpty;
}

class AuthService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );
  static final ValueNotifier<AuthUser?> currentUser = ValueNotifier<AuthUser?>(
    null,
  );
  static final ValueNotifier<UserProfileDetails> profileDetails =
      ValueNotifier<UserProfileDetails>(const UserProfileDetails());

  static void logout() {
    currentUser.value = null;
    profileDetails.value = const UserProfileDetails();
  }

  static void updateProfileDetails(UserProfileDetails details) {
    profileDetails.value = details;
  }

  static void updateUserName(String name) {
    final user = currentUser.value;
    if (user == null) return;

    currentUser.value = AuthUser(name: name, email: user.email);
  }

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;

    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return 'http://$host:5000/api/users';
  }

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final data = jsonDecode(response.body);

    return {'statusCode': response.statusCode, 'data': data};
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final result = await _post('register', {
        'name': name,
        'email': email,
        'password': password,
      });
      final statusCode = result['statusCode'] as int;
      final data = result['data'] as Map<String, dynamic>;
      final success = statusCode == 201 || statusCode == 200;
      if (success) {
        _setCurrentUser(email: email, name: name, response: data);
      }

      return {
        'success': success,
        'message': data['message'] ?? 'Registrasi selesai',
        'data': data,
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final result = await _post('login', {
        'email': email,
        'password': password,
      });
      final statusCode = result['statusCode'] as int;
      final data = result['data'] as Map<String, dynamic>;
      final success = statusCode == 200;
      if (success) {
        _setCurrentUser(email: email, response: data);
      }

      return {
        'success': success,
        'message': data['message'] ?? 'Login selesai',
        'token': data['token'],
        'data': data,
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  static void _setCurrentUser({
    required String email,
    String? name,
    Object? response,
  }) {
    final normalizedEmail = email.trim();
    final resolvedName = (name?.trim().isNotEmpty ?? false)
        ? name!.trim()
        : _findString(response, const [
                'name',
                'username',
                'fullName',
                'full_name',
              ]) ??
              _emailUsername(normalizedEmail);
    currentUser.value = AuthUser(
      name: resolvedName,
      email: _findString(response, const ['email']) ?? normalizedEmail,
    );
    profileDetails.value = const UserProfileDetails();
  }

  static String _emailUsername(String email) {
    final username = email.split('@').first.trim();
    return username.isEmpty ? email : username;
  }

  static String? _findString(Object? source, List<String> keys) {
    if (source is! Map) return null;

    for (final key in keys) {
      final value = source[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    for (final key in const ['user', 'data', 'profile']) {
      final value = _findString(source[key], keys);
      if (value != null) return value;
    }

    return null;
  }
}
