// lib/features/student/presentation/pages/attendance_viewer_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
// Note: Ensure StudentProvider now contains the AttendanceRecord model and data fetching logic
import 'package:school_management_app/features/student/provider/student_provider.dart'; 

// --- Theme Colors ---
const Color kAttendancePrimaryColor = Color(0xFF4DB6AC); // Matching Student Theme
const Color kAttendanceAbsentColor = Color(0xFFF44336); // Red
const Color kAttendancePresentColor = Color(0xFF4CAF50); // Green
const Color kAttendanceLateColor = Color(0xFFFFC107); // Amber (Yellow)

class AttendanceViewerScreen extends StatefulWidget {
  const AttendanceViewerScreen({super.key});

  @override
  State<AttendanceViewerScreen> createState() => _AttendanceViewerScreenState();
}

class _AttendanceViewerScreenState extends State<AttendanceViewerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ⭐ Initial Data Fetch (Now correctly calls the defined method)
      Provider.of<StudentProvider>(context, listen: false).fetchStudentAttendance();
    });
  }

  // Helper function to get color based on status
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return kAttendancePresentColor;
      case 'absent':
        return kAttendanceAbsentColor;
      case 'late':
        return kAttendanceLateColor;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance Report'),
        backgroundColor: kAttendancePrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          // 1. Loading State
          // Fix: Check if it's loading OR if we're in the process of fetching the first time
          if (studentProvider.isLoading && studentProvider.studentAttendanceRecords.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: kAttendancePrimaryColor),
            );
          }

          // 2. Empty/No Data State (Matching your requested interface style)
          if (studentProvider.studentAttendanceRecords.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.access_time, // Clock icon
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No attendance records found yet.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      // Re-fetch data
                      studentProvider.fetchStudentAttendance();
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Refresh'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kAttendancePrimaryColor,
                      side: const BorderSide(color: kAttendancePrimaryColor),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            );
          }

          // 3. Data Loaded State (List View)
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: studentProvider.studentAttendanceRecords.length,
            itemBuilder: (context, index) {
              // ⭐ Fix: Use the AttendanceRecord model directly
              final record = studentProvider.studentAttendanceRecords[index]; 
              
              final status = record.status;
              final dateString = record.date;
              final subjectName = record.subject;

              DateTime? date;
              try {
                date = DateTime.parse(dateString);
              } catch (e) {
                date = null;
              }
              
              final displayDate = date != null ? DateFormat.yMMMd().format(date) : dateString;
              final statusColor = _getStatusColor(status);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: statusColor.withOpacity(0.5), width: 1),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: statusColor,
                    child: Text(
                      status.isNotEmpty ? status[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    subjectName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    'Date: $displayDate',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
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