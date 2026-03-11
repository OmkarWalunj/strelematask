import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../data/models/questionnaire_model.dart';
import '../data/models/submission_model.dart';
import '../data/models/user_model.dart';
import '../data/services/firebase_questionnaire_service.dart';
import '../data/services/questionnaire_initializer.dart';
import '../data/local/hive_service.dart';
import '../core/services/location_service.dart';
import '../core/services/firebase_service.dart';
import '../controllers/auth_controller.dart';

class QuestionnaireController extends GetxController {
  final RxList<QuestionnaireModel> _questionnaires = <QuestionnaireModel>[].obs;
  final RxMap<String, String> _selectedAnswers = <String, String>{}.obs;
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;
  final Rx<QuestionnaireModel?> _currentQuestionnaire = Rx<QuestionnaireModel?>(null);
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseQuestionnaireService _questionnaireService = FirebaseQuestionnaireService();
  AuthController get _authController {
    try {
      return Get.find<AuthController>();
    } catch (e) {
      // Try to put it if not found
      return Get.put(AuthController());
    }
  }

  // Getters
  List<QuestionnaireModel> get questionnaires => _questionnaires;
  Map<String, String> get selectedAnswers => _selectedAnswers;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  QuestionnaireModel? get currentQuestionnaire => _currentQuestionnaire.value;

  @override
  void onInit() {
    super.onInit();
    _loadQuestionnaires();
  }

  Future<void> loadQuestionnaires() async {
    await _loadQuestionnaires();
  }

  Future<void> _loadQuestionnaires() async {
    _isLoading.value = true;
    _errorMessage.value = '';
    
    try {
      _questionnaires.value = await _questionnaireService.getQuestionnaires();
      
      // If no questionnaires exist, try to initialize them
      if (_questionnaires.isEmpty) {
        try {
          await QuestionnaireInitializer().initializeQuestionnaires();
          _questionnaires.value = await _questionnaireService.getQuestionnaires();
        } catch (initError) {
          print('Failed to initialize questionnaires: $initError');
          _errorMessage.value = 'No questionnaires available. Please try again later.';
        }
      }
    } catch (e) {
      _errorMessage.value = 'Failed to load questionnaires: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  void setCurrentQuestionnaire(QuestionnaireModel questionnaire) {
    _currentQuestionnaire.value = questionnaire;
    _selectedAnswers.clear();
    _errorMessage.value = '';
  }

  void selectAnswer(String questionId, String answer) {
    _selectedAnswers[questionId] = answer;
  }

  String? getSelectedAnswer(String questionId) {
    return _selectedAnswers[questionId];
  }

  bool areAllQuestionsAnswered() {
    if (_currentQuestionnaire.value == null) return false;
    
    return _currentQuestionnaire.value!.questions.every(
      (question) => _selectedAnswers.containsKey(question.id),
    );
  }

  Future<bool> submitQuestionnaire() async {
    if (_currentQuestionnaire.value == null) {
      _errorMessage.value = 'No questionnaire selected';
      return false;
    }

    if (!areAllQuestionsAnswered()) {
      _errorMessage.value = 'Please answer all questions before submitting';
      return false;
    }

    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      // Get current location
      print('Getting location...');
      final position = await LocationService.getCurrentLocation();
      
      if (position == null) {
        _errorMessage.value = 'Unable to get your location. Please enable location services.';
        print('Location error: Unable to get location');
        return false;
      }
      print('Location obtained: ${position.latitude}, ${position.longitude}');

      // Get current user - check both AuthController and Firebase
      UserModel? currentUser;
      
      try {
        // Try to get from AuthController first
        currentUser = _authController.currentUser;
        if (currentUser != null) {
          print('User found in AuthController: ${currentUser.email}');
        }
      } catch (e) {
        print('AuthController error: $e');
      }
      
      // If not found in AuthController, check Firebase directly
      if (currentUser == null) {
        final firebaseUser = _firebaseService.currentUser;
        if (firebaseUser != null) {
          // Create a basic user model from Firebase user
          currentUser = UserModel(
            email: firebaseUser.email ?? '',
            phone: 'Not set', // Will be updated from Firestore if needed
            firebaseUid: firebaseUser.uid,
            password: '', // Empty password for Firebase user
            createdAt: DateTime.now(),
          );
          print('User found in Firebase: ${currentUser.email}');
        } else {
          print('No Firebase user found');
        }
      }
      
      if (currentUser == null) {
        _errorMessage.value = 'User not logged in. Please login again.';
        print('Auth error: No user found in AuthController or Firebase');
        // Try to get user from Hive as last resort
        final hiveUser = HiveService.getCurrentUser();
        if (hiveUser != null) {
          currentUser = hiveUser;
          print('User found in Hive: ${currentUser.email}');
          _errorMessage.value = ''; // Clear error since we found user
        } else {
          print('No user found in Hive either');
        }
      }
      
      if (currentUser == null) {
        _errorMessage.value = 'User not logged in. Please login again.';
        print('Auth error: No user found anywhere');
        return false;
      }
      print('User authenticated: ${currentUser.email}');

      // Create submission
      final submission = SubmissionModel.create(
        questionnaireTitle: _currentQuestionnaire.value!.title,
        latitude: position.latitude,
        longitude: position.longitude,
        userPhone: currentUser.phone,
        userEmail: currentUser.email,
        firebaseUid: currentUser.firebaseUid,
      );
      print('Submission created: ${submission.id}');

      // Always save locally first for offline support
      print('Saving to local storage...');
      await HiveService.saveSubmission(submission);
      print('Local save successful');

      // Try to save to Firebase (will work if online, fail gracefully if offline)
      bool firebaseSaveSuccessful = false;
      try {
        print('Saving to Firebase...');
        await _firebaseService.submissionsCollection.add(submission.toFirebaseMap());
        print('Firebase save successful');
        firebaseSaveSuccessful = true;
      } catch (firebaseError) {
        print('Firebase save failed, will sync later: $firebaseError');
        // Don't fail the submission - it's saved locally
      }

      // Clear current questionnaire and answers
      _currentQuestionnaire.value = null;
      _selectedAnswers.clear();

      // Show appropriate success message
      if (firebaseSaveSuccessful) {
        Get.snackbar(
          'Success!',
          'Questionnaire submitted successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Saved Offline!',
          'Questionnaire saved locally. Will sync when online.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }

      return true;
    } catch (e) {
      print('Submission failed: $e');
      _errorMessage.value = 'Failed to submit questionnaire. Please try again.';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  void clearError() {
    _errorMessage.value = '';
  }

  void resetCurrentQuestionnaire() {
    _currentQuestionnaire.value = null;
    _selectedAnswers.clear();
    _errorMessage.value = '';
  }
}
