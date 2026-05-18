import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firestore_service.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) {
      return;
    }
    await _googleSignIn.initialize(
      serverClientId:
          '390496421439-3tlt4rh027ite0rkbn1hliug11q13i1m.apps.googleusercontent.com',
    );
    _googleInitialized = true;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);
    await FirestoreService.instance.upsertUserProfile(
      uid: credential.user!.uid,
      email: email,
      name: name,
      avatarUrl: '',
    );
    await FirestoreService.instance.queueWelcomeEmail(email: email, name: name);
    try {
      await credential.user?.sendEmailVerification();
    } catch (_) {
      // Account creation succeeds even if the verification email request fails.
    }
    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final account = await _googleSignIn.authenticate();
    final googleAuth = account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;
    await FirestoreService.instance.upsertUserProfile(
      uid: user.uid,
      email: user.email ?? account.email,
      name: user.displayName ?? account.displayName ?? 'Taraz Explorer',
      avatarUrl: user.photoURL ?? account.photoUrl ?? '',
    );
    return userCredential;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _ensureGoogleInitialized();
    await _googleSignIn.signOut();
  }
}
