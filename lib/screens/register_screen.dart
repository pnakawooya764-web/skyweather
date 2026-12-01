import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool acceptedTerms = false;
  bool busy = false;

  static const Color backgroundColor = Color(0xFF080A83);
  static const Color fieldColor = Color(0xFFFFD64A);
  static const Color fieldTextColor = Color(0xFF29204B);
  static const Color panelColor = Color(0xFF111078);
  static const Color borderColor = Color(0xFF3535A4);

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> createAccount() async {
    if (fullNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showMessage('Please complete all fields.');
      return;
    }

    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(emailController.text.trim())) {
      _showMessage('Please enter a valid email address.');
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showMessage('Passwords do not match.');
      return;
    }

    if (passwordController.text.length < 8) {
      _showMessage('Password must be at least 8 characters.');
      return;
    }

    if (!acceptedTerms) {
      _showMessage('Please accept the terms and privacy policy.');
      return;
    }

    setState(() => busy = true);
    try {
      final result = await AuthService().register(
        email: emailController.text,
        password: passwordController.text,
        fullName: fullNameController.text,
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        result.session == null
            ? 'Account created. Check your email to verify your address.'
            : 'Account created successfully.',
      );
      if (result.session != null) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      _showMessage(_registrationErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  String _registrationErrorMessage(Object error) {
    if (error.toString().toLowerCase().contains('not configured')) {
      return 'Supabase is not configured. Check SUPABASE_URL and the public key in .env.';
    }

    final serverMessage = error is AuthException
        ? error.message
        : error.toString().replaceFirst(RegExp(r'^[^:]+Exception:\s*'), '');
    final normalized = serverMessage.toLowerCase();

    if (normalized.contains('already registered') ||
        normalized.contains('user already exists') ||
        normalized.contains('already been registered')) {
      return 'An account already exists for this email. Sign in or reset the password.';
    }
    if (normalized.contains('password') &&
        (normalized.contains('weak') ||
            normalized.contains('least') ||
            normalized.contains('policy') ||
            normalized.contains('characters'))) {
      return 'Supabase rejected the password: $serverMessage';
    }
    if (normalized.contains('rate limit') ||
        normalized.contains('too many') ||
        normalized.contains('email rate')) {
      return 'Supabase is limiting signup attempts. Wait a few minutes and try again.';
    }
    if (normalized.contains('signups not allowed') ||
        normalized.contains('signup is disabled') ||
        normalized.contains('signup disabled')) {
      return 'Signup is disabled in Supabase. Enable new user signups in Authentication settings.';
    }
    if (normalized.contains('socketexception') ||
        normalized.contains('timed out') ||
        normalized.contains('failed host lookup') ||
        normalized.contains('network is unreachable')) {
      return 'Could not reach Supabase. Check the internet connection and project URL.';
    }
    if (normalized.contains('database error saving new user') ||
        normalized.contains('trigger')) {
      return 'Supabase could not create the profile/preferences row. Check the auth trigger and Postgres logs.';
    }

    return 'Signup failed: $serverMessage';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 44,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 15),

                    const Text(
                      'Join Sky Weather',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Unlock global satellite meteorology',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),

                    const SizedBox(height: 22),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: panelColor,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('FULL NAME'),
                          const SizedBox(height: 5),

                          _yellowField(
                            controller: fullNameController,
                            hint: 'Enter your full name',
                            keyboardType: TextInputType.name,
                          ),

                          const SizedBox(height: 13),

                          _label('EMAIL ADDRESS'),
                          const SizedBox(height: 5),

                          _yellowField(
                            controller: emailController,
                            hint: 'Enter your email address',
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 13),

                          _label('PASSWORD'),
                          const SizedBox(height: 5),

                          _yellowField(
                            controller: passwordController,
                            hint: 'Enter password',
                            obscureText: hidePassword,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  hidePassword = !hidePassword;
                                });
                              },
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: fieldTextColor,
                                size: 17,
                              ),
                            ),
                          ),

                          const SizedBox(height: 13),

                          _label('CONFIRM PASSWORD'),
                          const SizedBox(height: 5),

                          _yellowField(
                            controller: confirmPasswordController,
                            hint: 'Confirm password',
                            obscureText: hideConfirmPassword,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  hideConfirmPassword = !hideConfirmPassword;
                                });
                              },
                              icon: Icon(
                                hideConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: fieldTextColor,
                                size: 17,
                              ),
                            ),
                          ),

                          const SizedBox(height: 13),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: acceptedTerms,
                                  onChanged: (value) {
                                    setState(() {
                                      acceptedTerms = value ?? false;
                                    });
                                  },
                                  activeColor: const Color(0xFFFFC52D),
                                  checkColor: const Color(0xFF130B56),
                                  side: const BorderSide(color: Colors.white70),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),

                              const SizedBox(width: 7),

                              const Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Text(
                                    "I agree to Sky's Terms of Service & "
                                    "Privacy Policy.",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          _gradientButton(
                            text: 'Create Account',
                            onPressed: busy
                                ? null
                                : () {
                                    createAccount();
                                  },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 17),

                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(color: Colors.white, fontSize: 10),
                            children: [
                              TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Sign In',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _yellowField({
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: fieldTextColor, fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: fieldTextColor.withValues(alpha: 0.85),
          fontSize: 11,
        ),
        filled: true,
        fillColor: fieldColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 12,
        ),
        suffixIcon: suffixIcon,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 38,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
      ),
    );
  }

  Widget _gradientButton({
    required String text,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9954FF), Color(0xFFEC3EAB)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
