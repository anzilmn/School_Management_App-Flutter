// lib/features/admin/presentation/pages/add_user_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';

// --- Custom Color Palette ---
const Color kPrimaryColor = Color(0xFF0D47A1); // Deep Blue for primary actions
const Color kAccentColor = Color(0xFF1565C0); // Medium Blue
const Color kInputFillColor = Color(0xFFE3F2FD); // Very Light Blue for input background
const Color kTextColor = Color(0xFF263238); // Dark text color

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();

  // Use Controllers for text inputs
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // State variables for dropdowns/loading
  String _selectedRole = 'student'; // Default role
  int? _selectedClassId; // New variable to hold the selected ClassModel.id

  bool _isLoading = false;

  final List<String> _roles = ['student', 'teacher', 'admin'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      
      // Determine class ID based on role
      int? classId = _selectedRole == 'student' ? _selectedClassId : null;
      
      final success = await adminProvider.addUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
        classId: classId,
      );

      setState(() {
        _isLoading = false;
      });

      if (success) {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully created ${_nameController.text} as $_selectedRole!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        }
      } else {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to create user. Email might already be in use.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  /// Helper function for premium input decoration
  InputDecoration _buildInputDecoration({required String labelText, required IconData icon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kAccentColor, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: kInputFillColor,
      prefixIcon: Icon(icon, color: kPrimaryColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    // We listen to the provider here to get the list of classes
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text(
          'Add New User', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 5,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'User Credentials and Role Assignment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextColor),
              ),
              const Divider(height: 30),

              // --- Role Selection Dropdown ---
              DropdownButtonFormField<String>(
                decoration: _buildInputDecoration(labelText: 'User Role', icon: Icons.assignment_ind),
                value: _selectedRole,
                items: _roles.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role[0].toUpperCase() + role.substring(1), style: const TextStyle(color: kTextColor)),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedRole = newValue!;
                    // Reset class selection when role changes from Student
                    if (newValue != 'student') {
                      _selectedClassId = null; 
                    }
                  });
                },
              ),
              const SizedBox(height: 20),

              // --- Name Input ---
              TextFormField(
                controller: _nameController,
                decoration: _buildInputDecoration(labelText: 'Full Name', icon: Icons.person),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 20),

              // --- Email Input ---
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _buildInputDecoration(labelText: 'Email', icon: Icons.email),
                validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email.' : null,
              ),
              const SizedBox(height: 20),

              // --- Password Input ---
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _buildInputDecoration(labelText: 'Initial Password', icon: Icons.lock),
                validator: (value) => value == null || value.length < 3 ? 'Password must be at least 3 characters.' : null,
              ),
              const SizedBox(height: 20),

              // --- Class Dropdown (Conditional for Students) ---
              if (_selectedRole == 'student')
                Padding(
                  padding: const EdgeInsets.only(bottom: 30.0),
                  child: DropdownButtonFormField<int>(
                    decoration: _buildInputDecoration(labelText: 'Assign Class', icon: Icons.school),
                    style: const TextStyle(color: kTextColor),
                    value: _selectedClassId,
                    items: adminProvider.classes.map((classItem) {
                      return DropdownMenuItem<int>(
                        value: classItem.id,
                        child: Text('${classItem.name} (Teacher: ${classItem.classTeacherName ?? 'N/A'})'),
                      );
                    }).toList(),
                    onChanged: (int? newValue) {
                      setState(() {
                        _selectedClassId = newValue;
                      });
                    },
                    validator: (value) => _selectedRole == 'student' && value == null ? 'Student requires a class assignment.' : null,
                    hint: adminProvider.classes.isEmpty
                        ? const Text('No classes available. Create one first.', style: TextStyle(color: Colors.red))
                        : const Text('Select Class', style: TextStyle(color: kTextColor)),
                  ),
                ),

              // --- Submit Button ---
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55), // Increased button height
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 5,
                ),
                child: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text('CREATE USER ACCOUNT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
