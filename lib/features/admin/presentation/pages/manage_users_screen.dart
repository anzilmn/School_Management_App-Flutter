// lib/features/admin/presentation/pages/manage_users_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/user_model.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';
import 'package:school_management_app/features/admin/presentation/pages/add_user_screen.dart'; 
// ✨ NEW IMPORT
import 'package:school_management_app/features/admin/presentation/pages/edit_user_screen.dart'; 

// --- Custom Colors (Defined locally for styling consistency) ---
const Color kAdminPrimary = Color(0xFF1976D2); // Deep Blue
const Color kAdminAccent = Color(0xFF90CAF9); // Light Blue
const Color kAdminBackground = Color(0xFFF5F5F5); // Grey 100
const Color kCardColor = Color(0xFFFFFFFF); // White
const Color kTeacherIconColor = Color(0xFF009688); // Teal
const Color kStudentIconColor = Color(0xFFFFA726); // Orange

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  @override
  void initState() {
    super.initState();
    // Load all data (users, classes, subjects) upon entering the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // NOTE: Using fetchAllData now for class list needed in Add/Edit screens
      Provider.of<AdminProvider>(context, listen: false).fetchAllData();
    });
  }

  // Function to navigate to the Add User screen
  void _navigateToAddUser() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddUserScreen(),
      ),
    );
  }
  
  // ✨ NEW: Function to navigate to Edit User screen
  void _navigateToEditUser(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditUserScreen(user: user),
      ),
    );
  }

  // ✨ UPDATED: Function to show Delete Confirmation Dialog with Premium Style
  Future<void> _confirmAndDelete(UserModel user) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Confirm Deletion', style: TextStyle(color: kAdminPrimary, fontWeight: FontWeight.bold)),
          content: Text('Are you sure you want to delete user "${user.name}"? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
              child: const Text('Delete'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      final success = await adminProvider.deleteUser(user.id!);

      if (mounted) {
        // Premium SnackBar style
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '${user.name} deleted successfully.' : 'Failed to delete ${user.name}.'),
            backgroundColor: success ? kAdminPrimary : Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('Manage Users', style: TextStyle(fontWeight: FontWeight.w600, color: kCardColor)),
        backgroundColor: kAdminPrimary, // Deep Blue
        elevation: 4,
      ),
      backgroundColor: kAdminBackground, // Light Grey Background
      
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, child) {
          if (adminProvider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kAdminPrimary));
          }

          final teachers = adminProvider.getUsersByRole('teacher');
          final students = adminProvider.getUsersByRole('student');
          final admins = adminProvider.getUsersByRole('admin'); 

          return ListView(
            padding: const EdgeInsets.all(12.0),
            children: [
              // --- Admin List ---
              _buildUserSection('Administrators (${admins.length})', admins),
              const SizedBox(height: 8),
              Divider(color: kAdminAccent, thickness: 1.5),
              const SizedBox(height: 8),

              // --- Teacher List ---
              _buildUserSection('Teachers (${teachers.length})', teachers),
              const SizedBox(height: 8),
              Divider(color: kAdminAccent, thickness: 1.5),
              const SizedBox(height: 8),
              
              // --- Student List ---
              _buildUserSection('Students (${students.length})', students),
              
            ],
          );
        },
      ),
      
      // ⭐ PREMIUM FLOATING ACTION BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddUser,
        label: const Text('Add New User', style: TextStyle(color: kCardColor, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.person_add, color: kCardColor),
        backgroundColor: kAdminPrimary, // Deep Blue
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
  
  // Helper widget to build the user list tiles (UPDATED with premium style)
  Widget _buildUserSection(String title, List<UserModel> users) {
    
    Color getRoleColor(String role) {
      switch (role) {
        case 'admin':
          return kAdminPrimary;
        case 'teacher':
          return kTeacherIconColor;
        case 'student':
          return kStudentIconColor;
        default:
          return Colors.grey;
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: kAdminPrimary), // Deep Blue Header
          ),
        ),
        ...users.map((user) => Card(
          // --- Premium Card Styling ---
          elevation: 3, 
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          color: kCardColor,

          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: getRoleColor(user.role).withOpacity(0.15), // Light background based on role
              child: Text(
                user.name[0].toUpperCase(), 
                style: TextStyle(fontWeight: FontWeight.bold, color: getRoleColor(user.role)), // Color based on role
              ),
            ),
            title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF333333))),
            subtitle: Text(user.email, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            
            // ✨ UPDATED: Trailing actions for Edit and Delete (Styled Icons)
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, size: 20, color: kAdminPrimary.withOpacity(0.7)), // Faded Blue for Edit
                  onPressed: () => _navigateToEditUser(user), // Call new navigation function
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: () => _confirmAndDelete(user), // Call delete confirmation function
                ),
              ],
            ),
          ),
        )).toList(),
      ],
    );
  }
}
