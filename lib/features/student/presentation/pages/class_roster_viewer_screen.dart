import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/student/provider/student_provider.dart';

// --- Custom Colors for Consistency ---
const Color kStudentDashboardPrimary = Color(0xFF4DB6AC); // Teal 400
const Color kStudentDashboardAccent = Color(0xFFE0F2F1); // Teal 50 - Light background
const Color kDashboardTextColor = Color(0xFF004D40); // Dark Teal
const Color kRosterPrimary = Color(0xFF3F51B5); // Indigo 500 (Used in original file)
const Color kRosterAccent = Color(0xFFE8EAF6); // Indigo 50

class ClassRosterViewerScreen extends StatefulWidget {
  const ClassRosterViewerScreen({super.key});

  @override
  State<ClassRosterViewerScreen> createState() => _ClassRosterViewerScreenState();
}

class _ClassRosterViewerScreenState extends State<ClassRosterViewerScreen> {
  @override
  void initState() {
    super.initState();
    // Start fetching the roster data immediately when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchClassRoster();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('Class Roster', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: kStudentDashboardPrimary, // Use Teal for consistent app bar
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      backgroundColor: kStudentDashboardAccent, // Light background
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          final classId = studentProvider.studentClassId;
          // ⭐ NEW: Fetch the class name
          final className = studentProvider.studentClassName ?? 'Unknown Class';
          final roster = studentProvider.classRoster;
          
          if (studentProvider.isLoading && roster.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: kRosterPrimary));
          }

          if (classId == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  'Error: Could not determine your class ID.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.redAccent),
                ),
              ),
            );
          }

          if (roster.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_alt, size: 80, color: kStudentDashboardPrimary.withOpacity(0.7)),
                    const SizedBox(height: 15),
                    Text(
                      'No students found in $className (Class ID: $classId).',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, color: kDashboardTextColor),
                    ),
                  ],
                ),
              ),
            );
          }

          // Successful data display
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Class Header Information - ENHANCED with Class Name
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                margin: const EdgeInsets.only(bottom: 10.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: kRosterAccent, width: 2)),
                ),
                width: double.infinity,
                child: Row(
                  children: [
                    Icon(Icons.class_, color: kRosterPrimary, size: 28),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // ⭐ Display the Class Name prominently
                          className,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kRosterPrimary),
                        ),
                        Text(
                          'Class Roster | $classId (${roster.length} Students)',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // List of Students
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                  itemCount: roster.length,
                  itemBuilder: (context, index) {
                    final student = roster[index];
                    // Highlight the logged-in user if their ID matches
                    final isCurrentUser = student.id == studentProvider.studentId;
                    
                    return Card(
                      // Enhanced Card style
                      elevation: isCurrentUser ? 8 : 4,
                      color: isCurrentUser ? kRosterAccent : Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: isCurrentUser 
                          ? const BorderSide(color: kRosterPrimary, width: 2) 
                          : BorderSide(color: Colors.grey.shade100, width: 1)
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                        // Leading: Student Number
                        leading: CircleAvatar(
                          radius: 20,
                          backgroundColor: isCurrentUser ? kRosterPrimary : kStudentDashboardPrimary.withOpacity(0.8),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        
                        // Title: Student Name
                        title: Text(
                          student.name,
                          style: TextStyle(
                            fontWeight: isCurrentUser ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 17,
                            color: kDashboardTextColor,
                          ),
                        ),

                        // Subtitle (Added Student ID for utility)
                        subtitle: Text(
                          'ID: ${student.id}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                        
                        // Trailing: Highlight/ID
                        trailing: isCurrentUser
                            ? const Chip(
                                label: Text('You', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                backgroundColor: kRosterPrimary,
                                )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}