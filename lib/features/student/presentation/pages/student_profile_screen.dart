// lib/features/authentication/presentation/student_profile_screen.dart (EDITABLE PREMIUM DESIGN)

import 'dart:io'; // Required for File class
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart'; // Image Picker
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
// ⭐ NEW: Import the shared change password screen
import 'package:school_management_app/features/common/change_password_screen.dart'; 

// --- Custom Colors for Premium Design ---
const Color kStudentDashboardPrimary = Color(0xFF4DB6AC);
const Color kProfileAccentColor = Color(0xFFBBDEFB); // Blue 100 - Light accent
const Color kCardBackgroundColor = Colors.white;
const Color kDetailLabelColor = Color(0xFF757575); // Grey 600
const Color kNameValueColor = Color(0xFF1A237E); // Deep Indigo 900
const Color kRoleColor = Color(0xFFD32F2F); // Red 700
const Color kClassColor = Color(0xFF388E3C); // Green 700

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  // Controllers for editable fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Variable for the image file selected by the user
  File? _profileImageFile;

  // Amount of overlap to be created
  static const double _overlapHeight = 20.0; 

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing user data on startup
    final currentUser = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (currentUser != null) {
      _nameController.text = currentUser.name; // Assumes name is non-nullable String
      _emailController.text = currentUser.email; // Assumes email is non-nullable String
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // --- Profile Picture Picker Implementation (Unchanged) ---
  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75, // Adjust quality as needed
    );

    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected. Tap UPDATE to save.')),
      );
    }
  }

  // --- Profile Update Logic (Unchanged in terms of logic flow) ---
  void _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors in the form.')),
      );
      return;
    }

    final provider = Provider.of<AuthProvider>(context, listen: false);

    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();
    
    // UPDATED CALL to pass the image file
    final success = await provider.updateUserNameAndEmail(
      newName: newName,
      newEmail: newEmail,
      profilePicFile: _profileImageFile, // Pass the image file
    );
    
    // Clear the local file state after a successful update to prevent re-upload
    if (success) {
      setState(() {
        _profileImageFile = null;
      });
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: kClassColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile. Check your input or network.'),
            backgroundColor: kRoleColor,
          ),
        );
      }
    }
  }

  // Helper widget for consistent card style (Unchanged)
  Widget _buildEditableProfileCard({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required bool isEditable,
    Color iconColor = kStudentDashboardPrimary,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: kCardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: !isEditable,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: kNameValueColor,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontSize: 13,
            color: kDetailLabelColor,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: iconColor, size: 28),
          suffixIcon: isEditable
              ? const Icon(Icons.edit_outlined, color: kDetailLabelColor, size: 20)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'This field cannot be empty';
          }
          if (keyboardType == TextInputType.emailAddress && !value.contains('@')) {
            return 'Please enter a valid email';
          }
          return null;
        },
      ),
    );
  }

  // Helper widget for static card style (Unchanged)
  Widget _buildStaticProfileCard({
    required IconData icon,
    required String label,
    required String value,
    Color iconColor = kStudentDashboardPrimary,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: kDetailLabelColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: kNameValueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: kStudentDashboardPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, provider, child) {
          final currentUser = provider.currentUser;

          final role = currentUser?.role.toUpperCase() ?? 'N/A';
          final classInfo = currentUser?.className ??
              (currentUser?.classId != null ? 'Class ID: ${currentUser!.classId}' : 'N/A');
          
          // Determine the image source based on local file or stored URL/Path
          ImageProvider? profileImageProvider;
          
          if (_profileImageFile != null) {
            // Priority 1: Use the locally selected image file (before update)
            profileImageProvider = FileImage(_profileImageFile!);
          } else if (currentUser?.profilePicUrl != null) {
            final url = currentUser!.profilePicUrl!;
            
            // ⭐ FIX: Check if the URL is a local file path or a network URL
            if (url.startsWith('http') || url.startsWith('https')) {
              // Network Image (if using a remote server)
              profileImageProvider = NetworkImage(url); 
            } else if (File(url).existsSync()) {
              // Local File Image (for paths saved on device, which is what we are now saving)
              profileImageProvider = FileImage(File(url));
            }
          }
          
          return Stack(
            children: [
              // 1. Blue Header Background
              Container(
                height: 180, // Define a specific height for the background
                color: kStudentDashboardPrimary,
              ),

              // 2. Scrollable Content (Avatar and Form)
              SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header with avatar 
                      Container(
                        color: Colors.transparent, // Ensure it's transparent inside the Stack
                        padding: const EdgeInsets.only(top: 10, bottom: 40 + _overlapHeight), // Pushes content down
                        child: Center(
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 60,
                                    backgroundColor: kProfileAccentColor,
                                    // Use the determined profileImageProvider
                                    backgroundImage: profileImageProvider,
                                    child: profileImageProvider == null
                                        ? const Icon(Icons.person, size: 60, color: kStudentDashboardPrimary)
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: _pickProfileImage,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: kCardBackgroundColor,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: Colors.black26, blurRadius: 4),
                                          ],
                                        ),
                                        child: const Icon(Icons.camera_alt,
                                            size: 20, color: kStudentDashboardPrimary),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                provider.currentUser?.name ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                      // Content Section 
                      Transform.translate(
                        offset: const Offset(0.0, -_overlapHeight),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            children: [
                              // Editable Name
                              _buildEditableProfileCard(
                                icon: Icons.person_outline,
                                label: 'Full Name',
                                controller: _nameController,
                                keyboardType: TextInputType.name,
                                isEditable: true,
                              ),
                              const SizedBox(height: 15),

                              // Editable Email
                              _buildEditableProfileCard(
                                icon: Icons.mail_outline,
                                label: 'Email Address (Login ID)',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                isEditable: true,
                              ),
                              const SizedBox(height: 15),

                              // Static Role
                              _buildStaticProfileCard(
                                icon: Icons.shield_outlined,
                                label: 'User Role',
                                value: role,
                                iconColor: kRoleColor,
                              ),
                              const SizedBox(height: 15),

                              // Static Class
                              _buildStaticProfileCard(
                                icon: Icons.bookmark_border,
                                label: 'Assigned Class',
                                value: classInfo,
                                iconColor: kClassColor,
                              ),
                              const SizedBox(height: 30),

                              // Update button
                              SizedBox(
                                width: double.infinity, // Forces the button to take full width
                                child: ElevatedButton.icon(
                                  onPressed: provider.isLoading ? null : _updateProfile,
                                  icon: provider.isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              color: Colors.white, strokeWidth: 2),
                                        )
                                      : const Icon(Icons.cloud_upload),
                                  label: Text(provider.isLoading ? 'UPDATING...' : 'UPDATE PROFILE'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kStudentDashboardPrimary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 15),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                            
                              const SizedBox(height: 20),

                              // Change Password Button (Student)
                              Card(
                                margin: EdgeInsets.zero,
                                elevation: 4,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                child: ListTile(
                                  leading: const Icon(Icons.vpn_key_rounded, color: kStudentDashboardPrimary), 
                                  title: const Text(
                                    'Change Password',
                                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                                  ),
                                  trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: kDetailLabelColor),
                                  onTap: () {
                                    // Navigate to the shared ChangePasswordScreen
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const ChangePasswordScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 30),

                              // Logout Button (Placeholder for existing design)
                              
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}