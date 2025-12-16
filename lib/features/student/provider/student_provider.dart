import 'package:flutter/material.dart';
import 'package:school_management_app/core/database/database_helper.dart';
import 'package:school_management_app/core/models/timetable_entry_model.dart'; 
import 'package:school_management_app/core/models/grade_entry_model.dart'; 
import 'package:school_management_app/core/models/announcement_model.dart'; 
import 'package:school_management_app/core/models/student_list_item_model.dart';
// ⭐ NEW IMPORT FOR ATTENDANCE MODEL
import 'package:school_management_app/core/models/attendance_record_model.dart';
import 'package:school_management_app/features/authentication/provider/auth_provider.dart';

class StudentProvider extends ChangeNotifier {
  final AuthProvider _authProvider;
  bool _isLoading = false;
  
  // State variables for existing features
  List<TimetableEntry> _timetable = []; 
  List<GradeEntry> _grades = []; 
  List<Announcement> _announcements = []; 
  List<StudentListItemModel> _classRoster = [];
  
  // ⭐ NEW STATE VARIABLE FOR ATTENDANCE
  List<AttendanceRecord> _studentAttendanceRecords = [];
  
  String? _studentClassName;
  
  bool get isLoading => _isLoading;
  List<TimetableEntry> get timetable => _timetable; 
  List<GradeEntry> get grades => _grades; 
  List<Announcement> get announcements => _announcements; 
  List<StudentListItemModel> get classRoster => _classRoster;
  
  // ⭐ NEW GETTER FOR ATTENDANCE
  List<AttendanceRecord> get studentAttendanceRecords => _studentAttendanceRecords;

  String? get studentClassName => _studentClassName;
  
  int? get studentClassId => _authProvider.currentUser?.classId;
  int? get studentId => _authProvider.currentUser?.id;

  StudentProvider(this._authProvider) {
    _authProvider.addListener(_onAuthChanged);
    _onAuthChanged(); // Initial check
  }
  
  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }
  
  void _onAuthChanged() {
    final classId = studentClassId;
    if (classId != null && _studentClassName == null) {
      _fetchStudentClassDetails(classId);
    } else if (classId == null) {
      _studentClassName = null;
    }
  }

  Future<void> _fetchStudentClassDetails(int classId) async {
    try {
      final dbHelper = DatabaseHelper.instance;
      // NOTE: This relies on the new method `queryClassNameById` being added to DatabaseHelper!
      final classMap = await dbHelper.queryClassNameById(classId); 
      
      if (classMap != null && classMap['name'] is String) {
        _studentClassName = classMap['name'];
        debugPrint('Provider: Successfully fetched student class name: $_studentClassName');
        notifyListeners();
      } else {
        _studentClassName = null;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching student class name: $e');
      _studentClassName = null;
    }
  }


  // ⭐ NEW ATTENDANCE DATA FETCHING LOGIC (Using the updated DatabaseHelper method)
  Future<void> fetchStudentAttendance() async {
    _isLoading = true;
    notifyListeners();

    final studentId = this.studentId;
    if (studentId == null || _authProvider.currentUser?.role != 'student') {
      _studentAttendanceRecords = [];
      _isLoading = false;
      notifyListeners();
      return;
    }
    
    try {
      final dbHelper = DatabaseHelper.instance;
      // Using the method that queries Attendance and JOINs Subjects to get the subject name
      // This maps to the AttendanceRecord model correctly.
      final attendanceMaps = await dbHelper.queryAttendanceByStudent(studentId);
      
      // Convert map list to AttendanceRecord model list
      _studentAttendanceRecords = attendanceMaps
          .map((map) => AttendanceRecord.fromMap(map))
          .toList();

      // Sort by date descending
      _studentAttendanceRecords.sort((a, b) => b.date.compareTo(a.date));
      
    } catch (e) {
      debugPrint('Error fetching student attendance: $e');
      _studentAttendanceRecords = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }
  // --- END OF NEW ATTENDANCE LOGIC ---


  // --- REAL Timetable Data Fetching Logic (UNCHANGED) ---
  Future<void> fetchTimetable() async {
    _isLoading = true;
    notifyListeners();

    final classId = studentClassId;
    if (classId == null || _authProvider.currentUser?.role != 'student') {
      _timetable = [];
      _isLoading = false;
      notifyListeners();
      return;
    }
    
    try {
      final dbHelper = DatabaseHelper.instance;
      final timetableMaps = await dbHelper.getTimetableByClassId(classId);
      _timetable = timetableMaps.map((map) => TimetableEntry.fromMap(map)).toList();
      
    } catch (e) {
      debugPrint('Error fetching timetable: $e');
      _timetable = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // --- REAL Grades Data Fetching Logic (UNCHANGED) ---
  Future<void> fetchGrades() async {
    _isLoading = true;
    notifyListeners();

    final studentId = this.studentId;
    if (studentId == null || _authProvider.currentUser?.role != 'student') {
      _grades = [];
      _isLoading = false;
      notifyListeners();
      return;
    }
    
    try {
      final dbHelper = DatabaseHelper.instance;
      final gradeMaps = await dbHelper.getGradesByStudentId(studentId);
      _grades = gradeMaps.map((map) => GradeEntry.fromMap(map)).toList();
      
    } catch (e) {
      debugPrint('Error fetching grades: $e');
      _grades = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }

  // --- Class Roster Data Fetching Logic (UNCHANGED) ---
  Future<void> fetchClassRoster() async {
    _isLoading = true;
    notifyListeners();

    final classId = studentClassId;
    if (classId == null || _authProvider.currentUser?.role != 'student') {
      _classRoster = [];
      _isLoading = false;
      notifyListeners();
      return;
    }
    
    try {
      final dbHelper = DatabaseHelper.instance;
      final rosterMaps = await dbHelper.getStudentsByClassId(classId); 
      
      _classRoster = rosterMaps
          .map((map) => StudentListItemModel.fromMap(map))
          .toList();
      
      _classRoster.sort((a, b) => a.name.compareTo(b.name));
      
    } catch (e) {
      debugPrint('Error fetching class roster: $e');
      _classRoster = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }


  // --- Announcement Viewing Logic (Retained & Updated prints) ---
  Future<void> fetchAnnouncements() async {
    _isLoading = true;
    notifyListeners();
    
    if (!_authProvider.isAuthenticated) {
      _announcements = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
        final db = await DatabaseHelper.instance.database;
        
        final maps = await db.query(
          'Announcements',
          orderBy: 'date DESC, id DESC',
        );

        List<Announcement> fetchedAnnouncements = maps.map((map) => Announcement.fromMap(map)).toList();
        
        _announcements = await _populateSenderNames(fetchedAnnouncements);

    } catch (e) {
        debugPrint('Error fetching announcements: $e');
        _announcements = [];
    }

    _isLoading = false;
    notifyListeners();
  }
  
  // Helper to fetch sender names based on sender_id (Retained)
  Future<List<Announcement>> _populateSenderNames(List<Announcement> list) async {
    try {
        final db = await DatabaseHelper.instance.database;
        List<Announcement> populatedList = [];
        
        for (var ann in list) {
          final userMap = await db.query('Users', 
            where: 'id = ?', 
            whereArgs: [ann.senderId], 
            limit: 1,
          );
          
          String senderName = 'Unknown User';
          if (userMap.isNotEmpty) {
            senderName = userMap.first['name'] as String;
          }
          
          populatedList.add(Announcement(
            id: ann.id,
            senderId: ann.senderId,
            senderRole: ann.senderRole,
            title: ann.title,
            content: ann.content,
            // Changed date field to use senderName directly for display
            date: '$senderName (${ann.date})', 
          ));
        }
        return populatedList;
    } catch (e) {
        debugPrint('Error populating sender names for announcements: $e');
        return list; // Return original list on error
    }
  }
}