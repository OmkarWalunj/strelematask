import '../models/questionnaire_model.dart';

class MockQuestionnaireService {
  static List<QuestionnaireModel> getQuestionnaires() {
    return [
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
  }

  static QuestionnaireModel? getQuestionnaireById(String id) {
    try {
      return getQuestionnaires().firstWhere((q) => q.id == id);
    } catch (e) {
      return null;
    }
  }
}
