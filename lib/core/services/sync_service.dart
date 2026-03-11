import 'firebase_service.dart';
import '../../data/local/hive_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final FirebaseService _firebaseService = FirebaseService();

  /// Sync all local submissions that haven't been uploaded to Firebase
  Future<void> syncOfflineSubmissions() async {
    try {
      print('Starting sync of offline submissions...');
      
      // Get all local submissions
      final localSubmissions = HiveService.getAllSubmissions();
      if (localSubmissions.isEmpty) {
        print('No local submissions to sync');
        return;
      }

      // Get all Firebase submissions to check which ones are already synced
      final firebaseSnapshot = await _firebaseService.submissionsCollection.get();
      final firebaseSubmissionIds = firebaseSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['id']?.toString(); // Convert to string to handle type issues
      }).where((id) => id != null).toSet();

      int syncedCount = 0;
      int failedCount = 0;

      // Sync submissions that aren't in Firebase yet
      for (final submission in localSubmissions) {
        if (!firebaseSubmissionIds.contains(submission.id)) {
          try {
            await _firebaseService.submissionsCollection.add(submission.toFirebaseMap());
            print('Synced submission: ${submission.id}');
            syncedCount++;
          } catch (e) {
            print('Failed to sync submission ${submission.id}: $e');
            failedCount++;
          }
        }
      }

      print('Sync completed: $syncedCount synced, $failedCount failed');
    } catch (e) {
      print('Sync service error: $e');
    }
  }

  /// Check if there are any unsynced submissions
  Future<bool> hasUnsyncedSubmissions() async {
    try {
      final localSubmissions = HiveService.getAllSubmissions();
      if (localSubmissions.isEmpty) return false;

      final firebaseSnapshot = await _firebaseService.submissionsCollection.get();
      final firebaseSubmissionIds = firebaseSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['id']?.toString(); // Convert to string to handle type issues
      }).where((id) => id != null).toSet();

      return localSubmissions.any((submission) => !firebaseSubmissionIds.contains(submission.id));
    } catch (e) {
      print('Error checking unsynced submissions: $e');
      return false;
    }
  }

  /// Get count of unsynced submissions
  Future<int> getUnsyncedCount() async {
    try {
      final localSubmissions = HiveService.getAllSubmissions();
      if (localSubmissions.isEmpty) return 0;

      final firebaseSnapshot = await _firebaseService.submissionsCollection.get();
      final firebaseSubmissionIds = firebaseSnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['id']?.toString(); // Convert to string to handle type issues
      }).where((id) => id != null).toSet();

      return localSubmissions.where((submission) => !firebaseSubmissionIds.contains(submission.id)).length;
    } catch (e) {
      print('Error getting unsynced count: $e');
      return 0;
    }
  }
}
