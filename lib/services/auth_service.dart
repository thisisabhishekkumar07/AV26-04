import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google sign-in cancelled');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      throw Exception('Google sign-in failed: $e');
    }
  }

  // Send OTP to phone number
  Future<void> sendOtp(String phoneNumber) async {
    // For development/testing, you can add test phone numbers in Firebase Console
    // Test numbers don't require actual SMS and use fixed OTP codes

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-verification (for Android)
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        throw Exception('Phone verification failed: ${e.message}');
      },
      codeSent: (String verificationId, int? resendToken) {
        // Store verificationId for later use
        _verificationId = verificationId;
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
      // For web, this will show reCAPTCHA
    );
  }

  String? _verificationId;

  // Verify OTP
  Future<UserCredential> verifyOtp(String smsCode) async {
    if (_verificationId == null) {
      throw Exception('No verification ID available');
    }

    final PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );

    return await _auth.signInWithCredential(credential);
  }

  // Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Legacy methods for compatibility (return null since we're using Firebase)
  static Future<String?> getSavedRole() async => null;
  static Future<String?> getSavedPhone() async => null;
  static Future<String> getSavedName() async => 'User';
  static Future<void> saveSession({
    required String role,
    required String phone,
    required String name,
  }) async {}
  static Future<void> clearSession() async {}
  static String dashboardRoute(String role) {
    switch (role) {
      case 'farmer':
        return '/farmer-dashboard';
      case 'logistics':
        return '/logistics-dashboard';
      case 'vendor':
      default:
        return '/vendor-dashboard';
    }
  }
}
