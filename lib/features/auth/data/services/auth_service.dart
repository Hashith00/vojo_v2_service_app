import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';

class AuthService {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthService({ApiClient? apiClient, FlutterSecureStorage? storage})
    : _apiClient = apiClient ?? ApiClient(),
      _storage = storage ?? const FlutterSecureStorage();

  Future<void> login(String email, String pin) async {
    try {
      final response = await _apiClient.post('/service-auth/login', {
        'email': email,
        'password': pin,
      });

      // API returns { status: "success", data: { token: "...", user: ... } }
      print('[AuthService] Login response data: ${response['data']}');
      if (response['data'] != null && response['data']['token'] != null) {
        print(
          '[AuthService] Saving token: ${response['data']['token'].substring(0, 10)}...',
        );
        await _storage.write(
          key: 'auth_token',
          value: response['data']['token'],
        );
        // Store user info if needed
        // await _storage.write(key: 'user_id', value: response['data']['user']['id']);
      } else {
        throw Exception('Token not found in response');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }
}
