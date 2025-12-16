import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';
import 'package:school_management_app/core/models/timetable_display_model.dart';
import 'package:school_management_app/features/admin/presentation/pages/add_edit_timetable_entry_screen.dart';

// --- Custom Colors (Defined locally for styling consistency) ---
const Color kAdminPrimary = Color(0xFF00796B); // Dark Teal
const Color kAdminAccent = Color(0xFFB2DFDB); // Light Teal
const Color kAdminBackground = Color(0xFFF5F5F5); // Grey 100
const Color kTimetableCard = Color(0xFFFFFFFF); // White
const Color kTimetableDayTag = Color(0xFF4DB6AC); // Medium Teal

class TimetableManagerScreen extends StatefulWidget {
  const TimetableManagerScreen({super.key});

  @override
  State<TimetableManagerScreen> createState() => _TimetableManagerScreenState();
}

class _TimetableManagerScreenState extends State<TimetableManagerScreen> {
  
  int _getDayOrder(String day) {
    const order = {
      'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4, 
      'Friday': 5, 'Saturday': 6, 'Sunday': 7,
    };
    return order[day] ?? 99;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchAllTimetableEntries();
    });
  }

  // ⭐ UPDATED: Delete Confirmation Dialog with Premium Style
  void _confirmDelete(BuildContext context, TimetableDisplayModel entry, AdminProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Confirm Deletion', style: TextStyle(fontWeight: FontWeight.bold, color: kAdminPrimary)),
        content: Text('Are you sure you want to delete the period for ${entry.subjectName} in ${entry.className} on ${entry.dayOfWeek}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: kAdminPrimary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              bool success = await provider.deleteTimetableEntry(entry.id);
              // Premium SnackBar style
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Entry deleted successfully!' : 'Failed to delete entry.'),
                  backgroundColor: success ? kAdminPrimary : Colors.red,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    // Grouping logic (retained)
    final Map<String, List<TimetableDisplayModel>> groupedTimetable = {};
    for (var entry in adminProvider.allTimetableEntries) {
      // NOTE: We group by className, but if a class is deleted, its entry's className will be null/empty
      // The LEFT JOIN fix ensures we still get the data. We should handle the missing name.
      final displayClassName = entry.className ?? 'Unassigned Class'; 
      groupedTimetable.putIfAbsent(displayClassName, () => []).add(entry);
    }
    final classNames = groupedTimetable.keys.toList()..sort();

    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: const Text('Manage Timetable', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: kAdminPrimary, // Dark Teal
        elevation: 4,
      ),
      backgroundColor: kAdminBackground, // Light Grey Background

      // ⭐ PREMIUM FLOATING ACTION BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddEditTimetableEntryScreen(), // Pass no model for ADD mode
            ),
          ).then((_) {
            // Refresh data after adding/editing/deleting
            adminProvider.fetchAllTimetableEntries();
          });
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Entry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kAdminPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      
      body: adminProvider.isLoadingTimetable
          ? const Center(child: CircularProgressIndicator(color: kAdminPrimary))
          : groupedTimetable.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_month, size: 80, color: Colors.grey.shade400),
                    const SizedBox(height: 15),
                    const Text(
                      'No timetable entries created yet.', 
                      style: TextStyle(fontSize: 18, color: Colors.grey)
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: classNames.length,
                itemBuilder: (context, index) {
                  final className = classNames[index];
                  final classEntries = groupedTimetable[className]!;
                  
                  classEntries.sort((a, b) {
                    final dayComparison = _getDayOrder(a.dayOfWeek).compareTo(_getDayOrder(b.dayOfWeek));
                    if (dayComparison != 0) return dayComparison;
                    return a.periodStart.compareTo(b.periodStart);
                  });

                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    color: kTimetableCard,
                    child: ExpansionTile(
                      iconColor: kAdminPrimary,
                      collapsedIconColor: kAdminPrimary,
                      title: Text(
                        'Class: $className', 
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: kAdminPrimary)
                      ),
                      initiallyExpanded: index == 0,
                      children: classEntries.map((entry) {
                        // Handle potential null/empty values from LEFT JOIN (if related records were deleted)
                        final subjectDisplayName = entry.subjectName?.isNotEmpty == true ? entry.subjectName! : 'N/A (Deleted Subject)';
                        final teacherDisplayName = entry.teacherName?.isNotEmpty == true ? entry.teacherName! : 'N/A (Deleted Teacher)';

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          child: Container(
                            decoration: BoxDecoration(
                              color: kAdminAccent.withOpacity(0.2), // Very light teal background for list tile
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: kTimetableDayTag,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  entry.dayOfWeek.substring(0, 3).toUpperCase(), 
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                              title: Text(
                                subjectDisplayName, // Use display name
                                style: const TextStyle(fontWeight: FontWeight.w600, color: kAdminPrimary),
                              ),
                              subtitle: Text(
                                '${entry.periodStart} - ${entry.periodEnd} | Teacher: $teacherDisplayName', // Use display name
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              ),
                              // ⭐ EDIT AND DELETE BUTTONS 
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20, color: Colors.blueAccent), // Brighter Blue for Edit
                                    onPressed: () {
                                      // ⭐ KEY CHANGE: Navigate to the edit screen, PASSING the current 'entry' model
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AddEditTimetableEntryScreen(entry: entry),
                                        ),
                                      ).then((_) {
                                        // Refresh data after returning from edit screen
                                        adminProvider.fetchAllTimetableEntries();
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                    onPressed: () => _confirmDelete(context, entry, adminProvider),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
    );
  }
}