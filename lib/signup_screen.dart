import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import '../sql_helper/database_helper.dart';
import 'login_screen.dart';
import 'homepage_wrapper.dart';

// --- ENHANCED COLOR PALETTE AND DESIGN CONSTANTS (Identical to LoginScreen) ---

// Primary Blue (Comfy, Professional)
const Color kPrimaryBlue = Color(0xFF3A86FF);
// Pastel Blue (Calm Background)
const Color kPastelBlueBg = Color(0xFFF0F4F8);
// Card Pastel Color (New: Subtle pastel blue to emphasize the card)
const Color kCardPastelBlue = Color(0xFFE8F1FC);
// Primary Text (Darker for contrast)
const Color kDarkText = Color(0xFF121212);
// Accent Text/Subtle Icons
const Color kLightText = Color(0xFF6C757D);
// Large Border Radius for soft look
const double kLargeBorderRadius = 30.0;

// Soft Neumorphic-style Shadow properties
const List<BoxShadow> kSoftShadow = [
  BoxShadow(
    color: Color(0xFFD6E3F0), // Light shadow
    offset: Offset(5, 5),
    blurRadius: 10,
    spreadRadius: 1,
  ),
  BoxShadow(
    color: Color(0xFFFFFFFF), // Dark shadow
    offset: Offset(-5, -5),
    blurRadius: 10,
    spreadRadius: 1,
  ),
];

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;

  // Configure Google Sign-In with email scope
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  void togglePassword() => setState(() => _hidePassword = !_hidePassword);
  void toggleConfirmPassword() =>
      setState(() => _hideConfirmPassword = !_hideConfirmPassword);

  /// Handles Google Sign-Up flow
  Future<void> _handleGoogleSignUp() async {
    if (_isLoading) return; // Prevent multiple simultaneous operations

    setState(() => _isGoogleLoading = true);

    try {
      // Sign out first to allow account selection
      await _googleSignIn.signOut();

      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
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

      print('Google Sign-Up successful! User ID: ${userCredential.user?.uid}');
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
          // User already exists - this is actually a login, not signup
          userId = matches.first['id'] as int;
          print('User already exists in database with ID: $userId');
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Account already exists. Logging you in...'),
                backgroundColor: Colors.blue,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } else {
          // Create a new local user record with Google account info
          final displayName = userCredential.user?.displayName ?? '';
          userId = await DatabaseHelper.addUser(
            '', // idNumber unknown here - can be updated later in profile
            displayName.isEmpty ? 'Google User' : displayName, // fullName from Google
            email, // use email as username key
            '', // no local password when using Google Sign-In
          );
          print('Created new user in database with ID: $userId');
        }

        await DatabaseHelper.setCurrentUser(userId);
      } catch (dbError) {
        // Log database errors but don't block signup if Firebase auth succeeded
        print('Database error during Google Sign-Up: $dbError');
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
      String message = 'An error occurred during Google Sign-Up.';

      print('Firebase Auth Error Code: ${e.code}');
      print('Firebase Auth Error Message: ${e.message}');

      // Handle specific Firebase Auth error codes
      switch (e.code) {
        case 'account-exists-with-different-credential':
          message =
              'An account already exists with the same email but different sign-in credentials. Please use your original sign-in method.';
          break;
        case 'email-already-in-use':
          message =
              'An account already exists with this email. Please try logging in instead.';
          break;
        case 'invalid-credential':
          message = 'Invalid credential. Please try again.';
          break;
        case 'operation-not-allowed':
          message =
              'Google Sign-In is not enabled. Please contact support.';
          break;
        case 'network-request-failed':
          message =
              'Network error. Please check your internet connection and try again.';
          break;
        case 'too-many-requests':
          message =
              'Too many requests. Please try again later.';
          break;
        default:
          message = 'Google Sign-Up failed: ${e.message ?? e.code}';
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
      print('Platform error during Google Sign-Up: ${e.code} - ${e.message}');

      String errorMessage = 'An error occurred during Google Sign-Up.';
      
      // Handle specific Google Sign-In platform errors
      if (e.code == 'sign_in_failed') {
        if (e.message != null && e.message!.contains('10')) {
          // Error code 10 = DEVELOPER_ERROR (usually SHA-1 fingerprint issue)
          errorMessage = 
              'Google Sign-In configuration error. Please ensure SHA-1 fingerprint is added to Firebase Console.';
        } else {
          errorMessage = 'Google Sign-Up failed. Please try again.';
        }
      } else if (e.code == 'network_error') {
        errorMessage = 'Network error. Please check your internet connection.';
      } else {
        errorMessage = 'Google Sign-Up error: ${e.message ?? e.code}';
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
      print('Unexpected error during Google Sign-Up: $e');

      String errorMessage = 'An unexpected error occurred. Please try again.';
      if (e.toString().contains('network') ||
          e.toString().contains('Network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Request timed out. Please try again.';
      } else if (e.toString().contains('10') || e.toString().contains('DEVELOPER_ERROR')) {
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

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Create Firebase account with email and password
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      print('Creating Firebase account with email: $email');

      // Create user with email and password
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Wait a moment for the user object to be fully initialized
      await Future.delayed(const Duration(milliseconds: 100));

      print(
          'Firebase account created successfully! User ID: ${credential.user?.uid}');

      // If Firebase account creation successful, optionally save to local database
      if (credential.user != null) {
        try {
          final insertedId = await DatabaseHelper.addUser(
            _phoneController.text.trim(), // idNumber
            _nameController.text.trim(), // fullName
            email, // store email as username for consistent lookup after login
            password, // password
          );
          print('User saved to local database');
          await DatabaseHelper.setCurrentUser(insertedId);
        } catch (dbError) {
          // Log but don't fail registration if local DB save fails
          print('Warning: Failed to save to local database: $dbError');
          // Firebase account is still created, so continue
        }
      }

      setState(() => _isLoading = false);

      // Show success dialog
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kLargeBorderRadius / 2)),
          backgroundColor: kCardPastelBlue,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: kPrimaryBlue,
                size: 60,
              ),
              const SizedBox(height: 16),
              const Text(
                "Registration Successful!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: kDarkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Your account has been created successfully.\n\nUse your EMAIL to log in:\n${_emailController.text.trim()}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: kLightText),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: kPrimaryBlue.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(kLargeBorderRadius / 2),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 300),
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const LoginScreen(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(-1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  child: const Text(
                    "Proceed to Login",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);

      if (!mounted) return;

      // Debug logging
      print('Firebase Auth Error Code: ${e.code}');
      print('Firebase Auth Error Message: ${e.message}');

      String message = 'Registration failed. Please try again.';

      if (e.code == 'weak-password') {
        message =
            'The password provided is too weak. Please use at least 6 characters.';
      } else if (e.code == 'email-already-in-use') {
        message =
            'An account already exists for this email. Please use a different email or try logging in.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'operation-not-allowed') {
        message =
            'Email/password accounts are not enabled. Please contact support.';
      } else if (e.message != null &&
          e.message!.contains('CONFIGURATION_NOT_FOUND')) {
        message =
            'Email/Password authentication is not enabled in Firebase.\n\n'
            'To fix this:\n'
            '1. Go to Firebase Console (https://console.firebase.google.com)\n'
            '2. Select your project (borrowhub-f6fd2)\n'
            '3. Go to Authentication > Sign-in method\n'
            '4. Enable "Email/Password" provider\n'
            '5. Click Save';
      } else {
        message = 'Registration failed: ${e.message ?? e.code}';
      }

      // Show error in a dialog for CONFIGURATION_NOT_FOUND so user can read the instructions
      if (e.message != null && e.message!.contains('CONFIGURATION_NOT_FOUND')) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Firebase Configuration Required'),
              content: SingleChildScrollView(
                child: Text(message),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e, stackTrace) {
      setState(() => _isLoading = false);

      if (!mounted) return;

      // Debug logging for non-Firebase errors
      print('Registration Error: $e');
      print('Stack Trace: $stackTrace');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 5),
        ),
      );
    }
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
          child: AnimatedContainer(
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
                children: [
                  Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: kPrimaryBlue,
                      letterSpacing: -0.5,
                      shadows: [
                        Shadow(
                          color: kPrimaryBlue.withOpacity(0.18),
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Join our community in a few simple steps.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: kLightText,
                        fontSize: 16,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 40),

                  // Form Fields
                  buildTextField(
                    controller: _usernameController,
                    label: "Username",
                    icon: Icons.account_circle_outlined,
                    validator: (v) =>
                        v!.isEmpty ? "Username is required" : null,
                  ),
                  const SizedBox(height: 20),
                  buildTextField(
                    controller: _nameController,
                    label: "Full Name",
                    icon: Icons.person_outline,
                    validator: (v) => v!.isEmpty ? "Name is required" : null,
                  ),
                  const SizedBox(height: 20),
                  buildTextField(
                    controller: _emailController,
                    label: "Email",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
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
                  buildTextField(
                    controller: _phoneController,
                    label: "ID Number",
                    icon: Icons.badge_outlined,
                    keyboardType: TextInputType.text,
                    validator: (v) => v == null || v.isEmpty
                        ? "Enter a valid ID number"
                        : null,
                  ),
                  const SizedBox(height: 20),
                  buildPasswordField(
                    controller: _passwordController,
                    label: "Password",
                    icon: Icons.lock_outline_rounded,
                    hidden: _hidePassword,
                    toggle: togglePassword,
                    validator: (v) =>
                        v!.length < 6 ? "Minimum 6 characters" : null,
                  ),
                  const SizedBox(height: 20),
                  buildPasswordField(
                    controller: _confirmPasswordController,
                    label: "Confirm Password",
                    icon: Icons.lock_outline_rounded,
                    hidden: _hideConfirmPassword,
                    toggle: toggleConfirmPassword,
                    validator: (v) {
                      if (v!.isEmpty) return "Confirm password is required";
                      if (v != _passwordController.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),

                  // Sign Up Button
                  _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: kPrimaryBlue))
                      : SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _registerUser,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryBlue,
                              foregroundColor: Colors.white,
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
                            child: const Text("Sign Up"),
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
                                : _handleGoogleSignUp,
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
                            label: const Text("Sign up with Google"),
                          ),
                  ),
                  const SizedBox(height: 25),

                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(color: kLightText, fontSize: 15),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 300),
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const LoginScreen(),
                                transitionsBuilder: (context, animation,
                                    secondaryAnimation, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(-1.0, 0.0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                              ));
                        },
                        child: Text(
                          "Login",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: kPrimaryBlue.withOpacity(0.9),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      onChanged: label == "Full Name"
          ? (value) {
              final titleCased = toTitleCase(value);
              if (titleCased != value) {
                controller.value = controller.value.copyWith(
                  text: titleCased,
                  selection: TextSelection.collapsed(offset: titleCased.length),
                );
              }
            }
          : null,
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: kDarkText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: kLightText, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: kPrimaryBlue.withOpacity(0.7)),
        filled: true,
        fillColor: kPastelBlueBg.withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: const BorderSide(color: kPrimaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
      ),
    );
  }

  Widget buildPasswordField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool hidden,
    required VoidCallback toggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: hidden,
      validator: validator,
      style: const TextStyle(color: kDarkText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: kLightText, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: kPrimaryBlue.withOpacity(0.7)),
        suffixIcon: IconButton(
          icon: Icon(
              hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: kPrimaryBlue.withOpacity(0.7)),
          onPressed: toggle,
        ),
        filled: true,
        fillColor: kPastelBlueBg.withOpacity(0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: const BorderSide(color: kPrimaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kLargeBorderRadius / 2),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
      ),
    );
  }
}
