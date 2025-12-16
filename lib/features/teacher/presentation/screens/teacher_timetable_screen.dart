import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/timetable_display_model.dart';
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart';

// --- Custom Colors for Premium Design ---
const Color kTimetablePrimaryColor = Color(0xFF1E88E5); // Blue 600 - Deep, professional blue
const Color kTimetableAccentColor = Color(0xFF64B5F6); // Light Blue 300
const Color kTimetableCardColor = Colors.white; 
const Color kTimetableDividerColor = Color(0xFFE0E0E0); // Grey 300

class TeacherTimetableScreen extends StatefulWidget {
  const TeacherTimetableScreen({super.key});

  @override
  State<TeacherTimetableScreen> createState() => _TeacherTimetableScreenState();
}

class _TeacherTimetableScreenState extends State<TeacherTimetableScreen> {
  // Define the order of days for sorting and display
  final List<String> _days = const [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    // Fetch the timetable data when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TeacherProvider>(context, listen: false).fetchTeacherTimetable();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Very light background for contrast
      appBar: AppBar(
        title: const Text('My Timetable'),
        backgroundColor: kTimetablePrimaryColor, // Premium Primary Color
        foregroundColor: kTimetableCardColor, // White text
        elevation: 4,
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: kTimetablePrimaryColor));
          }

          final timetable = provider.teacherTimetable;

          if (timetable.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 70, color: Colors.grey[400]),
                  const SizedBox(height: 15),
                  const Text(
                    'No timetable entries found for you.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: provider.fetchTeacherTimetable,
                    icon: const Icon(Icons.refresh, color: kTimetablePrimaryColor),
                    label: const Text('Refresh', style: TextStyle(color: kTimetablePrimaryColor)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kTimetablePrimaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  )
                ],
              ),
            );
          }

          // Group entries by day
          final Map<String, List<TimetableDisplayModel>> groupedTimetable = {};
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
              
              return Card(
                color: kTimetableCardColor,
                elevation: 6, // Slightly higher elevation
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // Rounded corners
                ),
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ExpansionTile(
                  leading: Icon(Icons.calendar_today, color: kTimetablePrimaryColor.withOpacity(0.8)),
                  title: Text(
                    day,
                    style: const TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.bold, 
                      color: kTimetablePrimaryColor
                    ),
                  ),
                  initiallyExpanded: index == 0, // Expand the first day by default
                  children: entries.map((entry) {
                    // Determine if this period is happening *now* (Logic for this is complex and absent, using a simple highlight)
                    final isCurrentPeriod = false; 

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: isCurrentPeriod ? kTimetableAccentColor.withOpacity(0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            leading: const Icon(Icons.access_time_filled, color: kTimetableAccentColor),
                            title: Text(
                              '${entry.subjectName} (${entry.className})',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            subtitle: Text(
                              'Time: ${entry.periodStart} - ${entry.periodEnd}',
                              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey[600]),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: kTimetablePrimaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                entry.className,
                                style: const TextStyle(color: kTimetablePrimaryColor, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          // Add a stylish divider between entries
                          if (entries.last != entry)
                            const Divider(height: 1, indent: 20, endIndent: 20, color: kTimetableDividerColor),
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