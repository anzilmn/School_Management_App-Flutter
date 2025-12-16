import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/timetable_entry_model.dart'; 
import 'package:school_management_app/features/student/provider/student_provider.dart';

// --- Custom Colors for Premium Design ---
const Color kStudentPrimaryColor = Color(0xFF3F51B5); // Indigo 500 - Deep, professional
const Color kStudentAccentColor = Color(0xFFC5CAE9); // Indigo 100 - Light accent for backgrounds
const Color kSubjectTextColor = Color(0xFF1A237E); // Deep Indigo 900
const Color kTimeTextColor = Color(0xFF757575); // Grey 600

class TimetableViewerScreen extends StatefulWidget {
  const TimetableViewerScreen({super.key});

  @override
  State<TimetableViewerScreen> createState() => _TimetableViewerScreenState();
}

class _TimetableViewerScreenState extends State<TimetableViewerScreen> {
  // Define the order of days for sorting and display
  final List<String> _days = const [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    // Load the timetable when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchTimetable();
    });
  }

  // Helper function to group the flat list by day
  Map<String, List<TimetableEntry>> _groupTimetable(List<TimetableEntry> entries) {
    final Map<String, List<TimetableEntry>> grouped = {};
    for (var entry in entries) {
      grouped.putIfAbsent(entry.dayOfWeek, () => []).add(entry);
    }
    // Sort periods within each day
    grouped.forEach((key, value) {
      value.sort((a, b) => a.periodStart.compareTo(b.periodStart));
    });
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background for contrast
      appBar: AppBar(
        title: const Text('My Class Timetable'),
        backgroundColor: kStudentPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Consumer<StudentProvider>(
        builder: (context, studentProvider, child) {
          if (studentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kStudentPrimaryColor));
          }

          final rawTimetable = studentProvider.timetable; 
          final groupedTimetable = _groupTimetable(rawTimetable);
          final displayDays = _days.where((day) => groupedTimetable.containsKey(day)).toList();

          if (groupedTimetable.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 70, color: Colors.grey[400]),
                  const SizedBox(height: 15),
                  Text(
                    studentProvider.studentClassId == null 
                      ? 'Error: Could not determine your class ID. Please contact support.' 
                      : 'No timetable found for your class.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: kTimeTextColor),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: studentProvider.fetchTimetable,
                    icon: const Icon(Icons.refresh, color: kStudentPrimaryColor),
                    label: const Text('Refresh', style: TextStyle(color: kStudentPrimaryColor)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kStudentPrimaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  )
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8.0, left: 16.0, right: 16.0, bottom: 16.0),
            itemCount: displayDays.length,
            itemBuilder: (context, index) {
              final day = displayDays[index];
              final entries = groupedTimetable[day]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Day Header
                  Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 20.0, bottom: 12.0),
                    child: Row(
                        children: [
                            const Icon(Icons.date_range, color: kStudentPrimaryColor, size: 24),
                            const SizedBox(width: 8),
                            Text(
                                day,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    color: kStudentPrimaryColor, 
                                    fontWeight: FontWeight.w800,
                                ),
                            ),
                        ],
                    ),
                  ),
                  
                  // Timetable Entries for the day
                  ...entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kStudentAccentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                entry.periodStart,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kSubjectTextColor),
                              ),
                              Text(
                                'to ${entry.periodEnd}',
                                style: const TextStyle(fontSize: 10, color: kSubjectTextColor),
                              ),
                            ],
                          ),
                        ),
                        title: Text(
                          entry.subjectName, 
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: kSubjectTextColor), 
                        ), 
                        subtitle: Text(
                          'Teacher: ${entry.teacherName}',
                          style: const TextStyle(fontStyle: FontStyle.italic, color: kTimeTextColor),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 24, color: kTimeTextColor),
                      ),
                    ),
                  )).toList(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}