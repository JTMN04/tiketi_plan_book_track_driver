import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tiketi_plan_book_track_driver/components/bottom_nav_bar.dart';
import 'package:tiketi_plan_book_track_driver/screens/authentication/login_screen.dart';
import 'package:tiketi_plan_book_track_driver/screens/authentication/on_error.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return OnErrorScreen();
        }
        if (snapshot.hasData) {
          print('User logged in');
          return const BottomNavBar();
        }
        return const LoginScreen();
      },
    );
  }
}
