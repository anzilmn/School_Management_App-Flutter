// lib/features/teacher/presentation/pages/teacher_home_page.dart (PREMIUM DESIGN - FINAL)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
// Teacher Feature Imports
import 'package:school_management_app/features/teacher/presentation/pages/teacher_profile_screen.dart'; 
import 'package:school_management_app/features/teacher/presentation/pages/attendance_management_screen.dart'; 
import 'package:school_management_app/features/teacher/presentation/pages/grade_entry_screen.dart'; 
import 'package:school_management_app/features/teacher/presentation/screens/teacher_timetable_screen.dart'; 
// Shared Feature Imports
import 'package:school_management_app/features/student/presentation/pages/announcements_viewer_screen.dart'; 

// --- Global Theme Color for Teacher Portal (Consistent with Premium Profile) ---
const Color kTeacherPrimaryColor = Color(0xFF00796B); // Dark Teal
const Color kTeacherAccentColor = Color(0xFF4DB6AC); // Light Teal/Aqua

class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  // Helper widget for premium tile layout
  Widget _buildFeatureTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 6, // Increased elevation for a floating effect
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.black87
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ⭐ NEW: Logout handler function to show the SnackBar
  void _handleLogout(BuildContext context, AuthProvider provider) {
    // 1. Show the success message immediately
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Successfully logged out!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2), // Show for 2 seconds
      ),
    );

    // 2. Call the provider's logout method after a slight delay 
    // to allow the SnackBar to appear before navigation occurs.
    Future.delayed(const Duration(milliseconds: 100), () {
      provider.logout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userFullName = authProvider.currentUser?.name ?? 'Teacher';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Portal'),
        backgroundColor: kTeacherPrimaryColor,
        elevation: 0,
        actions: [
          // Profile Button
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const TeacherProfileScreen(),
                ),
              );
            },
          ),
          // Logout Button (UPDATED to call the new handler)
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context, authProvider), // ⭐ UPDATED HERE
          ),
        ],
      ),
      // Background gradient or simple consistent color
      body: Container(
        color: Colors.grey[50], // Light background for contrast
        child: Column(
          children: [
            // Header Section with Welcome Message
            Container(
              padding: const EdgeInsets.all(20.0),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: kTeacherPrimaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: 18, 
                      color: kTeacherAccentColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    userFullName,
                    style: const TextStyle(
                      fontSize: 30, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            
            // GridView for Management Actions (More dynamic look)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.9, // Make tiles slightly taller
                  ),
                  children: <Widget>[
                    // 1. Manage Attendance
                    _buildFeatureTile(
                      context,
                      icon: Icons.co_present,
                      title: 'Attendance',
                      subtitle: 'Record and update daily student presence.',
                      color: Colors.green.shade600,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AttendanceManagementScreen()));
                      },
                    ),

                    // 2. Grade Entry
                    _buildFeatureTile(
                      context,
                      icon: Icons.grading,
                      title: 'Grade Entry',
                      subtitle: 'Enter marks for assignments and exams.',
                      color: Colors.orange.shade600,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const GradeEntryScreen()));
                      },
                    ),

                    // 3. My Timetable
                    _buildFeatureTile(
                      context,
                      icon: Icons.schedule,
                      title: 'My Timetable',
                      subtitle: 'Check your assigned classes and subjects.',
                      color: Colors.deepPurple.shade700, 
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TeacherTimetableScreen()));
                      },
                    ),

                    // 4. Announcements
                    _buildFeatureTile(
                      context,
                      icon: Icons.campaign,
                      title: 'Announcements',
                      subtitle: 'View global broadcasts from the Administration.',
                      color: Colors.blueGrey,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AnnouncementsViewerScreen()));
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}