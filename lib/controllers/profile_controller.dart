import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/models/submission_model.dart';
import '../data/local/hive_service.dart';
import '../controllers/auth_controller.dart';
import '../core/services/firebase_service.dart';
import '../core/services/sync_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileController extends GetxController {
  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  final RxList<SubmissionModel> _submissions = <SubmissionModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxBool _isSyncing = false.obs;
  final RxInt _unsyncedCount = 0.obs;
  final FirebaseService _firebaseService = FirebaseService();
  final AuthController _authController = Get.find<AuthController>();

  // Getters
  UserModel? get currentUser => _currentUser.value;
  List<SubmissionModel> get submissions => _submissions;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  int get totalSubmissions => _submissions.length;
  bool get isSyncing => _isSyncing.value;
  int get unsyncedCount => _unsyncedCount.value;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _updateSyncStatus();
  }

  void _loadUserData() {
    _isLoading.value = true;
    try {
      UserModel? user;
      
      // Try to get from AuthController first
      try {
        user = _authController.currentUser;
        if (user != null) {
          print('Profile: User found in AuthController: ${user.email}');
        }
      } catch (e) {
        print('Profile: AuthController error: $e');
      }
      
      // If not found, check Firebase directly
      if (user == null) {
        final firebaseUser = _firebaseService.currentUser;
        if (firebaseUser != null) {
          user = UserModel(
            email: firebaseUser.email ?? '',
            phone: 'Not set',
            firebaseUid: firebaseUser.uid,
            password: '',
            createdAt: DateTime.now(),
          );
          print('Profile: User found in Firebase: ${user.email}');
        }
      }
      
      // If still not found, check Hive
      if (user == null) {
        user = HiveService.getCurrentUser();
        if (user != null) {
          print('Profile: User found in Hive: ${user.email}');
        }
      }
      
      if (user != null && user.firebaseUid != null) {
        _currentUser.value = user;
        _loadUserSubmissions(user.firebaseUid!);
      } else {
        print('Profile: No user found or user has no firebaseUid');
        _errorMessage.value = 'User data not available';
      }
    } catch (e) {
      print('Profile: Error loading user data: $e');
      _errorMessage.value = 'Failed to load user data';
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _loadUserSubmissions(String firebaseUid) async {
    try {
      // First, load local submissions for immediate offline access
      final localSubmissions = HiveService.getAllSubmissions()
          .where((submission) => submission.firebaseUid == firebaseUid)
          .toList();
      
      // Set local data immediately for offline-first experience
      if (localSubmissions.isNotEmpty) {
        _submissions.value = localSubmissions
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      }
      
      // Sync offline submissions first
      await SyncService().syncOfflineSubmissions();
      
      // Then try to load from Firebase and sync
      try {
        final querySnapshot = await _firebaseService.submissionsCollection
            .where('firebaseUid', isEqualTo: firebaseUid)
            .orderBy('submittedAt', descending: true)
            .get();
        
        final firebaseSubmissions = querySnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return SubmissionModel(
            id: data['id']?.toString() ?? '',
            questionnaireTitle: data['questionnaireTitle']?.toString() ?? '',
            submittedAt: (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
            longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
            userPhone: data['userPhone']?.toString(), // Convert to string to handle int from Firestore
            userEmail: data['userEmail']?.toString(), // Ensure string type
            firebaseUid: data['firebaseUid']?.toString(),
          );
        }).toList();
        
        // Merge Firebase and local submissions, deduplicating by ID
        final allSubmissions = <String, SubmissionModel>{};
        
        // Add Firebase submissions first
        for (final submission in firebaseSubmissions) {
          allSubmissions[submission.id] = submission;
        }
        
        // Add local submissions that might not be in Firebase yet
        for (final submission in localSubmissions) {
          if (!allSubmissions.containsKey(submission.id)) {
            allSubmissions[submission.id] = submission;
          }
        }
        
        // Update with merged data
        _submissions.value = allSubmissions.values.toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
          
        // Save any new submissions from Firebase to local storage
        for (final submission in firebaseSubmissions) {
          await HiveService.saveSubmission(submission);
        }
        
      } catch (firebaseError) {
        print('Firebase sync failed, using local data: $firebaseError');
        // Keep local data if Firebase fails
        if (localSubmissions.isEmpty) {
          _errorMessage.value = 'No submissions available offline';
        }
      }
    } catch (e) {
      _errorMessage.value = 'Failed to load submissions';
      print('Error loading submissions: $e');
    }
  }

  void refreshData() {
    print('Profile: Manual refresh triggered');
    clearError();
    _loadUserData();
    _updateSyncStatus();
  }

  void clearError() {
    _errorMessage.value = '';
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
           '${date.month.toString().padLeft(2, '0')}/'
           '${date.year} '
           '${date.hour.toString().padLeft(2, '0')}:'
           '${date.minute.toString().padLeft(2, '0')}';
  }

  void logout() {
    try {
      final authController = Get.find<AuthController>();
      authController.logout();
    } catch (e) {
      // If AuthController is not found, create it and logout
      Get.put(AuthController()).logout();
    }
  }

  Future<void> _updateSyncStatus() async {
    try {
      _unsyncedCount.value = await SyncService().getUnsyncedCount();
    } catch (e) {
      print('Error updating sync status: $e');
    }
  }

  Future<void> syncNow() async {
    if (_isSyncing.value) return;
    
    _isSyncing.value = true;
    try {
      await SyncService().syncOfflineSubmissions();
      await _updateSyncStatus();
      await _loadUserSubmissions(_currentUser.value?.firebaseUid ?? '');
      
      Get.snackbar(
        'Sync Complete',
        'All submissions have been synced',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Sync Failed',
        'Failed to sync submissions. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    } finally {
      _isSyncing.value = false;
    }
  }
}
