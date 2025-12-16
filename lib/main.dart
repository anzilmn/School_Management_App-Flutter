// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart'; 
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart'; 
import 'package:school_management_app/features/student/provider/student_provider.dart'; // REQUIRED NEW IMPORT
import 'package:school_management_app/features/admin/presentation/pages/admin_home_page.dart';
import 'package:school_management_app/features/authentication/presentation/login_screen.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
import 'package:school_management_app/features/student/presentation/pages/student_home_page.dart';
import 'package:school_management_app/features/teacher/presentation/pages/teacher_home_page.dart';
 
// The sqflite import is generally not required in main.dart unless you perform an explicit database initialization here.

void main() {
  runApp(
    MultiProvider(
      providers: [
        // 1. Core Authentication Provider
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // 2. Admin Feature Provider 
        ChangeNotifierProvider(create: (_) => AdminProvider()), 
        
        // 3. Teacher Feature Provider (Requires AuthProvider)
        ChangeNotifierProvider<TeacherProvider>(
          create: (context) => TeacherProvider(context.read<AuthProvider>()),
        ), 
        
        // 4. Student Feature Provider (Requires AuthProvider)
        ChangeNotifierProvider<StudentProvider>(
          create: (context) => StudentProvider(context.read<AuthProvider>()),
        ), // ADDED the Student Provider
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Management App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // The Home widget decides which screen to show based on login status and role
      home: const AuthenticationWrapper(),
    );
  }
}

// Helper widget to handle routing based on AuthProvider state
class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to the AuthProvider to rebuild when login/logout status changes
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isAuthenticated) {
      // User is logged in, route to the appropriate home screen based on role
      switch (authProvider.userRole) {
        case 'admin':
          return const AdminHomePage();
        case 'teacher':
          return const TeacherHomePage();
        case 'student':
          return const StudentHomePage();
        default:
          // Fallback if role is unknown
          return const LoginScreen(); 
      }
    } else {
      // User is not logged in, show the Login Screen
      return const LoginScreen();
    }
  }
}