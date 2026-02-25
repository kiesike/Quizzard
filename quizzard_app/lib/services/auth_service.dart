import 'package:quizzard_app/config/api_config.dart';
import 'package:quizzard_app/services/api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    return await ApiService.post(
      ApiConfig.register,
      {
        'name':                  name,
        'email':                 email,
        'password':              password,
        'password_confirmation': passwordConfirmation,
        'role':                  role,
      },
      requiresAuth: false,
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return await ApiService.post(
      ApiConfig.login,
      {
        'email':    email,
        'password': password,
      },
      requiresAuth: false,
    );
  }

  static Future<Map<String, dynamic>> logout() async {
    return await ApiService.post(ApiConfig.logout, {});
  }
}