import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';

// Import necessary Admin and Viewer screens
import 'package:school_management_app/features/admin/presentation/pages/manage_users_screen.dart'; 
import 'package:school_management_app/features/admin/presentation/pages/announcement_post_screen.dart';
import 'package:school_management_app/features/student/presentation/pages/announcements_viewer_screen.dart'; 
import 'package:school_management_app/features/admin/presentation/pages/class_subject_management_screen.dart'; 
import 'package:school_management_app/features/admin/presentation/pages/timetable_manager_screen.dart'; 


// --- Custom Color Palette for Premium Look ---
const Color kPrimaryBlueGrey = Color(0xFF455A64); // Dark Blue Grey for App Bar/Primary
const Color kAccentTeal = Color(0xFF00BFA5); // Teal for accents
const Color kCardShadow = Color(0xFFE0E0E0); // Light shadow for depth
const Color kTitleColor = Color(0xFF263238); // Very Dark Blue Grey for text

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  /// Helper function for building a consistent, feature-rich navigation card.
  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      // Enhanced Card Styling
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      shadowColor: kCardShadow,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
          child: ListTile(
            // Icon with a subtle circular background
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: color),
            ),
            // Title with improved typography
            title: Text(
              title, 
              style: const TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 16, 
                color: kTitleColor
              ),
            ),
            // Subtitle styling
            subtitle: Text(
              subtitle,
              style: TextStyle(color: kTitleColor.withOpacity(0.6)),
            ),
            // Trailing icon
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: kPrimaryBlueGrey),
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
        content: Text('Administrator successfully logged out!'),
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
        
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kPrimaryBlueGrey, // Dark Blue Grey
        elevation: 10,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context, authProvider), // ⭐ UPDATED HERE
            tooltip: 'Logout',
          ),
        ],
      ),
      
      body: SingleChildScrollView(
        // Added padding for better layout
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Header/Welcome Section ---
            Center(
              child: Column(
                children: [
                  Icon(Icons.verified_user, size: 70, color: kAccentTeal), // Accent color for icon
                  const SizedBox(height: 10),
                  Text(
                    'Welcome, Admin User: ${authProvider.currentUser?.name ?? 'Admin'}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kTitleColor), // Heavier font
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Manage your school system effortlessly.',
                    style: TextStyle(fontSize: 16, color: kTitleColor.withOpacity(0.7)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // --- Management Features Section Header ---
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                'System Management Tools', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kPrimaryBlueGrey),
              ),
            ),

            // 1. Manage Users
            _buildFeatureCard(
              icon: Icons.people_alt,
              title: 'Manage Users',
              subtitle: 'Create, view, and edit staff and student accounts.',
              color: Colors.blue.shade600,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ManageUsersScreen()), 
                );
              },
            ),
            
            // 2. Manage Classes and Subjects
            _buildFeatureCard(
              icon: Icons.class_,
              title: 'Classes & Subjects',
              subtitle: 'Define classes, subjects, and manage curriculum assignments.',
              color: Colors.green.shade600,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ClassSubjectManagementScreen()),
                );
              },
            ),

            // 3. Manage Timetable (NEW)
            _buildFeatureCard(
              icon: Icons.schedule,
              title: 'Manage Timetable',
              subtitle: 'Set, update, and publish class schedules for all grades.',
              color: Colors.orange.shade800,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const TimetableManagerScreen()),
                );
              },
            ),
            
            const SizedBox(height: 30),

            // --- Communication Section Header ---
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                'Communication and Reporting', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kPrimaryBlueGrey),
              ),
            ),

            // 4. Post Announcement
            _buildFeatureCard(
              icon: Icons.campaign,
              title: 'Post Urgent Announcement',
              subtitle: 'Broadcast high-priority messages to all application users.',
              color: Colors.red.shade700,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AnnouncementPostScreen()),
                );
              },
            ),
            
            // 5. View Announcements
            _buildFeatureCard(
              icon: Icons.message,
              title: 'Review Announcements History',
              subtitle: 'View the history of all past broadcast messages.',
              color: kPrimaryBlueGrey,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const AnnouncementsViewerScreen()),
                );
              },
            ),
            
            const SizedBox(height: 30), 
          ],
        ),
      ),
    );
  }
}