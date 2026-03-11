import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../models/questionnaire_model.dart';
import '../models/submission_model.dart';
import '../../core/constants/app_constants.dart';

class HiveService {
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(appDocumentDir.path);

      // Register adapters
      Hive.registerAdapter(UserModelAdapter());
      Hive.registerAdapter(QuestionnaireModelAdapter());
      Hive.registerAdapter(QuestionAdapter());
      Hive.registerAdapter(AnswerAdapter());
      Hive.registerAdapter(SubmissionModelAdapter());

      // Only clear data if this is a fresh install or schema migration is needed
      // Commented out to preserve offline data between app restarts
      // try {
      //   await Hive.deleteBoxFromDisk(AppConstants.userBox);
      //   await Hive.deleteBoxFromDisk(AppConstants.submissionBox);
      // } catch (e) {
      //   // Ignore if boxes don't exist yet
      // }

      // Open boxes
      await Hive.openBox<UserModel>(AppConstants.userBox);
      await Hive.openBox<SubmissionModel>(AppConstants.submissionBox);

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize Hive: $e');
    }
  }

  // User operations
  static Future<void> saveUser(UserModel user) async {
    final box = Hive.box<UserModel>(AppConstants.userBox);
    await box.put(AppConstants.currentUserKey, user);
  }

  static Future<void> clearAllData() async {
    try {
      await Hive.deleteBoxFromDisk(AppConstants.userBox);
      await Hive.deleteBoxFromDisk(AppConstants.submissionBox);
    } catch (e) {
      print('Error clearing Hive data: $e');
    }
  }

  static UserModel? getCurrentUser() {
    final box = Hive.box<UserModel>(AppConstants.userBox);
    return box.get(AppConstants.currentUserKey);
  }

  static Future<void> clearCurrentUser() async {
    final box = Hive.box<UserModel>(AppConstants.userBox);
    await box.delete(AppConstants.currentUserKey);
  }

  // Submission operations
  static Future<void> saveSubmission(SubmissionModel submission) async {
    final box = Hive.box<SubmissionModel>(AppConstants.submissionBox);
    await box.put(submission.id, submission);
  }

  static List<SubmissionModel> getAllSubmissions() {
    final box = Hive.box<SubmissionModel>(AppConstants.submissionBox);
    return box.values.toList();
  }

  static List<SubmissionModel> getSubmissionsByUser(String userPhone) {
    final box = Hive.box<SubmissionModel>(AppConstants.submissionBox);
    return box.values
        .where((submission) => submission.userPhone == userPhone)
        .toList();
  }

  static Future<void> clearAllSubmissions() async {
    final box = Hive.box<SubmissionModel>(AppConstants.submissionBox);
    await box.clear();
  }

  static Future<void> close() async {
    await Hive.close();
    _isInitialized = false;
  }
}
