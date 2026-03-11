import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/user_model.dart';
import '../data/local/hive_service.dart';
import '../core/utils/validators.dart';
import '../core/services/firebase_service.dart';

class AuthController extends GetxController {
  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;
  final FirebaseService _firebaseService = FirebaseService();

  // Getters
  UserModel? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  bool get isLoggedIn {
    final hiveUser = _currentUser.value;
    final firebaseUser = _firebaseService.currentUser;
    
    print('🔍 Login state check:');
    print('   Hive user: ${hiveUser?.email ?? 'null'}');
    print('   Firebase user: ${firebaseUser?.email ?? 'null'}');
    
    // Only consider logged in if we have both Firebase user AND Hive user
    // This ensures data consistency between Firebase and local storage
    if (hiveUser != null && firebaseUser != null) {
      print('   ✅ User is logged in (both Firebase and Hive)');
      return true;
    } else if (firebaseUser != null && hiveUser == null) {
      print('   ⚠️ Firebase user exists but no Hive user - syncing...');
      _syncUserWithHive(firebaseUser);
      return false; // Return false for now, will be updated after sync
    } else {
      print('   ❌ User not logged in');
      return false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _checkLoggedInUser();
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _firebaseService.authStateChanges.listen((user) {
      if (user != null) {
        _syncUserWithHive(user);
      } else {
        _currentUser.value = null;
      }
    });
  }

  void _syncUserWithHive(User firebaseUser) async {
    try {
      print('🔄 Syncing Firebase user with Hive: ${firebaseUser.email}');
      
      // Check if user exists in Firestore
      final userDoc = await _firebaseService.usersCollection.doc(firebaseUser.uid).get();
      
      if (userDoc.exists) {
        print('📄 User document found in Firestore');
        final userData = userDoc.data() as Map<String, dynamic>;
        final userModel = UserModel.fromFirebase(userData, firebaseUser.uid);
        await HiveService.saveUser(userModel);
        _currentUser.value = userModel;
        print('✅ User synced successfully');
      } else {
        print('❌ User document not found in Firestore');
        // User exists in Firebase Auth but not in Firestore
        // This might happen if the user was deleted from Firestore but not from Auth
        // Sign them out to maintain consistency
        await _firebaseService.signOut();
        print('🚪 Signed out user due to missing Firestore data');
      }
    } catch (e) {
      print('❌ Error syncing user data: $e');
      _errorMessage.value = 'Error syncing user data';
    }
  }

  void _checkLoggedInUser() {
    try {
      final user = HiveService.getCurrentUser();
      if (user != null) {
        _currentUser.value = user;
        print('User restored from Hive: ${user.email}');
      } else {
        print('No user found in Hive');
      }
    } catch (e) {
      print('Error checking user session: $e');
      _errorMessage.value = 'Error checking user session';
    }
  }

  Future<bool> register({
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      // Validate inputs
      final emailError = Validators.validateEmail(email);
      if (emailError != null) {
        _errorMessage.value = emailError;
        return false;
      }

      final phoneError = Validators.validatePhone(phone);
      if (phoneError != null) {
        _errorMessage.value = phoneError;
        return false;
      }

      final passwordError = Validators.validatePassword(password);
      if (passwordError != null) {
        _errorMessage.value = passwordError;
        return false;
      }

      final confirmError = Validators.validateConfirmPassword(confirmPassword, password);
      if (confirmError != null) {
        _errorMessage.value = confirmError;
        return false;
      }

      // Create user with Firebase Auth
      final userCredential = await _firebaseService.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        _errorMessage.value = 'Registration failed';
        return false;
      }

      // Create user model
      final userModel = UserModel.create(
        email: email,
        phone: phone,
        password: password,
        firebaseUid: firebaseUser.uid,
      );

      // Save to Firestore
      await _firebaseService.usersCollection.doc(firebaseUser.uid).set(userModel.toFirebaseMap());
      
      // Save to local storage
      await HiveService.saveUser(userModel);
      _currentUser.value = userModel;

      Get.snackbar(
        'Success',
        'Registration successful!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage.value = _getFirebaseErrorMessage(e);
      return false;
    } catch (e) {
      _errorMessage.value = 'Registration failed. Please try again.';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading.value = true;
    _errorMessage.value = '';

    try {
      print('🔐 Starting login process for email: $email');
      
      // Validate inputs
      final emailError = Validators.validateEmail(email);
      if (emailError != null) {
        _errorMessage.value = emailError;
        print('❌ Email validation failed: $emailError');
        return false;
      }

      final passwordError = Validators.validatePassword(password);
      if (passwordError != null) {
        _errorMessage.value = passwordError;
        print('❌ Password validation failed: $passwordError');
        return false;
      }

      print('✅ Input validation passed');

      // Sign in with Firebase Auth
      print('🔑 Attempting Firebase Auth sign in...');
      final userCredential = await _firebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        _errorMessage.value = 'Login failed';
        print('❌ Firebase user is null after sign in');
        return false;
      }

      print('✅ Firebase Auth successful. User UID: ${firebaseUser.uid}');

      // Get user data from Firestore
      print('📄 Fetching user data from Firestore...');
      final userDoc = await _firebaseService.usersCollection.doc(firebaseUser.uid).get();
      
      if (userDoc.exists) {
        print('✅ User document found in Firestore');
        final userData = userDoc.data() as Map<String, dynamic>;
        print('📊 User data: $userData');
        
        final userModel = UserModel.fromFirebase(userData, firebaseUser.uid);
        await HiveService.saveUser(userModel);
        _currentUser.value = userModel;
        print('✅ User data saved to Hive and current user set');
      } else {
        _errorMessage.value = 'User data not found in database';
        print('❌ User document not found in Firestore for UID: ${firebaseUser.uid}');
        return false;
      }

      Get.snackbar(
        'Welcome!',
        'Login successful',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );

      print('🎉 Login completed successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      final errorMsg = _getFirebaseErrorMessage(e);
      _errorMessage.value = errorMsg;
      print('❌ Firebase Auth Exception: $errorMsg');
      return false;
    } catch (e) {
      _errorMessage.value = 'Login failed. Please try again.';
      print('❌ Unexpected error during login: $e');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseService.signOut();
      await HiveService.clearCurrentUser();
      _currentUser.value = null;

      Get.snackbar(
        'Logged Out',
        'You have been logged out successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );

      // Navigate to login screen
      Get.offAllNamed('/login');
    } catch (e) {
      _errorMessage.value = 'Logout failed. Please try again.';
    }
  }

  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }

  void clearError() {
    _errorMessage.value = '';
  }
}
