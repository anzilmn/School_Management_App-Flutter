import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import 'package:school_management_app/core/models/class_model.dart'; 
import 'package:school_management_app/core/models/subject_model.dart'; // Import SubjectModel
import 'package:school_management_app/features/teacher/provider/teacher_provider.dart';

// Note: We need a model for StudentAttendance structure, usually defined near ClassModel or StudentModel
// For this example, we assume it exists and define color constants here.

// --- Custom Colors for Premium Design ---
const Color kAttendancePrimaryColor = Color(0xFF00796B); // Dark Teal
const Color kAttendanceAccentColor = Color(0xFF80CBC4); // Light Teal/Mint
const Color kAttendancePresentColor = Color(0xFF4CAF50); // Green
const Color kAttendanceAbsentColor = Color(0xFFF44336); // Red
const Color kAttendanceLateColor = Color(0xFFFFC107); // Amber

// Helper function to get status color
Color _getStatusColor(String status) {
  switch (status) {
    case 'Present':
      return kAttendancePresentColor;
    case 'Absent':
      return kAttendanceAbsentColor;
    case 'Late':
      return kAttendanceLateColor;
    default:
      return Colors.grey;
  }
}

// --- Screen ---
class AttendanceManagementScreen extends StatefulWidget {
  const AttendanceManagementScreen({super.key});

  @override
  State<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState extends State<AttendanceManagementScreen> {
  ClassModel? _selectedClass;
  SubjectModel? _selectedSubject; // ⭐ NEW STATE FOR SUBJECT
  
  // Flag to manage the initial load of students
  bool _hasFetchedStudents = false;
  
  // Date state will be managed by the Provider, but we use this to display/select
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TeacherProvider>(context, listen: false);
      
      // ⭐ 1. Initialize Provider's date
      provider.setAttendanceDate(_selectedDate); 

      if (provider.assignedClasses.isNotEmpty && provider.assignedSubjects.isNotEmpty) {
        _selectedClass = provider.assignedClasses.first;
        _selectedSubject = provider.assignedSubjects.first; // ⭐ INITIALIZE SUBJECT
        
        // ⭐ 2. Fetch and load existing attendance immediately (NOW WITH SUBJECT ID)
        _fetchAttendance(
            _selectedClass!.id, 
            provider.currentDate,
            _selectedSubject!.id, 
        );
      }
    });
  }

  // Helper function to fetch students AND populate existing attendance
  // ⭐ UPDATED SIGNATURE: Must accept subjectId
  void _fetchAttendance(int classId, String date, int subjectId) {
    Provider.of<TeacherProvider>(context, listen: false)
        .fetchAttendanceForClassAndDate(
          classId, 
          date, 
          subjectId: subjectId, // ⭐ PASS THE REQUIRED ARGUMENT
        );
    _hasFetchedStudents = true;
  }

  // Date picker function (UNCHANGED logic, but new fetch call is dependent on subject)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      // Apply custom theme to Date Picker
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: kAttendancePrimaryColor, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: kAttendancePrimaryColor, // Calendar text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: kAttendancePrimaryColor, // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      final provider = Provider.of<TeacherProvider>(context, listen: false);

      setState(() {
        _selectedDate = picked;
      });
      
      // ⭐ 1. Update Provider's date state
      provider.setAttendanceDate(picked); 
      
      // ⭐ 2. Fetch attendance for the new date (NOW WITH SUBJECT ID)
      if (_selectedClass != null && _selectedSubject != null) {
          _fetchAttendance(_selectedClass!.id, provider.currentDate, _selectedSubject!.id);
      }
    }
  }

  Future<void> _saveAttendance() async {
    if (_selectedClass == null || _selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a class and subject first.')),
      );
      return;
    }

    final provider = Provider.of<TeacherProvider>(context, listen: false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saving attendance...')),
    );

    // ⭐ FIX: Pass the required subjectId to saveAttendance
    final success = await provider.saveAttendance(subjectId: _selectedSubject!.id);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Attendance for ${DateFormat.yMd().format(_selectedDate)} saved successfully!')),
        );
        // ⭐ Re-fetch attendance after saving to refresh the list (NOW WITH SUBJECT ID)
        _fetchAttendance(_selectedClass!.id, provider.currentDate, _selectedSubject!.id);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saving attendance.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: const Text('Take Attendance'),
        backgroundColor: kAttendancePrimaryColor, // Premium Primary Color
        foregroundColor: Colors.white, // White title text
        elevation: 5,
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, teacherProvider, child) {
          // Set initial class/subject if not already set (Failsafe)
          if (_selectedClass == null && teacherProvider.assignedClasses.isNotEmpty) {
            _selectedClass = teacherProvider.assignedClasses.first;
          }
          if (_selectedSubject == null && teacherProvider.assignedSubjects.isNotEmpty) {
            _selectedSubject = teacherProvider.assignedSubjects.first;
          }

          if (_selectedClass != null && _selectedSubject != null && !_hasFetchedStudents) {
            // ⭐ Failsafe fetch for initial load (NOW WITH SUBJECT ID)
            _fetchAttendance(_selectedClass!.id, teacherProvider.currentDate, _selectedSubject!.id);
          }

          // If the students list is being populated (including fetching existing attendance)
          if (teacherProvider.isLoading && teacherProvider.currentClassStudents.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: kAttendancePrimaryColor));
          }

          return Column(
            children: [
              // --- Header/Control Panel inside a Card ---
              Card(
                margin: const EdgeInsets.all(16.0),
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Class Selector
                          Expanded(
                            child: DropdownButtonFormField<ClassModel>(
                              decoration: InputDecoration(
                                labelText: 'Select Class',
                                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                                prefixIcon: const Icon(Icons.class_, color: kAttendancePrimaryColor),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: kAttendancePrimaryColor, width: 2),
                                  borderRadius: BorderRadius.all(Radius.circular(10)),
                                ),
                              ),
                              value: _selectedClass,
                              items: teacherProvider.assignedClasses.map((ClassModel classModel) {
                                return DropdownMenuItem<ClassModel>(
                                  value: classModel,
                                  child: Text(classModel.name),
                                );
                              }).toList(),
                              onChanged: (ClassModel? newClass) {
                                if (newClass != null && _selectedSubject != null) {
                                  setState(() {
                                    _selectedClass = newClass;
                                  });
                                  // ⭐ Load existing attendance for the new class (NOW WITH SUBJECT ID)
                                  _fetchAttendance(newClass.id, teacherProvider.currentDate, _selectedSubject!.id);
                                } else {
                                  setState(() { _selectedClass = newClass; });
                                }
                              },
                              // Only show error if selection is required and classes are available
                              validator: (value) => teacherProvider.assignedClasses.isNotEmpty && value == null ? 'Select a class' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          
                          // Date Picker
                          OutlinedButton.icon(
                            onPressed: () => _selectDate(context),
                            icon: const Icon(Icons.calendar_today, size: 18, color: kAttendancePrimaryColor),
                            label: Text(
                              DateFormat.yMMMd().format(_selectedDate),
                              style: const TextStyle(color: kAttendancePrimaryColor, fontWeight: FontWeight.bold),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: kAttendancePrimaryColor, width: 2),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      
                      // ⭐ NEW: Subject Selector
                      DropdownButtonFormField<SubjectModel>(
                        decoration: InputDecoration(
                          labelText: 'Select Subject',
                          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                          prefixIcon: const Icon(Icons.menu_book, color: kAttendancePrimaryColor),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: kAttendancePrimaryColor, width: 2),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                        ),
                        value: _selectedSubject,
                        items: teacherProvider.assignedSubjects.map((SubjectModel subjectModel) {
                          return DropdownMenuItem<SubjectModel>(
                            value: subjectModel,
                            child: Text(subjectModel.name),
                          );
                        }).toList(),
                        onChanged: (SubjectModel? newSubject) {
                          if (newSubject != null && _selectedClass != null) {
                            setState(() {
                              _selectedSubject = newSubject;
                            });
                            // ⭐ Load existing attendance for the new subject
                            _fetchAttendance(_selectedClass!.id, teacherProvider.currentDate, newSubject.id);
                          } else {
                             setState(() { _selectedSubject = newSubject; });
                          }
                        },
                        // Only show error if selection is required and subjects are available
                        validator: (value) => teacherProvider.assignedSubjects.isNotEmpty && value == null ? 'Select a subject' : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              // --- Student Attendance List ---
              teacherProvider.isLoading 
                  ? const Expanded(child: Center(child: CircularProgressIndicator(color: kAttendancePrimaryColor)))
                  : teacherProvider.currentClassStudents.isEmpty && _selectedClass != null
                      ? const Expanded(
                          child: Center(
                            child: Text(
                              'No students found in the selected class/subject.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                            itemCount: teacherProvider.currentClassStudents.length,
                            itemBuilder: (context, index) {
                              final record = teacherProvider.currentClassStudents[index];
                              return AttendanceTile(
                                studentRecord: record,
                                onStatusChanged: (status) {
                                  teacherProvider.setAttendanceStatus(
                                      record.student.id!, status);
                                },
                              );
                            },
                          ),
                        ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveAttendance,
        label: const Text('Save Attendance'),
        icon: const Icon(Icons.save),
        backgroundColor: kAttendancePrimaryColor, // Premium FAB Color
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// Reusable widget for each student's attendance row (UNCHANGED)
class AttendanceTile extends StatelessWidget {
  final StudentAttendance studentRecord;
  final Function(String) onStatusChanged;

  const AttendanceTile({
    super.key,
    required this.studentRecord,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Defines the segmented control options
    const options = {
      'Present': 'P',
      'Absent': 'A',
      'Late': 'L',
    };
    
    // Find the initial option based on the stored status ('Present', 'Absent', 'Late')
    String initialKey = studentRecord.status;
    Color statusColor = _getStatusColor(initialKey);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      elevation: 4, // Increased elevation for a lifted look
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withOpacity(0.2), width: 1.5), // Subtle border based on status
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor, // Color based on current status
          foregroundColor: Colors.white,
          child: Text(studentRecord.student.name[0]),
        ),
        title: Text(studentRecord.student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('ID: ${studentRecord.student.id}'),
        trailing: SegmentedButton<String>(
          segments: options.entries.map((entry) {
            return ButtonSegment<String>(
              value: entry.key,
              label: Text(entry.value),
            );
          }).toList(),
          selected: <String>{initialKey},
          onSelectionChanged: (Set<String> newSelection) {
            if (newSelection.isNotEmpty) {
              onStatusChanged(newSelection.first);
            }
          },
          // Apply premium styling to the segmented button
          style: SegmentedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: kAttendancePrimaryColor.withOpacity(0.7), // Default text color
            selectedForegroundColor: Colors.white,
            selectedBackgroundColor: statusColor, // Selected color matches current status
            side: BorderSide(color: kAttendancePrimaryColor.withOpacity(0.5), width: 1),
          ),
          multiSelectionEnabled: false,
          emptySelectionAllowed: false,
        ),
      ),
    );
  }
}