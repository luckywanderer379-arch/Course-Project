import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _isGoogleSignInInitialized = false;

  User? get currentUser => _auth.currentUser;

  Future<void> _initializeGoogleSignIn() async {
    if (_isGoogleSignInInitialized) return;

    await _googleSignIn.initialize();
    _isGoogleSignInInitialized = true;
  }

  Future<UserCredential> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw Exception('Google sign-in is not supported on this platform.');
    }

    final googleUser = await _googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;

    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw Exception('Google did not return an ID token.');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();

    try {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    } catch (_) {
      // Firebase sign out is enough for this app.
    }
  }
}