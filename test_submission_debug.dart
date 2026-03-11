import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'lib/controllers/auth_controller.dart';
import 'lib/controllers/questionnaire_controller.dart';
import 'lib/data/models/user_model.dart';
import 'lib/data/models/questionnaire_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase and Hive (simplified for testing)
  await initServices();
  
  // Test submission flow
  await testSubmission();
}

Future<void> initServices() async {
  // This would normally be done in main.dart
  print('Initializing services...');
  // Add actual initialization here if needed
}

Future<void> testSubmission() async {
  print('=== Testing Questionnaire Submission ===');
  
  // Test 1: Check authentication
  final authController = Get.put(AuthController());
  print('Auth controller initialized');
  
  // Test 2: Check questionnaire controller
  final questionnaireController = Get.put(QuestionnaireController());
  print('Questionnaire controller initialized');
  
  // Test 3: Create mock data
  final mockQuestionnaire = QuestionnaireModel(
    id: 'test-1',
    title: 'Test Questionnaire',
    description: 'A test questionnaire for debugging',
    questions: [
      Question(
        id: 'q1',
        text: 'Test question 1',
        options: ['Option A', 'Option B', 'Option C', 'Option D'],
      ),
      Question(
        id: 'q2', 
        text: 'Test question 2',
        options: ['Option 1', 'Option 2', 'Option 3', 'Option 4'],
      ),
    ],
  );
  
  questionnaireController.setCurrentQuestionnaire(mockQuestionnaire);
  questionnaireController.selectAnswer('q1', 'Option A');
  questionnaireController.selectAnswer('q2', 'Option 1');
  
  print('Mock questionnaire created and answers selected');
  print('All questions answered: ${questionnaireController.areAllQuestionsAnswered()}');
  
  // Test 4: Try submission
  if (questionnaireController.areAllQuestionsAnswered()) {
    print('Attempting submission...');
    final result = await questionnaireController.submitQuestionnaire();
    print('Submission result: $result');
    
    if (questionnaireController.errorMessage.isNotEmpty) {
      print('Error message: ${questionnaireController.errorMessage}');
    }
  } else {
    print('Cannot submit - not all questions answered');
  }
  
  print('=== Test Complete ===');
}
