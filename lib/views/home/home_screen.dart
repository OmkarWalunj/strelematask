import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/questionnaire_controller.dart';
import '../../widgets/question_card.dart';
import '../../core/constants/app_constants.dart';

class HomeScreen extends StatelessWidget {
  final AuthController _authController = Get.find<AuthController>();
  final QuestionnaireController _questionnaireController = Get.put(QuestionnaireController());

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Questionnaires'),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Obx(() => _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_questionnaireController.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_questionnaireController.errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Get.theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading questionnaires',
              style: Get.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _questionnaireController.errorMessage,
              style: Get.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _questionnaireController.loadQuestionnaires(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_questionnaireController.questionnaires.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 64,
              color: Get.theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Questionnaires Available',
              style: Get.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for new questionnaires',
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _questionnaireController.loadQuestionnaires(),
      child: Column(
        children: [
          // Welcome Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${_authController.currentUser?.phone ?? 'User'}!',
                  style: Get.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose a questionnaire to get started',
                  style: Get.textTheme.bodyMedium?.copyWith(
                    color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Questionnaires List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _questionnaireController.questionnaires.length,
              itemBuilder: (context, index) {
                final questionnaire = _questionnaireController.questionnaires[index];
                return QuestionCard(
                  questionnaire: questionnaire,
                  onTap: () => _navigateToQuestionnaire(questionnaire),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToQuestionnaire(questionnaire) {
    _questionnaireController.setCurrentQuestionnaire(questionnaire);
    Get.toNamed('/questionnaire');
  }
}
