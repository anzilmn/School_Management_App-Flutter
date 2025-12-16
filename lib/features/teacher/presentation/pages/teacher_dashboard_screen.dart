// lib/features/teacher/presentation/pages/teacher_dashboard_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart';
import 'package:school_management_app/features/teacher/presentation/pages/attendance_management_screen.dart';
import 'package:school_management_app/features/teacher/presentation/pages/grade_entry_screen.dart';
import 'package:school_management_app/features/teacher/presentation/pages/teacher_announcement_screen.dart';
import 'package:school_management_app/features/teacher/presentation/pages/teacher_profile_screen.dart'; 

// --- Theme Colors for Premium Look ---
const Color kTeacherPrimaryColor = Color(0xFF004D40); // Darker Teal (Deep Primary)
const Color kTeacherAccentColor = Color(0xFF4DB6AC); // Lighter Teal (Accent)

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<AuthProvider>(context).currentUser;
    final teacherProvider = Provider.of<TeacherProvider>(context);

    // Define the navigation cards for the dashboard
    final List<_DashboardCardData> navCards = [
      _DashboardCardData(
        title: 'Take Attendance',
        icon: Icons.check_circle_outline,
        color: const Color(0xFF388E3C), // Dark Green
        destination: const AttendanceManagementScreen(),
      ),
      _DashboardCardData(
        title: 'Enter Grades',
        icon: Icons.grade,
        color: const Color(0xFFE64A19), // Dark Orange
        destination: const GradeEntryScreen(),
      ),
      _DashboardCardData(
        title: 'Post Announcement',
        icon: Icons.campaign_outlined,
        color: const Color(0xFFFBC02D), // Amber
        destination: const TeacherAnnouncementScreen(),
      ),
      _DashboardCardData(
        title: 'My Profile',
        icon: Icons.person_outline,
        color: const Color(0xFF1976D2), // Medium Blue
        destination: const TeacherProfileScreen(), 
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        backgroundColor: kTeacherPrimaryColor,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Premium Welcome Header Section ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 16, bottom: 30, left: 16, right: 16),
              decoration: const BoxDecoration(
                color: kTeacherPrimaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Back,',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: kTeacherAccentColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    currentUser?.name ?? 'Teacher',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Quick Navigation Grid Title ---
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
            
                  // --- Quick Navigation Grid ---
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 1.1, // Adjusted for better fit
                    ),
                    itemCount: navCards.length,
                    itemBuilder: (context, index) {
                      return _DashboardCard(
                        data: navCards[index],
                      );
                    },
                  ),
            
                  const SizedBox(height: 30),
                  
                  // --- Assigned Classes and Subjects Section ---
                  Text(
                    'My Assignments',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
            
                  // Assigned Classes List
                  _AssignmentSection(
                    title: 'Assigned Classes',
                    data: teacherProvider.assignedClasses.map((c) => c.name).toList(),
                    isLoading: teacherProvider.isLoading,
                    color: kTeacherAccentColor,
                  ),
                  const SizedBox(height: 15),
            
                  // Assigned Subjects List
                  _AssignmentSection(
                    title: 'Taught Subjects',
                    data: teacherProvider.assignedSubjects.map((s) => s.name).toList(),
                    isLoading: teacherProvider.isLoading,
                    color: kTeacherAccentColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Helper Models and Widgets ---

class _DashboardCardData {
  final String title;
  final IconData icon;
  final Color color;
  final Widget destination;

  _DashboardCardData({
    required this.title,
    required this.icon,
    required this.color,
    required this.destination,
  });
}

class _DashboardCard extends StatelessWidget {
  final _DashboardCardData data;

  const _DashboardCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8, // Increased elevation for a 'lifted' premium look
      shadowColor: data.color.withOpacity(0.3), // Color-themed shadow
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => data.destination,
          ));
        },
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            // Optional: Subtle light background to fill the card
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  data.icon,
                  size: 40,
                  color: data.color,
                ),
                const SizedBox(height: 15),
                Text(
                  data.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, // Make text bolder
                        color: Colors.black87,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssignmentSection extends StatelessWidget {
  final String title;
  final List<String> data;
  final bool isLoading;
  final Color color;

  const _AssignmentSection({
    required this.title,
    required this.data,
    required this.isLoading,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4, // Slightly elevated
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kTeacherPrimaryColor, // Use primary color for section title
                  ),
            ),
            const Divider(height: 20),
            isLoading
                ? const Center(child: LinearProgressIndicator())
                : data.isEmpty
                    ? Text('No $title assigned yet.', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: data.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Icon(Icons.bookmark, size: 18, color: color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item, 
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        )).toList(),
                      ),
          ],
        ),
      ),
    );
  }
}