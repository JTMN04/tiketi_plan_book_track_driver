import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tiketi_plan_book_track_driver/auth_gate.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget{
  const MyApp({super.key});

  //This widget is the root of the application
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiketi',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Color(0xFF1C3D6E))),
      home: const AuthGate(),
    );
  }
}