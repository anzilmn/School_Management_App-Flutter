// lib/features/teacher/presentation/pages/teacher_profile_screen.dart (EDITABLE PREMIUM DESIGN)

import 'dart:io'; // Required for File class

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart'; // Image Picker
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
// ⭐ NEW: Import the shared change password screen
import 'package:school_management_app/features/common/change_password_screen.dart'; 

// --- Global Theme Color for Teacher Portal ---
const Color kTeacherPrimaryColor = Color(0xFF00796B); // Dark Teal
const Color kTeacherAccentColor = Color(0xFF4DB6AC); // Light Teal/Aqua
const Color kDetailLabelColor = Color(0xFF757575); // Grey 600

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  // Controllers for editable fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // State for selected local image file
  File? _profileImageFile;

  @override
  void initState() {
    super.initState();
    // Initialize controllers and image URL from existing user data
    final currentUser = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (currentUser != null) {
      _nameController.text = currentUser.name;
      _emailController.text = currentUser.email;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Profile Picture Picker Implementation
  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image selected. Tap SAVE CHANGES to upload.')),
      );
    }
  }

  // Profile Update Logic
  void _updateProfile(AuthProvider provider) async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors in the form.')),
      );
      return;
    }

    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();

    final success = await provider.updateUserNameAndEmail(
      newName: newName,
      newEmail: newEmail,
      profilePicFile: _profileImageFile, // Pass the image file
    );

    // Clear local file state after successful update
    if (mounted && success) {
      setState(() {
        _profileImageFile = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: kTeacherPrimaryColor,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update profile. Check your input or network.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Helper widget for editable profile card (using TextFormField)
  Widget _buildEditableProfileCard({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required bool isEditable,
    Color color = kTeacherPrimaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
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
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontSize: 13,
            color: kDetailLabelColor,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: color, size: 28),
          suffixIcon: isEditable
              ? const Icon(Icons.edit_outlined, color: kDetailLabelColor, size: 20)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
        validator: (value) {
          if (!isEditable) return null;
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

  // Helper widget for static card style (extracted from the old _buildProfileCard)
  Widget _buildStaticProfileCard({
    required IconData icon,
    required String label,
    required String value,
    Color color = kTeacherPrimaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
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
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: kTeacherPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[50],
        child: Consumer<AuthProvider>(
          builder: (context, provider, child) {
            final currentUser = provider.currentUser;
            
            final role = currentUser?.role.toUpperCase() ?? 'N/A';
            
            // Determine the image source based on local file or stored URL/Path
            ImageProvider? profileImageProvider;

            if (_profileImageFile != null) {
              // Priority 1: Use the locally selected image file (before update)
              profileImageProvider = FileImage(_profileImageFile!);
            } else if (currentUser?.profilePicUrl != null) {
              final url = currentUser!.profilePicUrl!;
              
              // ⭐ CORE FIX IMPLEMENTED HERE
              if (url.startsWith('http') || url.startsWith('https')) {
                // Network Image (if using a remote server)
                profileImageProvider = NetworkImage(url); 
              } else if (File(url).existsSync()) {
                // Local File Image (for paths saved on device, which is what AuthProvider saves)
                profileImageProvider = FileImage(File(url));
              }
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Profile Icon Section ---
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 65,
                                backgroundColor: kTeacherAccentColor.withOpacity(0.3),
                                // Use the determined profileImageProvider
                                backgroundImage: profileImageProvider,
                                child: profileImageProvider == null
                                    ? const Icon(Icons.badge, size: 60, color: Colors.white)
                                    : null,
                              ),
                              // Edit icon on the avatar
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: provider.isLoading ? null : _pickProfileImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(100),
                                      border: Border.all(color: kTeacherPrimaryColor, width: 3),
                                    ),
                                    child: const Icon(Icons.photo_camera, size: 20, color: kTeacherPrimaryColor),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'ID: ${currentUser?.id ?? 'N/A'}',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- Profile Details Cards ---
                    _buildEditableProfileCard(
                      icon: Icons.person,
                      label: 'Full Name',
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      isEditable: true,
                    ),
                    const SizedBox(height: 15),

                    _buildEditableProfileCard(
                      icon: Icons.email,
                      label: 'Email Address (Login ID)',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      isEditable: true,
                    ),
                    const SizedBox(height: 15),
                    
                    _buildStaticProfileCard(
                      icon: Icons.security,
                      label: 'User Role',
                      value: role,
                      color: Colors.deepOrange, // Different color for importance
                    ),
                    
                    const SizedBox(height: 40),

                    // Save Changes Button (Premium Style)
                    ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : () => _updateProfile(provider),
                      icon: provider.isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: Text(provider.isLoading ? 'SAVING...' : 'SAVE CHANGES'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kTeacherPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 5,
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    // ⭐ NEW: Change Password Button (Teacher)
                    Card(
                      margin: EdgeInsets.zero,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const Icon(Icons.vpn_key_rounded, color: kTeacherPrimaryColor), 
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
            );
          },
        ),
      ),
    );
  }
}