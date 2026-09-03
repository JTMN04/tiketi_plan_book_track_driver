import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tiketi_plan_book_track_driver/services/authentication_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    void handleSignupError(String? message) async {
      if (message != null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      }
    }

    void removeScreenFromStack() {
      if (mounted) {
        Navigator.pop(context);
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Sign Up',
                          style: GoogleFonts.plusJakartaSans(
                            textStyle: TextStyle(
                              color: Color(0xFF191c1d),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create an account to book your next trip',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            textStyle: TextStyle(
                              color: Color(0xFF191c1d),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Full name',
                              style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                  color: Color(0xFF191c1d),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _fullNameController,
                              decoration: InputDecoration(
                                hintText: 'John Doe',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Email',
                              style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                  color: Color(0xFF191c1d),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                hintText: 'johndoe@gmail.com',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Phone Number',
                              style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                  color: Color(0xFF191c1d),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _phoneNumberController,
                              decoration: InputDecoration(
                                labelText: '+260 |',
                                hintText: ' 907 567 574',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Password',
                              style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                  color: Color(0xFF191c1d),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: '********',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: FilledButton(
                                onPressed: () async {
                                  Future<String?> authMessage;
                                  String? message;
                                  if (_fullNameController.text
                                          .trim()
                                          .isNotEmpty &&
                                      _emailController.text.trim().isNotEmpty &&
                                      _phoneNumberController.text
                                          .trim()
                                          .isNotEmpty &&
                                      _passwordController.text.isNotEmpty) {
                                    if (!(_passwordController.text.length <
                                        6)) {
                                      setState(() {
                                        _isLoading = true;
                                      });
                                      authMessage =
                                          AuthenticationService.signup(
                                            emailControllerText:
                                                _emailController.text.trim(),
                                            passwordControllerText:
                                                _passwordController.text,
                                            phoneNumberControllerText:
                                                _phoneNumberController.text
                                                    .trim(),
                                            fullNameControllerText:
                                                _fullNameController.text.trim(),
                                          );
                                      message = await authMessage;
                                    } else {
                                      message =
                                          'Password must be at least 6 characters long';
                                    }
                                  } else {
                                    message =
                                        'Fill in all the fields to continue';
                                  }
                                  setState(() {
                                    _isLoading = false;
                                  });
                                  if (message != null) {
                                    handleSignupError(message);
                                  } else {
                                    if (mounted) {
                                      removeScreenFromStack();
                                    }
                                  }
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: Color(0xFF2D2974),
                                  foregroundColor: Color(0xFFE7E8E9),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  'Sign Up',
                                  style: GoogleFonts.plusJakartaSans(
                                    textStyle: TextStyle(
                                      color: Color(0xFFE7E8E9),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Row(
                              spacing: 8,
                              children: [
                                Expanded(child: const Divider()),
                                Text(
                                  'Or sign up with',
                                  style: GoogleFonts.plusJakartaSans(
                                    textStyle: TextStyle(
                                      color: Color(0xFF191c1d),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Expanded(child: const Divider()),
                              ],
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Color(0xFF191c1d)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Image.asset(
                                    //   'assets/images/google.png',
                                    //   width: 24,
                                    //   height: 24,
                                    // ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Sign up with Google',
                                      style: GoogleFonts.plusJakartaSans(
                                        textStyle: TextStyle(
                                          color: Color(0xFF191c1d),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: GoogleFonts.plusJakartaSans(
                                textStyle: TextStyle(
                                  color: Color(0xFF191c1d),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                if (mounted) {
                                  Navigator.pop(context);
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Color(0xFF2D2974),
                              ),
                              child: Text(
                                'Log In',
                                style: GoogleFonts.plusJakartaSans(
                                  textStyle: TextStyle(
                                    color: Color(0xFF2D2974),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_isLoading) ...[
            Container(
              color: colorScheme.primaryContainer.withValues(alpha: 0.7),
              child: Center(
                child: CircularProgressIndicator(color: colorScheme.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
