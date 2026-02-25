import 'package:quizzard_app/config/api_config.dart';
import 'package:quizzard_app/services/api_service.dart';

class TeacherService {
  // ─── Profile ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> getProfile() async {
    return await ApiService.get(ApiConfig.teacherProfile);
  }

  // ─── Quiz Management ───────────────────────────────────────

  static Future<Map<String, dynamic>> getMyQuizzes() async {
    return await ApiService.get(ApiConfig.teacherQuizzes);
  }

  static Future<Map<String, dynamic>> getQuizDetail(int id) async {
    return await ApiService.get(ApiConfig.teacherQuizDetail(id));
  }

  static Future<Map<String, dynamic>> createQuiz(Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.teacherQuizzes, data);
  }

  static Future<Map<String, dynamic>> updateQuiz(int id, Map<String, dynamic> data) async {
    return await ApiService.put(ApiConfig.teacherUpdateQuiz(id), data);
  }

  static Future<Map<String, dynamic>> deleteQuiz(int id) async {
    return await ApiService.delete(ApiConfig.teacherDeleteQuiz(id));
  }

  static Future<Map<String, dynamic>> publishQuiz(int id) async {
    return await ApiService.patch(ApiConfig.teacherPublishQuiz(id));
  }

  static Future<Map<String, dynamic>> unpublishQuiz(int id) async {
    return await ApiService.patch(ApiConfig.teacherUnpublishQuiz(id));
  }

  static Future<Map<String, dynamic>> getQuizResults(int id) async {
    return await ApiService.get(ApiConfig.teacherQuizResults(id));
  }

  // ─── Question Management ───────────────────────────────────

  static Future<Map<String, dynamic>> addQuestion(int quizId, Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.teacherAddQuestion(quizId), data);
  }

  static Future<Map<String, dynamic>> updateQuestion(int id, Map<String, dynamic> data) async {
    return await ApiService.put(ApiConfig.teacherUpdateQuestion(id), data);
  }

  static Future<Map<String, dynamic>> deleteQuestion(int id) async {
    return await ApiService.delete(ApiConfig.teacherDeleteQuestion(id));
  }

  // ─── Choice Management ─────────────────────────────────────

  static Future<Map<String, dynamic>> addChoice(int questionId, Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.teacherAddChoice(questionId), data);
  }

  static Future<Map<String, dynamic>> updateChoice(int id, Map<String, dynamic> data) async {
    return await ApiService.put(ApiConfig.teacherUpdateChoice(id), data);
  }

  static Future<Map<String, dynamic>> deleteChoice(int id) async {
    return await ApiService.delete(ApiConfig.teacherDeleteChoice(id));
  }

  // ─── Matching Pair Management ──────────────────────────────

  static Future<Map<String, dynamic>> addMatchingPair(int questionId, Map<String, dynamic> data) async {
    return await ApiService.post(ApiConfig.teacherAddMatchingPair(questionId), data);
  }

  static Future<Map<String, dynamic>> updateMatchingPair(int id, Map<String, dynamic> data) async {
    return await ApiService.put(ApiConfig.teacherUpdateMatchingPair(id), data);
  }

  static Future<Map<String, dynamic>> deleteMatchingPair(int id) async {
    return await ApiService.delete(ApiConfig.teacherDeleteMatchingPair(id));
  }
}