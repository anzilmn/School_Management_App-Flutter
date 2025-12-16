// lib/features/admin/presentation/pages/add_edit_timetable_entry_screen.dart (PREMIUM DESIGN)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/core/models/subject_model.dart';
import 'package:school_management_app/core/models/timetable_display_model.dart';
import 'package:school_management_app/features/admin/provider/admin_provider.dart';

// --- Custom Color Palette ---
const Color kPrimaryTeal = Color(0xFF00796B); // Primary Color for ADD mode
const Color kAccentOrange = Color(0xFFE65100); // Accent Color for EDIT mode
const Color kInputFillColor = Color(0xFFF5F5F5); // Light grey fill for inputs
const Color kTextColor = Color(0xFF263238); // Dark text color

class AddEditTimetableEntryScreen extends StatefulWidget {
  final TimetableDisplayModel? entry; // Null means Add mode, Non-null means Edit mode

  const AddEditTimetableEntryScreen({super.key, this.entry});

  @override
  State<AddEditTimetableEntryScreen> createState() => _AddEditTimetableEntryScreenState();
}

class _AddEditTimetableEntryScreenState extends State<AddEditTimetableEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  ClassModel? _selectedClass;
  SubjectModel? _selectedSubject;
  String? _selectedDay;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  final List<String> _days = const [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async { 
      final provider = Provider.of<AdminProvider>(context, listen: false);
      
      // Ensure data is loaded before attempting lookups
      await provider.fetchAllData(); 
      
      // We must check if lists are empty before attempting .firstWhere
      final hasData = provider.classes.isNotEmpty && provider.subjects.isNotEmpty;

      // If in EDIT mode, initialize state variables
      if (widget.entry != null && hasData) {
        final entry = widget.entry!;
        
        // Find corresponding models using the IDs from the display model
        _selectedClass = provider.classes.firstWhere(
          (c) => c.id == entry.classId,
          orElse: () => provider.classes.isNotEmpty ? provider.classes.first : throw Exception('Class data missing for entry'),
        );
        _selectedSubject = provider.subjects.firstWhere(
          (s) => s.id == entry.subjectId,
          orElse: () => provider.subjects.isNotEmpty ? provider.subjects.first : throw Exception('Subject data missing for entry'),
        );
        
        _selectedDay = entry.dayOfWeek;
        
        // Parse time strings into TimeOfDay objects
        final startParts = entry.periodStart.split(':').map(int.parse).toList();
        final endParts = entry.periodEnd.split(':').map(int.parse).toList();
        
        _startTime = TimeOfDay(hour: startParts[0], minute: startParts[1]);
        _endTime = TimeOfDay(hour: endParts[0], minute: endParts[1]);
      } else if (widget.entry == null && hasData) {
        // In ADD mode, initialize default selections immediately after data load
        _selectedClass = provider.classes.firstWhere((c) => c.id != null);
        _selectedSubject = provider.subjects.firstWhere((s) => s.id != null);
        _selectedDay = _days.first;
      }
      // Re-run set state to ensure initial values are populated after fetchAllData finishes
      if (mounted) {
        setState(() {}); 
      }
    });
  }
  
  // --- Time Picker Helper ---
  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final initialTime = (isStart ? _startTime : _endTime) ?? TimeOfDay(hour: 8, minute: 0); // Default to 8:00 AM
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          // Custom theme for Time Picker
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: widget.entry == null ? kPrimaryTeal : kAccentOrange, 
              onPrimary: Colors.white,
              surface: kInputFillColor,
              onSurface: kTextColor,
            ),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }
  
  // --- Form Submission Logic (UNMODIFIED LOGIC) ---
  void _submitForm() async {
    if (!_formKey.currentState!.validate() || 
        _startTime == null || _endTime == null || 
        _selectedClass == null || _selectedSubject == null || _selectedDay == null) 
    {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields (Class, Subject, Day, and Times).')),
      );
      return;
    }

    final provider = Provider.of<AdminProvider>(context, listen: false);
    
    // Convert TimeOfDay to 'HH:MM' string format
    String start = '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}';
    String end = '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}';

    // Check for valid time duration (Start < End)
    if (start.compareTo(end) >= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after the start time.')),
      );
      return;
    }
    
    // Ensure IDs are non-null before passing to provider
    if (_selectedClass!.id == null || _selectedSubject!.id == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Selected Class or Subject has an invalid ID.')),
        );
        return;
    }

    bool success;
    
    if (widget.entry == null) {
      // ADD Mode
      success = await provider.addTimetableEntry(
        classId: _selectedClass!.id!,
        subjectId: _selectedSubject!.id!,
        dayOfWeek: _selectedDay!,
        periodStart: start,
        periodEnd: end,
      );
    } else {
      // EDIT Mode
      success = await provider.updateTimetableEntry(
        id: widget.entry!.id,
        classId: _selectedClass!.id!,
        subjectId: _selectedSubject!.id!,
        dayOfWeek: _selectedDay!,
        periodStart: start,
        periodEnd: end,
      );
    }

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Timetable entry ${widget.entry == null ? 'added' : 'updated'} successfully!'),
            backgroundColor: kPrimaryTeal,
          ),
        );
        Navigator.of(context).pop(); 
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${widget.entry == null ? 'add' : 'update'} timetable entry. Check logs.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Helper function for premium input decoration (Dropdowns use this for consistent look)
  InputDecoration _buildInputDecoration({required String labelText, IconData? icon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: kTextColor, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: kInputFillColor,
      prefixIcon: icon != null ? Icon(icon, color: kPrimaryTeal) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: widget.entry == null ? kPrimaryTeal : kAccentOrange, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 15.0),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.entry == null ? kPrimaryTeal : kAccentOrange;
    
    return Scaffold(
      // --- PREMIUM APP BAR ---
      appBar: AppBar(
        title: Text(
          widget.entry == null ? 'Add New Timetable Entry' : 'Edit Timetable Entry',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 5,
      ),
      backgroundColor: Colors.white,
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && (widget.entry == null || (_selectedClass == null && _selectedDay == null))) {
            return const Center(child: CircularProgressIndicator(color: kPrimaryTeal));
          }

          // Filter out classes/subjects that might have been deleted, keeping only valid ones
          final validClasses = provider.classes.where((c) => c.id != null && c.id != -1).toList();
          final validSubjects = provider.subjects.where((s) => s.id != null && s.id != -1).toList();
          
          if (validClasses.isEmpty || validSubjects.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'System setup required: Please create Classes and Subjects before managing the timetable.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            );
          }

          // Final check: If in EDIT mode and initial selections are still null, show loading/error
          if (widget.entry != null && (_selectedClass == null || _selectedSubject == null)) {
            return const Center(child: Text('Loading selected entry details...'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Define Class and Subject Period',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextColor),
                  ),
                  const Divider(height: 20),

                  // --- 1. Class Dropdown ---
                  DropdownButtonFormField<ClassModel>(
                    decoration: _buildInputDecoration(labelText: 'Select Class', icon: Icons.class_outlined),
                    value: _selectedClass ?? (widget.entry == null && validClasses.isNotEmpty ? validClasses.first : null),
                    items: validClasses.map((ClassModel c) {
                      return DropdownMenuItem<ClassModel>(
                        value: c,
                        child: Text('${c.name} (Tutor: ${c.classTeacherName ?? 'N/A'})', style: const TextStyle(color: kTextColor)),
                      );
                    }).toList(),
                    onChanged: (ClassModel? newValue) {
                      setState(() {
                        _selectedClass = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Please select a class' : null,
                  ),
                  const SizedBox(height: 20),

                  // --- 2. Subject Dropdown ---
                  DropdownButtonFormField<SubjectModel>(
                    decoration: _buildInputDecoration(labelText: 'Select Subject', icon: Icons.menu_book),
                    value: _selectedSubject ?? (widget.entry == null && validSubjects.isNotEmpty ? validSubjects.first : null),
                    items: validSubjects.map((SubjectModel s) {
                      return DropdownMenuItem<SubjectModel>(
                        value: s,
                        child: Text('${s.name} (Teacher: ${s.teacherName ?? 'N/A'})', style: const TextStyle(color: kTextColor)),
                      );
                    }).toList(),
                    onChanged: (SubjectModel? newValue) {
                      setState(() {
                        _selectedSubject = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Please select a subject' : null,
                  ),
                  const SizedBox(height: 20),
                  
                  // --- 3. Day of Week Dropdown ---
                  DropdownButtonFormField<String>(
                    decoration: _buildInputDecoration(labelText: 'Select Day', icon: Icons.calendar_today),
                    value: _selectedDay ?? (widget.entry == null ? _days.first : null),
                    items: _days.map((String day) {
                      return DropdownMenuItem<String>(
                        value: day,
                        child: Text(day, style: const TextStyle(color: kTextColor)),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedDay = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Please select a day' : null,
                  ),
                  const SizedBox(height: 30),

                  // --- 4. Time Pickers ---
                  const Text(
                    'Period Timing',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextColor),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      // Start Time
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectTime(context, true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                            decoration: BoxDecoration(
                              color: kInputFillColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _startTime == null ? Colors.grey.shade300 : primaryColor, width: 1.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(Icons.alarm, color: primaryColor),
                                Text(
                                  _startTime?.format(context) ?? 'Start Time',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    color: _startTime == null ? Colors.grey.shade600 : kTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      // End Time
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectTime(context, false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                            decoration: BoxDecoration(
                              color: kInputFillColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _endTime == null ? Colors.grey.shade300 : primaryColor, width: 1.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(Icons.alarm_on, color: primaryColor),
                                Text(
                                  _endTime?.format(context) ?? 'End Time',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    color: _endTime == null ? Colors.grey.shade600 : kTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // --- 5. Submit Button ---
                  ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: Icon(widget.entry == null ? Icons.add_alarm : Icons.save, color: Colors.white),
                    label: Text(widget.entry == null ? 'SAVE NEW TIMETABLE ENTRY' : 'UPDATE TIMETABLE ENTRY'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
