class ApiConfig {
  // Set this to true when using physical device
  // Set this to false when using emulator
  static const bool usePhysicalDevice = false;

  static const String emulatorBaseUrl = 'http://10.0.2.2:8080/api';
  static const String physicalDeviceBaseUrl = 'http://10.213.107.155:8080/api';

  static String get baseUrl =>
      usePhysicalDevice ? physicalDeviceBaseUrl : emulatorBaseUrl;

  // Auth endpoints
  static String get register => '$baseUrl/auth/register';
  static String get login    => '$baseUrl/auth/login';
  static String get logout   => '$baseUrl/auth/logout';

  // Admin endpoints
  static String get adminUsers            => '$baseUrl/admin/users';
  static String get adminPendingUsers     => '$baseUrl/admin/users/pending';
  static String adminApproveUser(int id)  => '$baseUrl/admin/users/$id/approve';
  static String adminDeactivateUser(int id) => '$baseUrl/admin/users/$id/deactivate';

  static String get adminAnnouncements          => '$baseUrl/admin/announcements';
  static String adminUpdateAnnouncement(int id) => '$baseUrl/admin/announcements/$id';
  static String adminDeleteAnnouncement(int id) => '$baseUrl/admin/announcements/$id';

  // Teacher endpoints
  static String get teacherProfile  => '$baseUrl/teacher/profile';
  static String get teacherQuizzes  => '$baseUrl/teacher/quizzes';
  static String teacherQuizDetail(int id)   => '$baseUrl/teacher/quizzes/$id';
  static String teacherUpdateQuiz(int id)   => '$baseUrl/teacher/quizzes/$id';
  static String teacherDeleteQuiz(int id)   => '$baseUrl/teacher/quizzes/$id';
  static String teacherPublishQuiz(int id)  => '$baseUrl/teacher/quizzes/$id/publish';
  static String teacherUnpublishQuiz(int id) => '$baseUrl/teacher/quizzes/$id/unpublish';
  static String teacherQuizResults(int id)  => '$baseUrl/teacher/quizzes/$id/results';

  static String teacherAddQuestion(int quizId)       => '$baseUrl/teacher/quizzes/$quizId/questions';
  static String teacherUpdateQuestion(int id)        => '$baseUrl/teacher/questions/$id';
  static String teacherDeleteQuestion(int id)        => '$baseUrl/teacher/questions/$id';

  static String teacherAddChoice(int questionId)     => '$baseUrl/teacher/questions/$questionId/choices';
  static String teacherUpdateChoice(int id)          => '$baseUrl/teacher/choices/$id';
  static String teacherDeleteChoice(int id)          => '$baseUrl/teacher/choices/$id';

  static String teacherAddMatchingPair(int questionId) => '$baseUrl/teacher/questions/$questionId/pairs';
  static String teacherUpdateMatchingPair(int id)      => '$baseUrl/teacher/pairs/$id';
  static String teacherDeleteMatchingPair(int id)      => '$baseUrl/teacher/pairs/$id';

  // Student endpoints
  static String get studentProfile      => '$baseUrl/student/profile';
  static String get studentQuizzes      => '$baseUrl/student/quizzes';
  static String studentQuizDetail(int id)   => '$baseUrl/student/quizzes/$id';
  static String studentStartQuiz(int id)    => '$baseUrl/student/quizzes/$id/start';
  static String studentSubmitQuiz(int id)   => '$baseUrl/student/attempts/$id/submit';
  static String get studentAttempts         => '$baseUrl/student/attempts';
  static String studentAttemptDetail(int id) => '$baseUrl/student/attempts/$id';
  static String get studentAnnouncements    => '$baseUrl/student/announcements';
}