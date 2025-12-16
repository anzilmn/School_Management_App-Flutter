// lib/core/models/timetable_entry_model.dart (FINAL, FIXED KEYS)

import 'package:flutter/foundation.dart'; // Added for debugPrint

class TimetableEntryFields {
  // --- FIXED: The key returned by the SQL is 'id', not 'timetable_id' ---
  static const String id = 'id'; 
  static const String dayOfWeek = 'day_of_week';
  static const String periodStart = 'period_start';
  static const String periodEnd = 'period_end';
  static const String classId = 'class_id';
  static const String subjectId = 'subject_id';
  // The 'teacher_id' comes from the Subjects table via the JOIN
  static const String teacherId = 'teacher_id'; 
  
  // Joined Fields for Display (these come from JOIN queries)
  static const String className = 'class_name';
  static const String subjectName = 'subject_name';
  static const String teacherName = 'teacher_name';
}

class TimetableEntry {
  // --- FIXED: Changed field name to 'id' to match SQL output 'id' ---
  final int id; 
  final String dayOfWeek;
  final String periodStart; // e.g., "09:00"
  final String periodEnd; // e.g., "09:45"
  final int classId;
  final int subjectId;
  final int teacherId;
  
  // Display fields obtained from SQL JOINs
  final String className;
  final String subjectName;
  final String teacherName;

  const TimetableEntry({
    required this.id, // Changed to 'id'
    required this.dayOfWeek,
    required this.periodStart,
    required this.periodEnd,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    // Display fields
    required this.className,
    required this.subjectName,
    required this.teacherName,
  });

  // Convert a Map (from the joined SQL query) to a TimetableEntry object
  factory TimetableEntry.fromMap(Map<String, dynamic> map) {
    // Optional: Uncomment for runtime debugging of raw data
    // debugPrint('Raw Timetable Map received for entry: $map');

    // --- MAPPING FIXES APPLIED HERE ---
    return TimetableEntry(
      // FIX: Accessing the key 'id' instead of the incorrect 'timetable_id'
      id: map[TimetableEntryFields.id] as int, 
      
      dayOfWeek: map[TimetableEntryFields.dayOfWeek] as String,
      periodStart: map[TimetableEntryFields.periodStart] as String,
      periodEnd: map[TimetableEntryFields.periodEnd] as String,
      
      // Ensure all required IDs are explicitly handled as non-null
      classId: map[TimetableEntryFields.classId] as int,
      subjectId: map[TimetableEntryFields.subjectId] as int,
      teacherId: map[TimetableEntryFields.teacherId] as int,
      
      // Joined fields (which should be present due to INNER JOINs in database_helper)
      className: map[TimetableEntryFields.className] as String,
      subjectName: map[TimetableEntryFields.subjectName] as String,
      teacherName: map[TimetableEntryFields.teacherName] as String,
    );
  }

  // Convert a TimetableEntry object to a map (typically for Admin/Teacher insertion/update)
  Map<String, dynamic> toMap() {
    return {
      TimetableEntryFields.id: id,
      TimetableEntryFields.dayOfWeek: dayOfWeek,
      TimetableEntryFields.periodStart: periodStart,
      TimetableEntryFields.periodEnd: periodEnd,
      TimetableEntryFields.classId: classId,
      TimetableEntryFields.subjectId: subjectId,
      // Note: teacherId is generally not required when inserting into the base Timetable table.
      // If needed for other CRUD operations, include it here:
      // TimetableEntryFields.teacherId: teacherId, 
    };
  }
}