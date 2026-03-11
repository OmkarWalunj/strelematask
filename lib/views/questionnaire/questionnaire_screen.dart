import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/questionnaire_controller.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/question_card.dart';
import '../../core/constants/app_constants.dart';

class QuestionnaireScreen extends StatelessWidget {
  final QuestionnaireController _questionnaireController = Get.find<QuestionnaireController>();

  QuestionnaireScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_questionnaireController.currentQuestionnaire?.title ?? 'Questionnaire'),
      ),
      body: Obx(() {
        final questionnaire = _questionnaireController.currentQuestionnaire;
        
        if (questionnaire == null) {
          return const Center(
            child: Text('No questionnaire selected'),
          );
        }

        return Column(
          children: [
            // Progress Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    questionnaire.title,
                    style: Get.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    questionnaire.description,
                    style: Get.textTheme.bodyMedium?.copyWith(
                      color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Progress Indicator
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: _questionnaireController.selectedAnswers.length / questionnaire.questions.length,
                          backgroundColor: Get.theme.colorScheme.surfaceVariant,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Get.theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${_questionnaireController.selectedAnswers.length}/${questionnaire.questions.length}',
                        style: Get.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            
            // Error Message
            if (_questionnaireController.errorMessage.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(AppConstants.defaultPadding),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Get.theme.colorScheme.error.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Get.theme.colorScheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _questionnaireController.errorMessage,
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.error,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _questionnaireController.clearError,
                      icon: const Icon(Icons.close, size: 16),
                      color: Get.theme.colorScheme.error,
                    ),
                  ],
                ),
              ),
            
            // Questions List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                itemCount: questionnaire.questions.length,
                itemBuilder: (context, index) {
                  final question = questionnaire.questions[index];
                  final selectedAnswer = _questionnaireController.getSelectedAnswer(question.id);
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Number and Text
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: selectedAnswer != null
                                    ? Get.theme.colorScheme.primary
                                    : Get.theme.colorScheme.surfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: Get.textTheme.bodySmall?.copyWith(
                                    color: selectedAnswer != null
                                        ? Colors.white
                                        : Get.theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.text,
                                style: Get.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Options
                      ...question.options.map((option) {
                        final isSelected = selectedAnswer == option;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: QuestionOptionCard(
                            option: option,
                            isSelected: isSelected,
                            onTap: () => _questionnaireController.selectAnswer(question.id, option),
                          ),
                        );
                      }),
                      
                      // Spacing between questions
                      if (index < questionnaire.questions.length - 1)
                        const SizedBox(height: 32),
                    ],
                  );
                },
              ),
            ),
            
            // Submit Button
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: Get.theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: PrimaryButton(
                text: 'Submit Questionnaire',
                onPressed: _questionnaireController.areAllQuestionsAnswered()
                    ? () => _handleSubmit()
                    : null,
                isLoading: _questionnaireController.isLoading,
              ),
            ),
          ],
        );
      }),
    );
  }

  void _handleSubmit() async {
    final success = await _questionnaireController.submitQuestionnaire();
    if (success) {
      Get.offAllNamed('/home');
    }
  }
}
