// lib/features/authentication/presentation/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart'; // Import sqflite for ConflictAlgorithm
import 'package:school_management_app/core/database/database_helper.dart'; // Needed for initial DB setup/testing
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';

// --- Global Theme Color & Branding ---
const Color kPrimaryColor = Color(0xFF1A237E); // Deep Indigo
const Color kSecondaryColor = Color(0xFF42A5F5); // Light Blue Accent

// --- Temporary Initialization Function for Testing ---
Future<void> _initializeDatabase() async {
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database; 

  // --- Add a default Admin user for testing ---
  final adminUser = {
    'name': 'System Admin',
    'id': 1, 
    'email': 'admin@school.edu',
    'password_hash': '123', 
    'role': 'admin',
    'class_id': 0, 
  };
  
  try {
    final db = await dbHelper.database;
    await db.insert('Users', adminUser, conflictAlgorithm: ConflictAlgorithm.ignore);
    print('Default Admin User initialized (if not already present).');
  } catch (e) {
      // Insertion failed for other reasons
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Keeping default text for quick testing
  final _emailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize default admin user when the screen is first loaded
    _initializeDatabase();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final success = await authProvider.login(
        _emailController.text.trim(), 
        _passwordController.text.trim(),
      );

      if (success) {
        final currentUser = authProvider.currentUser;
        final String role = currentUser?.role ?? 'User';
        final String name = currentUser?.name ?? 'Valued User';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Successful! Welcome, $name (${role.toUpperCase()})'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2), 
          ),
        );
      } else {
        // Show an error message if login failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login Failed: Invalid credentials.')),
        );
      }
      
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Premium Background: Gradient
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kPrimaryColor, Color(0xFF455A64)], // Deep Indigo to Blue Grey
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            // 2. Card-based Form
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // 3. Branding Section
                      const Icon(
                        Icons.school, 
                        size: 80, 
                        color: kPrimaryColor
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'School Portal Login',
                        style: TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.w800, 
                          color: kPrimaryColor
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),

                      // Email Input
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration(
                          label: 'Email / User ID',
                          icon: Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email or user ID.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Input
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _buildInputDecoration(
                          label: 'Password',
                          icon: Icons.lock_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 40),

                      // Login Button
                      _isLoading
                          ? const CircularProgressIndicator(color: kPrimaryColor)
                          : ElevatedButton(
                              onPressed: _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 5,
                              ),
                              child: const Text(
                                'SECURE LOGIN',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                      const SizedBox(height: 20),

                      // Optional: Helper text
                      Text(
                        'Use your assigned credentials to log in.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 4. Helper for consistent premium input decoration
  InputDecoration _buildInputDecoration({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: kSecondaryColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
    );
  }
}