// lib/features/teacher/provider/teacher_provider.dart (FINAL, CORRECTED CODE)

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart'; 
import 'package:school_management_app/core/database/database_helper.dart';
import 'package:school_management_app/core/models/user_model.dart'; 
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/core/models/subject_model.dart';
import 'package:school_management_app/core/models/timetable_display_model.dart'; 

// --- Attendance Model (Simplified/Updated) ---
class StudentAttendance { 
  final UserModel student;
  String status; // 'Present', 'Absent', 'Late'

  StudentAttendance({
    required this.student,
    this.status = 'Present',
  });
}

// --- Grading Model ---
class StudentGradeEntry {
  final UserModel student;
  int? score; // The score the teacher enters
  
  StudentGradeEntry({
    required this.student,
    this.score,
  });
}

class TeacherProvider extends ChangeNotifier {
  final AuthProvider _authProvider;
  
  // NEW: Dynamic Assignment Lists
  List<ClassModel> _assignedClasses = [];
  List<SubjectModel> _assignedSubjects = [];
  
  // Timetable List
  List<TimetableDisplayModel> _teacherTimetable = []; 

  // Existing Data Structures
  List<StudentAttendance> _currentClassStudents = [];
  List<StudentGradeEntry> _currentGradeEntries = [];
  bool _isLoading = false;
  String _currentDate = DateTime.now().toIso8601String().split('T').first;
  
  // Getters
  List<ClassModel> get assignedClasses => _assignedClasses;
  List<SubjectModel> get assignedSubjects => _assignedSubjects;
  List<TimetableDisplayModel> get teacherTimetable => _teacherTimetable;
  List<StudentAttendance> get currentClassStudents => _currentClassStudents;
  List<StudentGradeEntry> get currentGradeEntries => _currentGradeEntries;
  bool get isLoading => _isLoading;
  String get currentDate => _currentDate;


  TeacherProvider(this._authProvider) {
    // Initial fetch of teacher's assignments upon initialization
    if (_authProvider.currentUser?.role == 'teacher') {
      fetchAssignedClassesAndSubjects();
      fetchTeacherTimetable(); 
    }
  }
  
  // ===========================================
  // Fetch Assigned Classes and Subjects
  // ===========================================

  Future<void> fetchAssignedClassesAndSubjects() async {
    _isLoading = true;
    notifyListeners(); 
    
    final teacherId = _authProvider.currentUser?.id;

    if (teacherId == null) {
        _isLoading = false;
        notifyListeners();
        return;
    }

    try {
      // 1. Fetch Classes where the current user is the Class Teacher
      final classMaps = await DatabaseHelper.instance.queryClassesByTeacher(teacherId);
      _assignedClasses = classMaps.map((map) => ClassModel.fromMap(map)).toList();

      // 2. Fetch Subjects taught by the current user
      final subjectMaps = await DatabaseHelper.instance.querySubjectsByTeacher(teacherId);
      _assignedSubjects = subjectMaps.map((map) => SubjectModel.fromMap(map)).toList();

    } catch (e) {
      debugPrint('Error fetching teacher assignments: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // ===========================================
  // Fetch Teacher's Timetable
  // ===========================================
  
  Future<void> fetchTeacherTimetable() async {
    _isLoading = true;
    notifyListeners();
    
    final teacherId = _authProvider.currentUser?.id;
    
    if (teacherId == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      // 1. Fetch ALL timetable entries 
      final allTimetableMaps = await DatabaseHelper.instance.queryAllTimetableEntries();
      final allTimetable = allTimetableMaps.map((map) => TimetableDisplayModel.fromMap(map)).toList();
      
      // 2. Filter teacher entries
      _teacherTimetable = allTimetable
          .where((entry) => entry.teacherId == teacherId)
          .toList();
          
      // 3. Sort for clean display
      _teacherTimetable.sort((a, b) {
          final days = {'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4, 'Friday': 5, 'Saturday': 6};
          final dayA = days[a.dayOfWeek] ?? 7;
          final dayB = days[b.dayOfWeek] ?? 7;
          
          int compare = dayA.compareTo(dayB);
          if (compare != 0) return compare;
          
          return a.periodStart.compareTo(b.periodStart);
      });

    } catch (e) {
      debugPrint('Error fetching teacher timetable: $e');
      _teacherTimetable = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // ----------------------------------------------------
  // ⭐ NEW: Set current date for attendance and saving
  // ----------------------------------------------------
  void setAttendanceDate(DateTime date) {
    // Formats the date to 'YYYY-MM-DD' string format used in DB queries
    _currentDate = date.toIso8601String().split('T').first;
    notifyListeners();
  }

  // ===========================================
  // Fetch Students for Class (MODIFIED FOR CLEANUP)
  // ===========================================

  Future<void> fetchStudentsForClass(int classId) async {
    _isLoading = true;
    _currentClassStudents.clear(); 
    _currentGradeEntries.clear();
    notifyListeners();

    try {
      final studentMaps = await DatabaseHelper.instance.queryStudentsByClass(classId);

      // Initialize lists with default states (Present for attendance, null score for grade)
      _currentClassStudents = studentMaps
          .map((map) => StudentAttendance(student: UserModel.fromMap(map)))
          .toList();
          
      _currentGradeEntries = studentMaps
          .map((map) => StudentGradeEntry(student: UserModel.fromMap(map), score: null))
          .toList();

    } catch (e) {
      debugPrint('Error fetching students for class $classId: $e');
    }
    
    // Do NOT set isLoading = false here, let the calling function handle it.
    // notifyListeners(); // Only call in the calling function
  }
  
  // ----------------------------------------------------
  // ⭐ CRITICAL FIX: Function to fetch existing attendance for reload
  // Must now accept subjectId to match DatabaseHelper
  // ----------------------------------------------------
  Future<void> fetchAttendanceForClassAndDate(int classId, String date, {required int subjectId}) async {
    _isLoading = true;
    notifyListeners();
    
    // 1. Load students first, this sets all statuses to default 'Present'
    await fetchStudentsForClass(classId); 
    
    // 2. Query existing attendance records for the specific date, class, AND SUBJECT
    try {
      // FIX: Added required 'subjectId' parameter
      final attendanceMaps = await DatabaseHelper.instance.queryAttendanceByClassAndDate(
        classId: classId,
        date: date,
        subjectId: subjectId, // <-- ARGUMENT ADDED HERE
      );
      
      // Convert the list of attendance maps into a map keyed by student_id for quick lookup
      final Map<int, String> existingAttendanceStatuses = {
        for (var map in attendanceMaps) 
          (map['student_id'] as int): (map['status'] as String),
      };

      // 3. Merge existing statuses with the student list
      _currentClassStudents = _currentClassStudents.map((record) {
        final studentId = record.student.id!;
        final existingStatus = existingAttendanceStatuses[studentId];
        
        if (existingStatus != null) {
          // Update the record with the saved status
          return StudentAttendance(student: record.student, status: existingStatus);
        }
        
        // If no existing attendance, return the record with default status ('Present')
        return record; 

      }).toList();

    } catch (e) {
      debugPrint('Error fetching existing attendance: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }


  // ----------------------------------------------------
  // ⭐ Grade Fix Applied Here: Function to fetch existing grades for reload
  // ----------------------------------------------------
  Future<void> fetchGradesForClassAndSubject(int classId, int subjectId) async {
    _isLoading = true;
    notifyListeners();
    
    // 1. Ensure the student list is loaded
    await fetchStudentsForClass(classId); 
    
    _isLoading = true;
    notifyListeners();

    try {
      // 2. Fetch all grades for this subject
      final gradeMaps = await DatabaseHelper.instance.queryGradesBySubject(subjectId);
      
      final Map<int, Map<String, dynamic>> existingGrades = {
        for (var map in gradeMaps) (map['student_id'] as int): map
      };

      // 3. Merge existing grades with the student list
      _currentGradeEntries = _currentGradeEntries.map((entry) {
        final studentId = entry.student.id!;
        final existingMap = existingGrades[studentId];
        
        if (existingMap != null) {
          // ⭐ CRITICAL FIX: Retrieve the score safely as nullable num (database REAL type)
          final num? scoreFromDb = existingMap['score'] as num?;

          if (scoreFromDb != null) {
            // Only set the score if it's not null, converting the double (REAL) to an integer.
            return StudentGradeEntry(student: entry.student, score: scoreFromDb.toInt());
          }
        }
        
        // If no existing grade or score is null, return the original entry (score: null).
        return entry;

      }).toList();

    } catch (e) {
      debugPrint('Error fetching existing grades: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // --- Attendance Management (SAVE LOGIC UPDATED to include subjectId) ---
  
  void setAttendanceStatus(int studentId, String status) {
    final index = _currentClassStudents.indexWhere((sa) => sa.student.id == studentId);
    if (index != -1) {
      _currentClassStudents[index].status = status;
      notifyListeners();
    }
  }

  // ⭐ CRITICAL FIX: The saveAttendance method must now accept the subjectId
  Future<bool> saveAttendance({required int subjectId}) async {
    final db = await DatabaseHelper.instance.database;
    
    final studentIds = _currentClassStudents.map((r) => r.student.id).whereType<int>().toList();
    final inClause = studentIds.map((id) => '?').join(',');
    
    // CRITICAL FIX: Delete existing records for this date, class, AND SUBJECT
    // We assume all students in _currentClassStudents belong to the same class/subject being marked.
    // The subjectId is now required for the uniqueness constraint.
    await db.delete(
      'Attendance',
      // Added subject_id filter
      where: 'date = ? AND subject_id = ? AND student_id IN ($inClause)', 
      whereArgs: [_currentDate, subjectId, ...studentIds],
    );
    
    final batch = db.batch();

    try {
      for (var record in _currentClassStudents) {
        // Only insert if the student has a valid ID
        if (record.student.id != null) {
           batch.insert(
            'Attendance',
            {
              'student_id': record.student.id,
              'date': _currentDate,
              'status': record.status,
              'subject_id': subjectId, // <-- SUBJECT ID ADDED HERE
            },
            conflictAlgorithm: ConflictAlgorithm.ignore, 
          );
        }
      }

      await batch.commit(noResult: true);
      return true;
    } catch (e) {
      debugPrint('Error saving attendance: $e');
      return false;
    }
  }
  
  // --- Grade Management Logic (UNCHANGED) ---
  
  void setStudentScore(int studentId, int? score) {
    final index = _currentGradeEntries.indexWhere((se) => se.student.id == studentId);
    if (index != -1) {
      _currentGradeEntries[index].score = score;
    }
  }

  Future<bool> saveGrades({required int subjectId, required int maxScore}) async {
    _isLoading = true;
    notifyListeners();
    
    final dbHelper = DatabaseHelper.instance;

    try {
      for (var entry in _currentGradeEntries) {
        if (entry.score != null) {
          final gradeMap = {
            'student_id': entry.student.id,
            'subject_id': subjectId,
            'score': entry.score!.toDouble(), // Store as REAL/Double in DB
            'max_score': maxScore.toDouble(),
            'date': _currentDate,
          };

          // Check if a grade already exists for this student/subject
          final existingGrade = await dbHelper.queryExistingGrade(
            studentId: entry.student.id!,
            subjectId: subjectId,
          );

          if (existingGrade != null) {
            final gradeId = existingGrade['id'] as int;
            await dbHelper.updateGrade(gradeId, gradeMap);
          } else {
            await dbHelper.insertGrade(gradeMap);
          }
        }
      }
      
      // Re-fetch the saved grades immediately after saving to ensure UI consistency
      if (_currentGradeEntries.isNotEmpty) {
        final firstStudent = _currentGradeEntries.first.student;
        await fetchGradesForClassAndSubject(firstStudent.classId!, subjectId);
      }
      
      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      debugPrint('Error saving grades: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ===========================================
  // Announcement Logic (UNCHANGED)
  // ===========================================

  Future<bool> postAnnouncement({
    required String title,
    required String content,
    required List<int> classIds,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    final senderId = _authProvider.currentUser?.id;

    if (senderId == null) {
      _isLoading = false;
      notifyListeners();
      return false;
    }

    try {
      final db = await DatabaseHelper.instance.database;
      final batch = db.batch();
      final dateString = DateTime.now().toIso8601String().split('T').first;

      for (var classId in classIds) {
        // NOTE: The Announcements table doesn't have a class_id column in your schema.
        // It's currently structured to just store the announcement once. 
        // We will insert it once, assuming the UI handles which class gets the message. 
        // If Announcements needed to be tied to specific classes, the schema would need an update 
        // or a separate joining table. For now, we insert once per classId in the list, 
        // which might lead to duplicate announcements if not handled carefully downstream.
        // Given the original code's loop, we keep the loop structure but acknowledge the schema limitation.
        batch.insert(
          'Announcements',
          {
            'sender_id': senderId,
            'sender_role': 'teacher',
            'title': title,
            'content': content,
            'date': dateString,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      
      await batch.commit(noResult: true);
      
      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      debugPrint('Error posting announcement: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}