import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'cloud_sync_service.dart';
import 'storage_service.dart';

class AuthService {
  static bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  static FirebaseAuth? get _auth =>
      isFirebaseReady ? FirebaseAuth.instance : null;

  static User? get currentUser => _auth?.currentUser;

  static Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? const Stream<User?>.empty();

  static Future<void> tryInitFirebase() async {
    if (isFirebaseReady) return;
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Runs in offline-only mode until google-services.json is configured.
    }
  }

  static Future<UserCredential> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            'Firebase is not configured yet. Add google-services.json to android/app/.',
      );
    }
    final cred = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name.trim());
    StorageService.userName = name.trim();
    StorageService.userEmail = email.trim();

    final uid = cred.user?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'currency': StorageService.currency,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await CloudSyncService.syncUpAll(uid);
    }
    return cred;
  }

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            'Firebase is not configured yet. Add google-services.json to android/app/.',
      );
    }
    final cred = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user != null) {
      if ((user.displayName ?? '').isNotEmpty) {
        StorageService.userName = user.displayName!;
      }
      if ((user.email ?? '').isNotEmpty) {
        StorageService.userEmail = user.email!;
      }
      await CloudSyncService.syncDownAll(user.uid);
    }
    return cred;
  }

  static Future<void> sendPasswordReset(String email) async {
    final auth = _auth;
    if (auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            'Firebase is not configured yet. Add google-services.json to android/app/.',
      );
    }
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> signOut() async {
    await _auth?.signOut();
  }
}
