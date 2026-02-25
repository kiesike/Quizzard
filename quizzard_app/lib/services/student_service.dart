import 'package:quizzard_app/config/api_config.dart';
import 'package:quizzard_app/services/api_service.dart';

class StudentService {
  // ─── Profile ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> getProfile() async {
    return await ApiService.get(ApiConfig.studentProfile);
  }

  // ─── Quizzes ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> getAvailableQuizzes() async {
    return await ApiService.get(ApiConfig.studentQuizzes);
  }

  static Future<Map<String, dynamic>> getQuizDetail(int id) async {
    return await ApiService.get(ApiConfig.studentQuizDetail(id));
  }

  static Future<Map<String, dynamic>> startQuiz(int id) async {
    return await ApiService.post(ApiConfig.studentStartQuiz(id), {});
  }

  static Future<Map<String, dynamic>> submitQuiz(
      int attemptId, List<Map<String, dynamic>> answers) async {
    return await ApiService.post(
      ApiConfig.studentSubmitQuiz(attemptId),
      {'answers': answers},
    );
  }

  // ─── Attempts ──────────────────────────────────────────────

  static Future<Map<String, dynamic>> getMyAttempts() async {
    return await ApiService.get(ApiConfig.studentAttempts);
  }

  static Future<Map<String, dynamic>> getAttemptDetail(int id) async {
    return await ApiService.get(ApiConfig.studentAttemptDetail(id));
  }

  // ─── Announcements ─────────────────────────────────────────

  static Future<Map<String, dynamic>> getAnnouncements() async {
    return await ApiService.get(ApiConfig.studentAnnouncements);
  }
}