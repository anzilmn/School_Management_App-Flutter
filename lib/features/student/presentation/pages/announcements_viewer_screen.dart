import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/student/provider/student_provider.dart';

// --- Custom Colors for Consistency ---
const Color kStudentDashboardPrimary = Color(0xFF4DB6AC); // Teal 400
const Color kStudentDashboardAccent = Color(0xFFE0F2F1); // Teal 50 - Light background
const Color kDashboardTextColor = Color(0xFF004D40); // Dark Teal
const Color kAnnouncementPrimary = Color(0xFF607D8B); // Blue Grey 500
const Color kAnnouncementAccent = Color(0xFFCFD8DC); // Blue Grey 100

class AnnouncementsViewerScreen extends StatefulWidget {
  const AnnouncementsViewerScreen({super.key});

  @override
  State<AnnouncementsViewerScreen> createState() => _AnnouncementsViewerScreenState();
}

class _AnnouncementsViewerScreenState extends State<AnnouncementsViewerScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch announcements regardless of user role
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('School Announcements', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: kStudentDashboardPrimary, // Consistent App Bar color
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      backgroundColor: kStudentDashboardAccent, // Light background for contrast
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          if (studentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kAnnouncementPrimary));
          }

          final announcements = studentProvider.announcements;

          if (announcements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.campaign, size: 80, color: kAnnouncementPrimary.withOpacity(0.6)),
                  const SizedBox(height: 15),
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'No important announcements have been posted yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: kDashboardTextColor),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: announcements.length,
            itemBuilder: (context, index) {
              final ann = announcements[index];
              
              // Determine an icon based on the sender role (basic logic assumption)
              final senderIcon = ann.senderRole.toLowerCase().contains('admin') 
                ? Icons.account_balance 
                : Icons.person_pin;
              
              return Card(
                // --- Premium Card Styling ---
                elevation: 6, // Higher elevation
                margin: const EdgeInsets.only(bottom: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Title Section ---
                      Row(
                        children: [
                          Icon(Icons.notifications_active, color: kAnnouncementPrimary, size: 24),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ann.title,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: kDashboardTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // --- Content ---
                      Text(
                        ann.content,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 15),
                      
                      Divider(color: kAnnouncementAccent, thickness: 1.5),
                      
                      // --- Footer ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(senderIcon, size: 16, color: kAnnouncementPrimary),
                              const SizedBox(width: 5),
                              Text(
                                ann.senderRole.toUpperCase(),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kAnnouncementPrimary),
                              ),
                            ],
                          ),
                          Text(
                            ann.date, 
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}