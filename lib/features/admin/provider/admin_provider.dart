// lib/features/admin/provider/admin_provider.dart

import 'package:flutter/material.dart';
import 'package:school_management_app/core/database/database_helper.dart';
import 'package:school_management_app/core/models/user_model.dart';
import 'package:school_management_app/core/models/announcement_model.dart';
import 'package:school_management_app/core/models/timetable_display_model.dart';

// ⭐ CRITICAL FIX: IMPORT THE CANONICAL MODELS FROM THE CORE LIBRARY
import 'package:school_management_app/core/models/class_model.dart';
import 'package:school_management_app/core/models/subject_model.dart';


// ===========================================
// ADMIN PROVIDER (UPDATED CRUD)
// ===========================================
class AdminProvider extends ChangeNotifier {
  List<UserModel> _users = [];
  bool _isLoading = false;
  
  // These lists now hold the canonical ClassModel/SubjectModel types
  List<ClassModel> _classes = []; 
  List<SubjectModel> _subjects = []; 

  // --- NEW TIMETABLE STATE ---
  List<TimetableDisplayModel> _allTimetableEntries = [];
  bool _isLoadingTimetable = false;


  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  List<ClassModel> get classes => _classes;
  List<SubjectModel> get subjects => _subjects;
  
  // --- NEW TIMETABLE GETTERS ---
  List<TimetableDisplayModel> get allTimetableEntries => _allTimetableEntries;
  bool get isLoadingTimetable => _isLoadingTimetable;


  // --- COMPOSITE DATA FETCH METHOD ---
  Future<void> fetchAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
        await fetchAllUsers(); 
        await fetchAllClasses();
        await fetchAllSubjects();
        await fetchAllTimetableEntries(); // Added timetable fetch
    } catch (e) {
      print('Error loading all admin data: $e');
    }

    _isLoading = false;
    notifyListeners(); 
  }
  
  // --- Data Fetching Logic (Users) ---
  Future<void> fetchAllUsers() async {
    final db = await DatabaseHelper.instance.database;
    final userMaps = await db.query('Users', orderBy: 'role ASC, name ASC');

    // NOTE: UserModel.fromMap handles the DB data, including the password_hash field.
    _users = userMaps.map((map) => UserModel.fromMap(map)).toList();
  }

  // Helper to filter lists by role
  List<UserModel> getUsersByRole(String role) {
    return _users.where((user) => user.role == role).toList();
  }
  
  // --- User Creation Logic (Password hash is only used for DB insert map) ---
  Future<bool> addUser({
    required String name,
    required String email,
    required String password, // This is the plain password/hash for DB
    required String role,
    int? classId,
  }) async {
    final dbHelper = DatabaseHelper.instance;
    // This variable exists ONLY to prepare the map for the database insert.
    String passwordHash = password; 

    final newUserMap = {
      'name': name, 'email': email, 'password_hash': passwordHash, 'role': role, 'class_id': classId,
    };
    
    try {
      final id = await dbHelper.insertUser(newUserMap);
      
      if (id > 0) {
        // ⭐ FIX: Creating the local model without referencing passwordHash
        final newUser = UserModel(id: id, name: name, email: email, role: role, classId: classId); 
        _users.add(newUser);
        _users.sort((a, b) => a.name.compareTo(b.name));
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding user: $e'); 
      return false;
    }
  }

  // ===========================================
  // User Update Logic (U in CRUD)
  // ===========================================
  Future<bool> updateUser({
    required int id,
    required String name,
    required String email,
    required String role,
    int? classId, // Only required for students
    String? newPassword, // Optional: Only update if provided
  }) async {
    final dbHelper = DatabaseHelper.instance;
    
    final updatedUserMap = {
      'name': name,
      'email': email,
      'role': role,
      // If role is not student, classId must be nullified
      'class_id': role == 'student' ? classId : null,
    };

    // This is the ONLY place 'password_hash' is added to the map for DB update
    if (newPassword != null && newPassword.isNotEmpty) {
      updatedUserMap['password_hash'] = newPassword; 
    }
    
    try {
      final updatedRows = await dbHelper.updateUser(id, updatedUserMap); 
      
      if (updatedRows > 0) {
        final index = _users.indexWhere((user) => user.id == id);
        if (index != -1) {
          // ⭐ FIX: Use copyWith to update properties, avoiding passwordHash creation locally
          _users[index] = _users[index].copyWith(
            name: name,
            email: email,
            role: role,
            classId: role == 'student' ? classId : null,
          );
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // ===========================================
  // User Deletion Logic (D in CRUD)
  // ===========================================
  Future<bool> deleteUser(int userId) async {
    final dbHelper = DatabaseHelper.instance;
    
    try {
      final deletedRows = await dbHelper.deleteUser(userId); 
      
      if (deletedRows > 0) {
        // Remove the user from the local list immediately for UI update
        _users.removeWhere((user) => user.id == userId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // --- Announcement Creation Logic (RETAINED) ---
  Future<bool> postAnnouncement({
    required int senderId,
    required String senderRole,
    required String title,
    required String content,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final currentDate = DateTime.now().toIso8601String().split('T').first;

    final newAnnouncement = Announcement(
      id: 0, senderId: senderId, senderRole: senderRole, title: title, content: content, date: currentDate,
    );

    try {
      await db.insert('Announcements', newAnnouncement.toMap());
      return true;
    } catch (e) {
      print('Error posting announcement: $e');
      return false;
    }
  }

  // ===========================================
  // Classes Management Methods (C, R, U, D)
  // ===========================================

  Future<void> fetchAllClasses() async {
    final db = await DatabaseHelper.instance.database;
    final classMaps = await db.query('Classes', orderBy: 'name ASC');

    // Use the canonical ClassModel's fromMap/fromJson/constructor logic
    List<ClassModel> fetchedClasses = classMaps.map((map) => ClassModel(
      id: map['id'] as int,
      name: map['name'] as String,
      classTeacherId: map['class_teacher_id'] as int?,
    )).toList();
    
    _classes = await _populateClassTeacherNames(fetchedClasses);
    // Note: notifyListeners for this method is typically handled by fetchAllData() if called from init
  }
  
  // ⭐ FIX: UserModel fallback in helper no longer requires passwordHash parameter
  Future<List<ClassModel>> _populateClassTeacherNames(List<ClassModel> classList) async {
    if (_users.isEmpty) await fetchAllUsers();

    return classList.map((c) {
      final teacher = _users.firstWhere(
        (user) => user.id == c.classTeacherId,
        orElse: () => UserModel(id: -1, name: 'Unassigned', email: '', role: ''), // Clean UserModel constructor call
      );
      // ⭐ FIX: Use copyWith to create a new immutable model with the teacher name
      return c.copyWith(
        classTeacherName: teacher.name,
      );
    }).toList();
  }

  Future<bool> addClass({required String name, int? classTeacherId}) async {
    final dbHelper = DatabaseHelper.instance;
    final newClassMap = {'name': name, 'class_teacher_id': classTeacherId};
    
    try {
      final id = await dbHelper.insertClass(newClassMap); 
      if (id > 0) {
        await fetchAllData(); 
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding class: $e');
      return false;
    }
  }

  // Implementation for updateClass (RETAINS LOGIC)
  Future<bool> updateClass({
    required int classId,
    required String name,
    int? classTeacherId,
  }) async {
    final dbHelper = DatabaseHelper.instance;
    final updatedClassMap = {
      'name': name, 
      'class_teacher_id': classTeacherId,
    };
    
    try {
      final updatedRows = await dbHelper.update(
        'Classes', 
        updatedClassMap, 
        'id = ?', 
        [classId]
      ); 
      
      if (updatedRows > 0) {
        await fetchAllData(); 
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating class: $e');
      return false;
    }
  }

  // Implementation for deleteClass (RETAINS LOGIC)
  Future<bool> deleteClass(int classId) async {
    final dbHelper = DatabaseHelper.instance;
    
    try {
      final deletedRows = await dbHelper.delete('Classes', 'id = ?', [classId]);
      
      if (deletedRows > 0) {
        await fetchAllData();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting class: $e');
      return false;
    }
  }


  // ===========================================
  // Subjects Management Methods (C, R, U, D)
  // ===========================================

  Future<void> fetchAllSubjects() async {
    final db = await DatabaseHelper.instance.database;
    final subjectMaps = await db.query('Subjects', orderBy: 'name ASC');

    // Use the canonical SubjectModel's fromMap/fromJson/constructor logic
    List<SubjectModel> fetchedSubjects = subjectMaps.map((map) => SubjectModel(
      id: map['id'] as int,
      name: map['name'] as String,
      teacherId: map['teacher_id'] as int,
    )).toList();
    
    _subjects = await _populateSubjectTeacherNames(fetchedSubjects);
    // Note: notifyListeners for this method is typically handled by fetchAllData() if called from init
  }
  
  // ⭐ FIX: UserModel fallback in helper no longer requires passwordHash parameter
  Future<List<SubjectModel>> _populateSubjectTeacherNames(List<SubjectModel> subjectList) async {
    if (_users.isEmpty) await fetchAllUsers();

    return subjectList.map((s) {
      final teacher = _users.firstWhere(
        (user) => user.id == s.teacherId,
        orElse: () => UserModel(id: -1, name: 'Unassigned', email: '', role: ''), // Clean UserModel constructor call
      );
      // ⭐ FIX: Use copyWith to create a new immutable model with the teacher name
      return s.copyWith(
        teacherName: teacher.name,
      );
    }).toList();
  }
  
  Future<bool> addSubject({required String name, required int teacherId}) async {
    final dbHelper = DatabaseHelper.instance;
    final newSubjectMap = {'name': name, 'teacher_id': teacherId};
    
    try {
      final id = await dbHelper.insertSubject(newSubjectMap); 
      if (id > 0) {
        await fetchAllData();
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding subject: $e');
      return false;
    }
  }
  
  // Implementation for updateSubject (RETAINS LOGIC)
  Future<bool> updateSubject({
    required int subjectId,
    required String name,
    required int teacherId,
  }) async {
    final dbHelper = DatabaseHelper.instance;
    final updatedSubjectMap = {
      'name': name, 
      'teacher_id': teacherId,
    };
    
    try {
      final updatedRows = await dbHelper.update(
        'Subjects', 
        updatedSubjectMap, 
        'id = ?', 
        [subjectId]
      ); 
      
      if (updatedRows > 0) {
        await fetchAllData(); 
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating subject: $e');
      return false;
    }
  }

  // Implementation for deleteSubject (RETAINS LOGIC)
  Future<bool> deleteSubject(int subjectId) async {
    final dbHelper = DatabaseHelper.instance;
    
    try {
      final deletedRows = await dbHelper.delete('Subjects', 'id = ?', [subjectId]);
      
      if (deletedRows > 0) {
        await fetchAllData();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting subject: $e');
      return false;
    }
  }

  // ===========================================
  // TIMETABLE Management Methods (C, R, U, D) - COMPLETED
  // ===========================================
  
  /// Fetches all timetable entries for Admin view.
  Future<void> fetchAllTimetableEntries() async {
    _isLoadingTimetable = true;
    notifyListeners();

    try {
      final dbHelper = DatabaseHelper.instance;
      // Uses the complex query to get Class Name, Subject Name, and Teacher Name
      final timetableMaps = await dbHelper.queryAllTimetableEntries();
      
      _allTimetableEntries = timetableMaps.map((map) => TimetableDisplayModel.fromMap(map)).toList();
      
    } catch (e) {
      print('Error fetching all timetable entries: $e');
      _allTimetableEntries = [];
    } finally {
      _isLoadingTimetable = false;
      notifyListeners();
    }
  }

  /// Adds a new timetable entry.
  Future<bool> addTimetableEntry({
    required int classId,
    required int subjectId,
    required String dayOfWeek,
    required String periodStart,
    required String periodEnd,
  }) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      
      final entry = {
        'class_id': classId,
        'subject_id': subjectId,
        'day_of_week': dayOfWeek,
        'period_start': periodStart,
        'period_end': periodEnd,
      };
      
      final id = await dbHelper.insertTimetableEntry(entry);
      
      if (id > 0) {
        // Refresh the list after successful insertion
        await fetchAllTimetableEntries(); 
        return true;
      }
      return false;
    } catch (e) {
      print('Error inserting timetable entry: $e');
      return false;
    }
  }
  
  /// ⭐ NEW: Updates an existing timetable entry. (U in CRUD)
  Future<bool> updateTimetableEntry({
    required int id,
    required int classId,
    required int subjectId,
    required String dayOfWeek,
    required String periodStart,
    required String periodEnd,
  }) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      
      final entry = {
        'class_id': classId,
        'subject_id': subjectId,
        'day_of_week': dayOfWeek,
        'period_start': periodStart,
        'period_end': periodEnd,
      };
      
      final updatedRows = await dbHelper.updateTimetableEntry(id, entry);
      
      if (updatedRows > 0) {
        await fetchAllTimetableEntries(); 
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating timetable entry: $e');
      return false;
    }
  }

  /// ⭐ NEW: Deletes a timetable entry by ID. (D in CRUD)
  Future<bool> deleteTimetableEntry(int id) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final deletedRows = await dbHelper.deleteTimetableEntry(id);
      
      if (deletedRows > 0) {
        // Refresh the list
        await fetchAllTimetableEntries();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting timetable entry: $e');
      return false;
    }
  }
}