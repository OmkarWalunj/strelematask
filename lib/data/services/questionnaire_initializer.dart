import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/questionnaire_model.dart';

class QuestionnaireInitializer {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'questionnaires';

  Future<void> initializeQuestionnaires() async {
    try {
      // Check if user is authenticated
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to initialize questionnaires');
      }

      // Check if questionnaires already exist
      final existingDocs = await _firestore.collection(_collection).limit(1).get();
      if (existingDocs.docs.isNotEmpty) {
        print('Questionnaires already exist in Firestore');
        return;
      }

      // Create the two questionnaires
      final questionnaires = [
        QuestionnaireModel(
          id: '1',
          title: 'Technology Survey',
          description: 'A comprehensive survey about your technology preferences and usage patterns.',
          questions: [
            Question(
              id: 'q1',
              text: 'What is your primary programming language?',
              options: ['JavaScript', 'Python', 'Java', 'C++'],
            ),
            Question(
              id: 'q2',
              text: 'How many years of programming experience do you have?',
              options: ['0-1 years', '2-3 years', '4-5 years', '5+ years'],
            ),
            Question(
              id: 'q3',
              text: 'Which mobile framework do you prefer?',
              options: ['Flutter', 'React Native', 'Native iOS/Android', 'None'],
            ),
            Question(
              id: 'q4',
              text: 'What type of applications do you enjoy building most?',
              options: ['Mobile Apps', 'Web Apps', 'Desktop Apps', 'Backend Systems'],
            ),
            Question(
              id: 'q5',
              text: 'How do you stay updated with technology trends?',
              options: ['Blogs', 'YouTube', 'Documentation', 'Social Media'],
            ),
          ],
        ),
        QuestionnaireModel(
          id: '2',
          title: 'Workplace Preferences',
          description: 'Understand your work style and environment preferences for better productivity.',
          questions: [
            Question(
              id: 'q1',
              text: 'What is your preferred work environment?',
              options: ['Office', 'Remote', 'Hybrid', 'Co-working Space'],
            ),
            Question(
              id: 'q2',
              text: 'What time of day are you most productive?',
              options: ['Early Morning', 'Morning', 'Afternoon', 'Evening'],
            ),
            Question(
              id: 'q3',
              text: 'How do you prefer to communicate with your team?',
              options: ['Email', 'Slack/Teams', 'Video Calls', 'In-person'],
            ),
            Question(
              id: 'q4',
              text: 'What helps you focus better?',
              options: ['Quiet Environment', 'Background Music', 'White Noise', 'Cafe Ambiance'],
            ),
            Question(
              id: 'q5',
              text: 'How often do you prefer to take breaks?',
              options: ['Every 30 minutes', 'Every hour', 'Every 2 hours', 'When needed'],
            ),
          ],
        ),
      ];

      // Add questionnaires to Firestore
      for (final questionnaire in questionnaires) {
        await _firestore.collection(_collection).add({
          'title': questionnaire.title,
          'description': questionnaire.description,
          'questions': _serializeQuestions(questionnaire.questions),
          'createdBy': currentUser.uid,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('Added questionnaire: ${questionnaire.title}');
      }

      print('Successfully initialized 2 questionnaires in Firestore');
    } catch (e) {
      print('Failed to initialize questionnaires: $e');
      rethrow;
    }
  }

  List<Map<String, dynamic>> _serializeQuestions(List<Question> questions) {
    return questions.map((q) {
      return {
        'id': q.id,
        'text': q.text,
        'options': q.options,
      };
    }).toList();
  }
}
