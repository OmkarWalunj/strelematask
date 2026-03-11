import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../widgets/primary_button.dart';
import '../../core/constants/app_constants.dart';

class ProfileScreen extends StatelessWidget {
  final ProfileController _profileController = Get.put(ProfileController());

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Obx(() => _profileController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody()),
    );
  }

  Widget _buildBody() {
    final currentUser = _profileController.currentUser;
    final submissions = _profileController.submissions;
    final errorMessage = _profileController.errorMessage;

    return RefreshIndicator(
      onRefresh: () async => _profileController.refreshData(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error Message
            if (errorMessage.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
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
                        errorMessage,
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: Get.theme.colorScheme.error,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _profileController.clearError,
                      icon: const Icon(Icons.close, size: 16),
                      color: Get.theme.colorScheme.error,
                    ),
                  ],
                ),
              ),
            // User Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Get.theme.colorScheme.primary,
                          child: const Icon(
                            Icons.person,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'User Profile',
                                style: Get.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              if (currentUser != null) ...[
                                Text(
                                  currentUser.email ?? 'No email',
                                  style: Get.textTheme.bodyMedium?.copyWith(
                                    color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentUser.phone ?? 'No phone',
                                  style: Get.textTheme.bodySmall?.copyWith(
                                    color: Get.theme.colorScheme.onSurface.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: 'Total Submissions',
                            value: _profileController.totalSubmissions.toString(),
                            icon: Icons.quiz_outlined,
                            color: Get.theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            title: 'Completed',
                            value: submissions.length.toString(),
                            icon: Icons.check_circle_outline,
                            color: Get.theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Sync Status
            Obx(() {
              if (_profileController.unsyncedCount > 0) {
                return Card(
                  color: Colors.orange.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.sync_problem,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${_profileController.unsyncedCount} submission(s) pending sync',
                                style: Get.textTheme.titleMedium?.copyWith(
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _profileController.isSyncing 
                                ? null 
                                : _profileController.syncNow,
                            icon: _profileController.isSyncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.sync),
                            label: Text(_profileController.isSyncing 
                                ? 'Syncing...' 
                                : 'Sync Now'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return const SizedBox.shrink();
              }
            }),
            
           
           
            const SizedBox(height: 24),
            
            // Submissions History
            Text(
              'Submission History',
              style: Get.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            
            if (submissions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    children: [
                      Icon(
                        Icons.history_outlined,
                        size: 48,
                        color: Get.theme.colorScheme.onSurface.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No submissions yet',
                        style: Get.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Complete questionnaires to see your submission history here',
                        style: Get.textTheme.bodyMedium?.copyWith(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: submissions.length,
                itemBuilder: (context, index) {
                  final submission = submissions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(AppConstants.defaultPadding),
                      leading: CircleAvatar(
                        backgroundColor: Get.theme.colorScheme.primary.withOpacity(0.1),
                        child: Icon(
                          Icons.quiz_outlined,
                          color: Get.theme.colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        submission.questionnaireTitle,
                        style: Get.textTheme.titleMedium,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            _profileController.formatDate(submission.submittedAt),
                            style: Get.textTheme.bodySmall?.copyWith(
                              color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: Get.theme.colorScheme.onSurface.withOpacity(0.5),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Lat: ${submission.latitude.toStringAsFixed(4)}, Lng: ${submission.longitude.toStringAsFixed(4)}',
                                style: Get.textTheme.bodySmall?.copyWith(
                                  color: Get.theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.check_circle,
                        color: Get.theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            
            const SizedBox(height: 32),
            
            // Logout Button
            PrimaryButton(
              text: 'Logout',
              onPressed: _profileController.logout,
              backgroundColor: Get.theme.colorScheme.error,
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Get.textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Get.textTheme.bodySmall?.copyWith(
              color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
