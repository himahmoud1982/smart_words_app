import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';

// ═══════════════════════════════════════════════════════════════
// 🔥 FIREBASE SERVICE - Singleton
// ═══════════════════════════════════════════════════════════════

class FirebaseService {
  // Singleton instance
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firebase instances
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  FirebaseAnalytics? _analytics;

  bool _initialized = false;

  // Getters
  FirebaseAuth get auth {
    if (_auth == null) throw Exception('Firebase not initialized');
    return _auth!;
  }

  FirebaseFirestore get firestore {
    if (_firestore == null) throw Exception('Firebase not initialized');
    return _firestore!;
  }

  FirebaseAnalytics get analytics {
    if (_analytics == null) throw Exception('Firebase not initialized');
    return _analytics!;
  }

  bool get isInitialized => _initialized;

  // ═══════════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> initialize() async {
    if (_initialized) {
      print('✅ Firebase already initialized');
      return;
    }

    try {
      print('🔥 Initializing Firebase...');

      // Initialize Firebase
      await Firebase.initializeApp();

      // Initialize App Check
      await _initializeAppCheck();

      // Initialize services
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _analytics = FirebaseAnalytics.instance;

      // Configure Firestore settings
      _firestore!.settings = const Settings(
        persistenceEnabled: true, // Enable offline persistence
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      _initialized = true;
      print('✅ Firebase initialized successfully');

      // لا تقم بتسجيل الدخول تلقائياً - سيتم من صفحة Login
    } catch (e) {
      print('❌ Firebase initialization error: $e');
      rethrow;
    }
  }

  /// Initialize Firebase App Check
  Future<void> _initializeAppCheck() async {
    try {
      print('🛡️ Initializing Firebase App Check...');
      
      final appCheck = FirebaseAppCheck.instance;
      
      // Android: Use Play Integrity
      if (Platform.isAndroid) {
        await appCheck.activate(
          androidProvider: AndroidProvider.playIntegrity,
        );
        print('✅ App Check activated with Play Integrity (Android)');
      }
      // iOS: Use App Attest
      else if (Platform.isIOS) {
        await appCheck.activate(
          appleProvider: AppleProvider.appAttest,
        );
        print('✅ App Check activated with App Attest (iOS)');
      }
      // Web: Use reCAPTCHA v3
      else {
        await appCheck.activate();
        print('✅ App Check activated (Web)');
      }
      
      // Enable debug token for development
      if (kDebugMode) {
        await appCheck.setTokenAutoRefreshEnabled(true);
        print('🔧 App Check debug mode enabled');
      }
      
      print('✅ Firebase App Check initialized successfully');
    } catch (e) {
      print('❌ App Check initialization error: $e');
      // Don't rethrow - App Check failure shouldn't block app startup
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 👤 AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════

  /// Sign in anonymously
  Future<User?> signInAnonymously() async {
    try {
      print('👤 Signing in anonymously...');
      final userCredential = await _auth!.signInAnonymously();
      print('✅ Signed in: ${userCredential.user?.uid}');

      // Log event
      await _analytics?.logLogin(loginMethod: 'anonymous');

      return userCredential.user;
    } catch (e) {
      print('❌ Anonymous sign in error: $e');
      return null;
    }
  }

  /// Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      print('📧 Signing in with email...');
      final userCredential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Signed in: ${userCredential.user?.email}');

      // Log event
      await _analytics?.logLogin(loginMethod: 'email');

      return userCredential.user;
    } on FirebaseException catch (e) {
      print('❌ Email sign in error: ${e.code} - ${e.message}');
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      print('❌ Email sign in error: $e');
      throw Exception('حدث خطأ: $e');
    }
  }

  /// Sign up with email and password
  Future<User?> signUpWithEmail(String email, String password, String username) async {
    try {
      print('📝 Creating account...');
      final userCredential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(username);

      print('✅ Account created: ${userCredential.user?.email}');

      // Log event
      await _analytics?.logSignUp(signUpMethod: 'email');

      return userCredential.user;
    } on FirebaseException catch (e) {
      print('❌ Sign up error: ${e.code} - ${e.message}');
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      print('❌ Sign up error: $e');
      throw Exception('حدث خطأ: $e');
    }
  }

  /// Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      print('🔵 Signing in with Google...');
      
      // Import google_sign_in dynamically check
      final GoogleSignIn googleSignIn = GoogleSignIn();
      
      // Begin sign in
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        print('❌ Google sign in cancelled');
        return null;
      }

      // Get auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential = await _auth!.signInWithCredential(credential);
      print('✅ Signed in with Google: ${userCredential.user?.email}');

      // Log event
      await _analytics?.logLogin(loginMethod: 'google');

      return userCredential.user;
    } catch (e) {
      print('❌ Google sign in error: $e');
      throw Exception('فشل تسجيل الدخول عبر جوجل');
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      print('🔒 Sending password reset email...');
      await _auth!.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent');
    } on FirebaseAuthException catch (e) {
      print('❌ Password reset error: ${e.code}');
      throw _getAuthErrorMessage(e.code);
    } catch (e) {
      print('❌ Password reset error: $e');
      throw Exception('حدث خطأ أثناء إرسال رابط إعادة التعيين');
    }
  }

  /// Get human-readable auth error message
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم مسبقاً';
      case 'weak-password':
        return 'كلمة المرور ضعيفة';
      case 'invalid-email':
        return 'بريد إلكتروني غير صالح';
      case 'user-disabled':
        return 'الحساب معطل';
      case 'too-many-requests':
        return 'محاولات كثيرة، حاول لاحقاً';
      case 'operation-not-allowed':
        return 'العملية غير مسموحة';
      case 'invalid-credential':
        return 'بيانات الدخول غير صحيحة';
      default:
        return 'حدث خطأ غير متوقع: $code';
    }
  }

  /// Get current user ID
  String? getCurrentUserId() {
    return _auth?.currentUser?.uid;
  }

  /// Get current user
  User? getCurrentUser() {
    return _auth?.currentUser;
  }

  /// Check if user is logged in
  bool isLoggedIn() {
    return _auth?.currentUser != null;
  }

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth!.authStateChanges();

  /// Sign out
  Future<void> signOut() async {
    try {
      // Sign out from Google if signed in
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
      
      await _auth?.signOut();
      print('✅ Signed out successfully');
    } catch (e) {
      print('❌ Sign out error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 FIRESTORE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Get a document
  Future<DocumentSnapshot?> getDocument(String collection, String docId) async {
    try {
      return await _firestore!.collection(collection).doc(docId).get();
    } catch (e) {
      print('❌ Get document error: $e');
      return null;
    }
  }

  /// Set a document
  Future<bool> setDocument(
      String collection,
      String docId,
      Map<String, dynamic> data, {
        bool merge = false,
      }) async {
    try {
      await _firestore!.collection(collection).doc(docId).set(
        data,
        SetOptions(merge: merge),
      );
      return true;
    } catch (e) {
      print('❌ Set document error: $e');
      return false;
    }
  }

  /// Update a document
  Future<bool> updateDocument(
      String collection,
      String docId,
      Map<String, dynamic> data,
      ) async {
    try {
      await _firestore!.collection(collection).doc(docId).update(data);
      return true;
    } catch (e) {
      print('❌ Update document error: $e');
      return false;
    }
  }

  /// Delete a document
  Future<bool> deleteDocument(String collection, String docId) async {
    try {
      await _firestore!.collection(collection).doc(docId).delete();
      return true;
    } catch (e) {
      print('❌ Delete document error: $e');
      return false;
    }
  }

  /// Query collection
  Query getCollection(String collection) {
    return _firestore!.collection(collection);
  }

  // ═══════════════════════════════════════════════════════════════
  // 📈 ANALYTICS
  // ═══════════════════════════════════════════════════════════════

  /// Log custom event
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics?.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      print('❌ Log event error: $e');
    }
  }

  /// Log screen view
  Future<void> logScreenView(String screenName) async {
    try {
      await _analytics?.logScreenView(
        screenName: screenName,
      );
    } catch (e) {
      print('❌ Log screen view error: $e');
    }
  }

  /// Set user property
  Future<void> setUserProperty(String name, String value) async {
    try {
      await _analytics?.setUserProperty(
        name: name,
        value: value,
      );
    } catch (e) {
      print('❌ Set user property error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎮 GAME-SPECIFIC ANALYTICS
  // ═══════════════════════════════════════════════════════════════

  Future<void> logPuzzleSolved({
    required String puzzleId,
    required String puzzleType,
    required String difficulty,
    required int timeSpent,
    required int hintsUsed,
  }) async {
    await logEvent('puzzle_solved', parameters: {
      'puzzle_id': puzzleId,
      'puzzle_type': puzzleType,
      'difficulty': difficulty,
      'time_spent': timeSpent,
      'hints_used': hintsUsed,
    });
  }

  Future<void> logPuzzleFailed({
    required String puzzleId,
    required String puzzleType,
    required String difficulty,
  }) async {
    await logEvent('puzzle_failed', parameters: {
      'puzzle_id': puzzleId,
      'puzzle_type': puzzleType,
      'difficulty': difficulty,
    });
  }

  Future<void> logAdWatched({
    required String adType, // 'rewarded' or 'interstitial'
    required String placement, // 'hint', 'skip', 'energy', etc.
  }) async {
    await logEvent('ad_watched', parameters: {
      'ad_type': adType,
      'placement': placement,
    });
  }

  Future<void> logPurchase({
    required String productId,
    required double value,
    required String currency,
  }) async {
    await _analytics?.logPurchase(
      value: value,
      currency: currency,
      parameters: {
        'product_id': productId,
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 🧹 CLEANUP
  // ═══════════════════════════════════════════════════════════════

  Future<void> dispose() async {
    _initialized = false;
    _auth = null;
    _firestore = null;
    _analytics = null;
  }
}