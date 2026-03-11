import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/questionnaire_model.dart';

class FirebaseQuestionnaireService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'questionnaires';

  // Get all questionnaires from Firestore
  Future<List<QuestionnaireModel>> getQuestionnaires() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return QuestionnaireModel(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          questions: _parseQuestions(data['questions'] ?? []),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch questionnaires: $e');
    }
  }

  // Get a specific questionnaire by ID
  Future<QuestionnaireModel?> getQuestionnaireById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      
      if (!doc.exists) return null;
      
      final data = doc.data()!;
      return QuestionnaireModel(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        questions: _parseQuestions(data['questions'] ?? []),
      );
    } catch (e) {
      throw Exception('Failed to fetch questionnaire: $e');
    }
  }

  // Create a new questionnaire
  Future<String> createQuestionnaire(QuestionnaireModel questionnaire) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final docRef = await _firestore.collection(_collection).add({
        'title': questionnaire.title,
        'description': questionnaire.description,
        'questions': _serializeQuestions(questionnaire.questions),
        'createdBy': currentUser.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create questionnaire: $e');
    }
  }

  // Update an existing questionnaire
  Future<void> updateQuestionnaire(QuestionnaireModel questionnaire) async {
    try {
      await _firestore.collection(_collection).doc(questionnaire.id).update({
        'title': questionnaire.title,
        'description': questionnaire.description,
        'questions': _serializeQuestions(questionnaire.questions),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update questionnaire: $e');
    }
  }

  // Delete a questionnaire
  Future<void> deleteQuestionnaire(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete questionnaire: $e');
    }
  }

  // Helper method to parse questions from Firestore
  List<Question> _parseQuestions(List<dynamic> questionsData) {
    return questionsData.map((q) {
      return Question(
        id: q['id'] ?? '',
        text: q['text'] ?? '',
        options: List<String>.from(q['options'] ?? []),
      );
    }).toList();
  }

  // Helper method to serialize questions for Firestore
  List<Map<String, dynamic>> _serializeQuestions(List<Question> questions) {
    return questions.map((q) {
      return {
        'id': q.id,
        'text': q.text,
        'options': q.options,
      };
    }).toList();
  }

  // Stream of questionnaires for real-time updates
  Stream<List<QuestionnaireModel>> streamQuestionnaires() {
    return _firestore
        .collection(_collection)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return QuestionnaireModel(
                id: doc.id,
                title: data['title'] ?? '',
                description: data['description'] ?? '',
                questions: _parseQuestions(data['questions'] ?? []),
              );
            }).toList());
  }

  // Initialize sample questionnaires in Firestore
  Future<void> initializeSampleQuestionnaires() async {
    try {
      final existingDocs = await _firestore.collection(_collection).limit(1).get();
      
      if (existingDocs.docs.isEmpty) {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null) {
          throw Exception('User not authenticated for initialization');
        }
        
        // Add sample questionnaires
        final sampleQuestionnaires = [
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

        for (final questionnaire in sampleQuestionnaires) {
          await _firestore.collection(_collection).add({
            'title': questionnaire.title,
            'description': questionnaire.description,
            'questions': _serializeQuestions(questionnaire.questions),
            'createdBy': currentUser.uid,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      throw Exception('Failed to initialize sample questionnaires: $e');
    }
  }
}
