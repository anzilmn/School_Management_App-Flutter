import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/timetable_entry_model.dart'; 
import 'package:school_management_app/features/student/provider/student_provider.dart';

// --- Custom Colors for Premium Design ---
const Color kStudentPrimaryColor = Color(0xFF42A5F5); // Blue 400 - Inviting Blue
const Color kStudentAccentColor = Color(0xFF64B5F6); // Light Blue 300
const Color kCardColor = Colors.white; 
const Color kDividerColor = Color(0xFFE0E0E0); // Grey 300
const Color kTimeColor = Color(0xFF9E9E9E); // Grey 500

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
    // Fetch the timetable data when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Calls the correct method name: fetchTimetable()
      Provider.of<StudentProvider>(context, listen: false).fetchTimetable();
    });
  }

  // Helper function to check if a period is currently active (simplified placeholder logic)
  bool _isCurrentPeriod(String startTime, String endTime) {
    // NOTE: Implementing accurate time check requires robust date/time parsing. 
    // This is a placeholder that always returns false to avoid changing logic.
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: const Text('My Class Timetable'),
        backgroundColor: kStudentPrimaryColor, // Premium Primary Color
        foregroundColor: kCardColor, // White text
        elevation: 4,
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kStudentPrimaryColor));
          }

          // Uses the correct getter name: timetable
          final timetable = provider.timetable;

          if (timetable.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 70, color: Colors.grey[400]),
                  const SizedBox(height: 15),
                  const Text(
                    'No timetable entries found for your class.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    // Calls the correct method name: fetchTimetable()
                    onPressed: provider.fetchTimetable,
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

          // Group entries by day
          final Map<String, List<TimetableEntry>> groupedTimetable = {};
          for (var entry in timetable) {
            groupedTimetable.putIfAbsent(entry.dayOfWeek, () => []).add(entry);
          }
          
          // Sort the days based on the predefined list (_days)
          final sortedDays = _days.where((day) => groupedTimetable.containsKey(day)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: sortedDays.length,
            itemBuilder: (context, index) {
              final day = sortedDays[index];
              final entries = groupedTimetable[day]!;
              
              // Sort entries by period start time
              entries.sort((a, b) => a.periodStart.compareTo(b.periodStart));
              
              return Card(
                color: kCardColor,
                elevation: 6, // Slightly higher elevation
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // Rounded corners
                ),
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ExpansionTile(
                  leading: Icon(Icons.event_note, color: kStudentPrimaryColor),
                  title: Text(
                    day,
                    style: const TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.bold, 
                      color: kStudentPrimaryColor
                    ),
                  ),
                  initiallyExpanded: index == 0, // Expand the first day by default
                  children: entries.map((entry) {
                    final isCurrent = _isCurrentPeriod(entry.periodStart, entry.periodEnd);
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: isCurrent ? kStudentAccentColor.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isCurrent ? Border.all(color: kStudentAccentColor, width: 1.5) : null,
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            leading: const Icon(Icons.subject, color: kStudentPrimaryColor),
                            title: Text(
                              entry.subjectName, 
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                            ),
                            subtitle: Row(
                              children: [
                                const Icon(Icons.access_time, size: 14, color: kTimeColor),
                                const SizedBox(width: 4),
                                Text(
                                  '${entry.periodStart} - ${entry.periodEnd}',
                                  style: const TextStyle(fontStyle: FontStyle.italic, color: kTimeColor),
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: kStudentPrimaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                entry.teacherName, 
                                style: const TextStyle(color: kStudentPrimaryColor, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                          ),
                          // Add a stylish divider between entries
                          if (entries.last != entry)
                            const Divider(height: 1, indent: 20, endIndent: 20, color: kDividerColor),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}