// lib/features/admin/presentation/pages/edit_user_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/user_model.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';

// --- Custom Colors for Styling ---
const Color kAdminPrimary = Color(0xFF1976D2); // Deep Blue (Primary Action Color)
const Color kAdminAccent = Color(0xFFBBDEFB); // Light Blue (Input Border/Focus Color)
const Color kAdminBackground = Color(0xFFF5F5F5); // Light Grey Background
const Color kInputFill = Color(0xFFE3F2FD); // Very Light Blue for fields

class EditUserScreen extends StatefulWidget {
  final UserModel user;
  
  const EditUserScreen({super.key, required this.user});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers initialized with existing user data
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController(); // Empty for optional password change

  late String _selectedRole;
  int? _selectedClassId;

  bool _isLoading = false;
  final List<String> _roles = ['admin', 'teacher', 'student'];

  @override
  void initState() {
    super.initState();
    // Initialize controllers and state variables with the passed-in user object
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _selectedRole = widget.user.role;
    _selectedClassId = widget.user.classId; // Will be null for non-students
  }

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

      final success = await adminProvider.updateUser(
        id: widget.user.id!,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _selectedRole,
        classId: _selectedRole == 'student' ? _selectedClassId : null,
        newPassword: _passwordController.text.isNotEmpty ? _passwordController.text.trim() : null,
      );

      setState(() {
        _isLoading = false;
      });

      if (success) {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${widget.user.name} updated successfully!'), backgroundColor: kAdminPrimary),
          );
          Navigator.of(context).pop(); // Go back to Manage Users screen
        }
      } else {
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update user.'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  // --- Helper function for premium input decoration ---
  InputDecoration _buildInputDecoration(String labelText, IconData icon) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kAdminPrimary),
      filled: true,
      fillColor: kInputFill,
      prefixIcon: Icon(icon, color: kAdminPrimary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // Hide default border when filled
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAdminAccent, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAdminPrimary, width: 2.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: Text(
          'Edit ${widget.user.role[0].toUpperCase() + widget.user.role.substring(1)}',
          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: kAdminPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      backgroundColor: kAdminBackground,

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- Role Selection Dropdown (Styled) ---
              DropdownButtonFormField<String>(
                decoration: _buildInputDecoration('User Role', Icons.assignment_ind),
                value: _selectedRole,
                dropdownColor: kInputFill,
                items: _roles.map((role) {
                  return DropdownMenuItem(value: role, child: Text(role[0].toUpperCase() + role.substring(1)),);
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedRole = newValue!;
                    if (newValue != 'student') {
                      _selectedClassId = null; // Reset class assignment
                    }
                  });
                },
              ),
              const SizedBox(height: 20),

              // --- Name Input (Styled) ---
              TextFormField(
                controller: _nameController,
                decoration: _buildInputDecoration('Full Name', Icons.person),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 20),

              // --- Email Input (Styled) ---
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _buildInputDecoration('Email', Icons.email),
                validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email.' : null,
              ),
              const SizedBox(height: 20),

              // --- Password Input (Optional Change) (Styled) ---
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _buildInputDecoration(
                  'New Password (Leave blank to keep current)',
                  Icons.lock_reset,
                ),
                validator: (value) => value != null && value.isNotEmpty && value.length < 3 ? 'Password must be at least 3 characters.' : null,
              ),
              const SizedBox(height: 20),

              // --- Class Dropdown (Conditional for Students) (Styled) ---
              if (_selectedRole == 'student')
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: DropdownButtonFormField<int>(
                    decoration: _buildInputDecoration('Assign Class', Icons.school),
                    value: _selectedClassId,
                    dropdownColor: kInputFill,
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
                        ? const Text('No classes available.')
                        : const Text('Select Class'),
                  ),
                ),

              // --- Submit Button (Styled) ---
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: kAdminPrimary, // Deep Blue
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: _isLoading 
                    ? const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text('SAVE CHANGES', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
