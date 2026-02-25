import 'package:quizzard_app/config/api_config.dart';
import 'package:quizzard_app/services/api_service.dart';

class AdminService {
  // ─── Users ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getAllUsers() async {
    final result = await ApiService.get(ApiConfig.adminUsers);
    if (result['success'] && result['users'] != null) {
      result['data'] = result['users'];
    }
    return result;
  }

  static Future<Map<String, dynamic>> getPendingUsers() async {
    final result = await ApiService.get(ApiConfig.adminPendingUsers);
    if (result['success'] && result['users'] != null) {
      result['data'] = result['users'];
    }
    return result;
  }

  static Future<Map<String, dynamic>> approveUser(int id) async {
    return await ApiService.patch(ApiConfig.adminApproveUser(id));
  }

  static Future<Map<String, dynamic>> deactivateUser(int id) async {
    return await ApiService.patch(ApiConfig.adminDeactivateUser(id));
  }

  // ─── Announcements ─────────────────────────────────────────

  static Future<Map<String, dynamic>> getAllAnnouncements() async {
    final result = await ApiService.get(ApiConfig.adminAnnouncements);
    if (result['success'] && result['announcements'] != null) {
      result['data'] = result['announcements'];
    }
    return result;
  }

  static Future<Map<String, dynamic>> createAnnouncement({
    required String title,
    required String body,
  }) async {
    return await ApiService.post(ApiConfig.adminAnnouncements, {
      'title': title,
      'body':  body,
    });
  }

  static Future<Map<String, dynamic>> updateAnnouncement({
    required int id,
    required String title,
    required String body,
  }) async {
    return await ApiService.put(ApiConfig.adminUpdateAnnouncement(id), {
      'title': title,
      'body':  body,
    });
  }

  static Future<Map<String, dynamic>> deleteAnnouncement(int id) async {
    return await ApiService.delete(ApiConfig.adminDeleteAnnouncement(id));
  }
}