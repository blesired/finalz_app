import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'sql_helper/database_helper.dart';
import 'signup_screen.dart';
import 'homepage_wrapper.dart';

const Color kPrimaryBlue = Color(0xFF3A86FF);
const Color kPastelBlueBg = Color(0xFFF0F4F8);
const Color kCardPastelBlue = Color(0xFFE8F1FC);
const Color kDarkText = Color(0xFF121212);
const Color kLightText = Color(0xFF6C757D);
const double kLargeBorderRadius = 30.0;

const List<BoxShadow> kSoftShadow = [
  BoxShadow(
    color: Color(0xFFD6E3F0),
    offset: Offset(5, 5),
    blurRadius: 10,
    spreadRadius: 1,
  ),
  BoxShadow(
    color: Color(0xFFFFFFFF),
    offset: Offset(-5, -5),
    blurRadius: 10,
    spreadRadius: 1,
  ),
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _hidePassword = true;

  // Configure Google Sign-In with email scope
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Handles Google Sign-In flow with comprehensive error handling
  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return; // Prevent multiple simultaneous logins

    setState(() => _isGoogleLoading = true);

    try {
      // Sign out first to allow account selection (switch accounts)
      await _googleSignIn.signOut();

      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in - this is not an error
        if (mounted) {
          setState(() => _isGoogleLoading = false);
        }
        return;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Validate that we have the necessary tokens
      if (googleAuth.accessToken == null && googleAuth.idToken == null) {
        throw Exception('Failed to obtain authentication tokens from Google');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      if (userCredential.user == null) {
        throw Exception('Firebase authentication returned null user');
      }

      print('Google Sign-In successful! User ID: ${userCredential.user?.uid}');
      print('User Email: ${userCredential.user?.email}');
      print('User Display Name: ${userCredential.user?.displayName}');

      // Link Firebase user to local SQLite session for app features
      try {
        final email = userCredential.user?.email;
        if (email == null || email.isEmpty) {
          throw Exception('User email is missing');
        }

        final matches = await DatabaseHelper.getUserByUsername(email);
        int userId;

        if (matches.isNotEmpty) {
          // User exists in local database, use existing ID
          userId = matches.first['id'] as int;
          print('Found existing user in database with ID: $userId');
        } else {
          // Create a new local user record with Google account info
          final displayName = userCredential.user?.displayName ?? '';
          userId = await DatabaseHelper.addUser(
            '', // idNumber unknown here - can be updated later in profile
            displayName.isEmpty
                ? 'Google User'
                : displayName, // fullName from Google
            email, // use email as username key
            '', // no local password when using Google Sign-In
          );
          print('Created new user in database with ID: $userId');
        }

        await DatabaseHelper.setCurrentUser(userId);
      } catch (dbError) {
        // Log database errors but don't block login if Firebase auth succeeded
        print('Database error during Google Sign-In: $dbError');
        // Still allow navigation since Firebase auth succeeded
      }

      if (!mounted) return;
      setState(() => _isGoogleLoading = false);

      // Small delay to ensure state is updated
      await Future.delayed(const Duration(milliseconds: 100));

      // Navigate to HomepageWrapper
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomepageWrapper()),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isGoogleLoading = false);
      String message = 'An error occurred during Google Sign-In.';

      print('Firebase Auth Error Code: ${e.code}');
      print('Firebase Auth Error Message: ${e.message}');

      // Handle specific Firebase Auth error codes
      switch (e.code) {
        case 'account-exists-with-different-credential':
          message =
              'An account already exists with the same email but different sign-in credentials. Please use your original sign-in method.';
          break;
        case 'invalid-credential':
          message = 'Invalid credential. Please try again.';
          break;
        case 'operation-not-allowed':
          message = 'Google Sign-In is not enabled. Please contact support.';
          break;
        case 'network-request-failed':
          message =
              'Network error. Please check your internet connection and try again.';
          break;
        case 'too-many-requests':
          message = 'Too many requests. Please try again later.';
          break;
        default:
          message = 'Google Sign-In failed: ${e.message ?? e.code}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } on PlatformException catch (e) {
      setState(() => _isGoogleLoading = false);
      print('Platform error during Google Sign-In: ${e.code} - ${e.message}');

      String errorMessage = 'An error occurred during Google Sign-In.';

      // Handle specific Google Sign-In platform errors
      if (e.code == 'sign_in_failed') {
        if (e.message != null && e.message!.contains('10')) {
          // Error code 10 = DEVELOPER_ERROR (usually SHA-1 fingerprint issue)
          errorMessage =
              'Google Sign-In configuration error. Please ensure SHA-1 fingerprint is added to Firebase Console.\n'
              'Get SHA-1: keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android';
        } else {
          errorMessage = 'Google Sign-In failed. Please try again.';
        }
      } else if (e.code == 'network_error') {
        errorMessage = 'Network error. Please check your internet connection.';
      } else {
        errorMessage = 'Google Sign-In error: ${e.message ?? e.code}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(() => _isGoogleLoading = false);
      print('Unexpected error during Google Sign-In: $e');

      String errorMessage = 'An unexpected error occurred. Please try again.';
      if (e.toString().contains('network') ||
          e.toString().contains('Network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Request timed out. Please try again.';
      } else if (e.toString().contains('10') ||
          e.toString().contains('DEVELOPER_ERROR')) {
        errorMessage =
            'Google Sign-In configuration error. SHA-1 fingerprint may be missing in Firebase Console.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final email = _identifierController.text.trim();
      final password = _passwordController.text.trim();

      // Debug logging
      print('Attempting login with email: $email');

      // Sign in with Firebase
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Login successful! User ID: ${credential.user?.uid}');

      // Link Firebase user to local SQLite session for app features
      try {
        final matches = await DatabaseHelper.getUserByUsername(email);
        int userId;
        if (matches.isNotEmpty) {
          userId = matches.first['id'] as int;
        } else {
          // Create a lightweight local user record if none exists
          userId = await DatabaseHelper.addUser(
            '', // idNumber unknown here
            '', // fullName unknown here
            email, // use email as username key
            '', // no local password when using Firebase
          );
        }
        await DatabaseHelper.setCurrentUser(userId);
      } catch (_) {}

      if (credential.user != null) {
        if (!mounted) return;
        setState(() => _isLoading = false);

        // Small delay to ensure state is updated
        await Future.delayed(const Duration(milliseconds: 100));

        // Navigate to DashboardScreen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomepageWrapper()),
          );
        }
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login failed: No user returned'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      String message = 'An error occurred during login.';

      // Debug: print the error code
      print('Firebase Auth Error Code: ${e.code}');
      print('Firebase Auth Error Message: ${e.message}');

      if (e.code == 'user-not-found') {
        message =
            'No user found with this email. Please check your email or sign up first.';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password provided. Please try again.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'user-disabled') {
        message = 'This account has been disabled.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many failed attempts. Please try again later.';
      } else {
        message = 'Login failed: ${e.message ?? e.code}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && _hidePassword,
      validator: validator,
      style: const TextStyle(color: kDarkText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: kLightText, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: kPrimaryBlue.withOpacity(0.7)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: kPastelBlueBg.withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: const BorderSide(color: kPrimaryBlue, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPastelBlueBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      kCardPastelBlue.withOpacity(0.95),
                      Colors.white.withOpacity(0.95),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(kLargeBorderRadius),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A1E4BA9),
                      offset: Offset(0, 12),
                      blurRadius: 28,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "BorrowHub",
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: kPrimaryBlue,
                                letterSpacing: 1.0,
                                shadows: [
                                  Shadow(
                                    color: kPrimaryBlue.withOpacity(0.25),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Welcome Back",
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w400,
                                color: kPrimaryBlue,
                                letterSpacing: -0.5,
                                shadows: [
                                  Shadow(
                                    color: kPrimaryBlue.withOpacity(0.15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Sign in to your account to continue.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: kLightText,
                            fontSize: 16,
                            fontWeight: FontWeight.w400),
                      ),
                      const SizedBox(height: 40),
                      _buildTextField(
                        controller: _identifierController,
                        label: "Email",
                        icon: Icons.email_outlined,
                        validator: (v) {
                          if (v!.isEmpty) return "Email is required";
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(v)) {
                            return "Please enter a valid email";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _passwordController,
                        label: "Password",
                        icon: Icons.lock_outline_rounded,
                        isPassword: true,
                        validator: (v) =>
                            v!.isEmpty ? "Password is required" : null,
                        suffixIcon: IconButton(
                          icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: kPrimaryBlue.withOpacity(0.7)),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: _isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: kPrimaryBlue),
                              )
                            : ElevatedButton(
                                onPressed: (_isLoading || _isGoogleLoading)
                                    ? null
                                    : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryBlue,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      kPrimaryBlue.withOpacity(0.5),
                                  disabledForegroundColor: Colors.white70,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        kLargeBorderRadius / 1.6),
                                    side: BorderSide(
                                      color: kPrimaryBlue.withOpacity(0.25),
                                      width: 1.2,
                                    ),
                                  ),
                                  elevation: 10,
                                  shadowColor: kPrimaryBlue.withOpacity(0.35),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 18),
                                  textStyle: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                child: const Text("Login"),
                              ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: kLightText.withOpacity(0.3),
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "OR",
                              style: TextStyle(
                                color: kLightText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: kLightText.withOpacity(0.3),
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: _isGoogleLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: kPrimaryBlue),
                              )
                            : OutlinedButton.icon(
                                onPressed: (_isLoading || _isGoogleLoading)
                                    ? null
                                    : _handleGoogleSignIn,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: kDarkText,
                                  disabledBackgroundColor:
                                      Colors.grey.withOpacity(0.1),
                                  disabledForegroundColor: kLightText,
                                  side: BorderSide(
                                    color: (_isLoading || _isGoogleLoading)
                                        ? kLightText.withOpacity(0.3)
                                        : kPrimaryBlue.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        kLargeBorderRadius / 1.6),
                                  ),
                                  elevation: 2,
                                  shadowColor: Colors.black.withOpacity(0.1),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 18),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                icon: Image.asset(
                                  'assets/images/google_logo.png',
                                  height: 24,
                                  width: 24,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.g_mobiledata,
                                      size: 28,
                                      color: Color(0xFF4285F4),
                                    );
                                  },
                                ),
                                label: const Text("Continue with Google"),
                              ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account?",
                            style: TextStyle(color: kLightText, fontSize: 15),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                PageRouteBuilder(
                                  transitionDuration:
                                      const Duration(milliseconds: 300),
                                  pageBuilder: (context, animation,
                                          secondaryAnimation) =>
                                      const SignupScreen(),
                                  transitionsBuilder: (context, animation,
                                      secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(1.0, 0.0),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kPrimaryBlue.withOpacity(0.9),
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
