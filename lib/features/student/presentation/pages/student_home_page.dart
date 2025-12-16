import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';

// Feature Screens
import 'package:school_management_app/features/student/presentation/pages/timetable_viewer_screen.dart';
import 'package:school_management_app/features/student/presentation/pages/grades_viewer_screen.dart';
import 'package:school_management_app/features/student/presentation/pages/announcements_viewer_screen.dart';
import 'package:school_management_app/features/student/presentation/pages/class_roster_viewer_screen.dart';
import 'package:school_management_app/features/student/presentation/pages/student_profile_screen.dart';
// ⭐ NEW IMPORT FOR ATTENDANCE
import 'package:school_management_app/features/student/presentation/pages/attendance_viewer_screen.dart';

// Theme Colors
const Color kStudentDashboardPrimary = Color(0xFF4DB6AC);
const Color kStudentDashboardAccent = Color(0xFFE0F2F1);
const Color kDashboardTextColor = Color(0xFF004D40);

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  // Dashboard Feature Card Widget
  Widget _buildFeatureCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Widget screen,
  }) {
    return Card(
      color: Colors.white,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon, size: 40, color: iconColor),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kDashboardTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Logout handler
  void _handleLogout(BuildContext context, AuthProvider provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Successfully logged out!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      provider.logout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    final displayClassInfo = currentUser?.className ??
        (currentUser?.classId != null ? 'ID: ${currentUser!.classId}' : 'N/A');

    return Scaffold(
      backgroundColor: kStudentDashboardAccent,
      appBar: AppBar(
        title: const Text('Student Portal'),
        backgroundColor: kStudentDashboardPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Profile Button
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const StudentProfileScreen(),
                ),
              );
            },
          ),
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context, authProvider),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Header Section
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: const BoxDecoration(
                color: kStudentDashboardPrimary,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${currentUser?.name ?? 'Student'}!',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kStudentDashboardAccent.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Class: $displayClassInfo',
                      style: const TextStyle(
                        fontSize: 16,
                        color: kDashboardTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dashboard Grid
          SliverPadding(
            padding: const EdgeInsets.all(20.0),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.95,
              children: [
                _buildFeatureCard(
                  context: context,
                  icon: Icons.schedule,
                  title: 'Timetable',
                  subtitle: 'Your daily and weekly class schedule.',
                  iconColor: const Color(0xFF673AB7),
                  screen: const TimetableViewerScreen(),
                ),
                _buildFeatureCard(
                  context: context,
                  icon: Icons.assessment,
                  title: 'My Marks',
                  subtitle: 'Check your scores for assignments and exams.',
                  iconColor: const Color(0xFFFBC02D),
                  screen: const GradesViewerScreen(),
                ),
                // ⭐ NEW ATTENDANCE CARD
                _buildFeatureCard(
                  context: context,
                  icon: Icons.check_circle_outline, // Great icon for attendance
                  title: 'Attendance',
                  subtitle: 'View your monthly and yearly attendance status.',
                  iconColor: const Color(0xFF4CAF50), // Green for Attendance
                  screen: const AttendanceViewerScreen(), 
                ),
                _buildFeatureCard(
                  context: context,
                  icon: Icons.campaign,
                  title: 'Announcements',
                  subtitle:
                      'View broadcasts from the administration or teachers.',
                  iconColor: const Color(0xFF0288D1),
                  screen: const AnnouncementsViewerScreen(),
                ),
                _buildFeatureCard(
                  context: context,
                  icon: Icons.people_alt,
                  title: 'Class Roster',
                  subtitle: 'See the list of students in your assigned class.',
                  iconColor: const Color(0xFF6D4C41),
                  screen: const ClassRosterViewerScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}