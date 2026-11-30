import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../google_sign_in_config.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  /// google_sign_in 7.x requires an explicit one-time initialize() before any
  /// authenticate() call, and on Android it will not fall back to
  /// R.string.default_web_client_id — the server client id must be passed in.
  Future<void> _ensureInitialized() {
    return _initialization ??=
        _googleSignIn.initialize(serverClientId: googleServerClientId);
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithGoogle() async {
    if (googleServerClientId.isEmpty) {
      throw AuthException(
        'Google sign-in is not configured yet. Enable the Google provider in '
        'the Firebase console, then rerun flutterfire configure and '
        'tool/gen_google_client_id.py.',
      );
    }
    await _ensureInitialized();

    final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw AuthException('Sign-in cancelled.');
      }
      throw AuthException(e.description ?? 'Google sign-in failed.');
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw AuthException('Google did not return an ID token.');
    }

    try {
      return await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Firebase rejected the credential.');
    }
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
