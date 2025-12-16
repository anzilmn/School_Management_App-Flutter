import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Database version management
  // ⭐ IMPORTANT: Incrementing the version to 4 ensures _onUpgrade runs for older DBs.
  static const _databaseVersion = 4;
  static const _userTableName = 'Users'; // Constant for table name

  // Private constructor
  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('school.db');
    return _database!;
  }

  // Initialize the database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // --- SQL to create all necessary tables ---
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // --- 1. USERS Table (Stores all roles: Admin, Teacher, Student) ---
    await db.execute('''
      CREATE TABLE Users (
        id $idType,
        name $textType,
        email $textType UNIQUE,
        password_hash $textType,
        role $textType,
        class_id INTEGER,
        profile_pic_url TEXT,
        is_active $intType DEFAULT 1
      )
    ''');

    // --- 2. CLASSES Table ---
    await db.execute('''
      CREATE TABLE Classes (
        id $idType,
        name $textType UNIQUE,
        class_teacher_id INTEGER,
        FOREIGN KEY (class_teacher_id) REFERENCES Users (id)
      )
    ''');

    // --- 3. SUBJECTS Table ---
    await db.execute('''
      CREATE TABLE Subjects (
        id $idType,
        name $textType UNIQUE,
        teacher_id INTEGER,
        FOREIGN KEY (teacher_id) REFERENCES Users (id)
      )
    ''');

    // --- 4. GRADES Table ---
    await db.execute('''
      CREATE TABLE Grades (
        id $idType,
        student_id $intType,
        subject_id $intType,
        score REAL,
        max_score REAL,
        date $textType,
        FOREIGN KEY (student_id) REFERENCES Users (id),
        FOREIGN KEY (subject_id) REFERENCES Subjects (id)
      )
    ''');

    // --- 5. ATTENDANCE Table ⭐ CORRECT SCHEMA (with subject_id)
    await db.execute('''
      CREATE TABLE Attendance (
        id $idType,
        student_id $intType,
        date $textType,
        status $textType, -- 'Present', 'Absent', 'Late'
        subject_id INTEGER, -- ⭐ NEW FIELD added for period-wise attendance
        UNIQUE (student_id, date, subject_id),
        FOREIGN KEY (student_id) REFERENCES Users (id),
        FOREIGN KEY (subject_id) REFERENCES Subjects (id)
      )
    ''');

    // --- 6. ANNOUNCEMENTS Table ---
    await db.execute('''
      CREATE TABLE Announcements (
        id $idType,
        sender_id INTEGER,
        sender_role $textType,
        title $textType,
        content $textType,
        date $textType,
        FOREIGN KEY (sender_id) REFERENCES Users (id)
      )
    ''');

    // --- 7. TIMETABLE Table ---
    await db.execute('''
      CREATE TABLE Timetable (
        id $idType,
        class_id $intType,
        subject_id $intType,
        day_of_week $textType, -- 'Monday', 'Tuesday', etc.
        period_start $textType, -- '09:00'
        period_end $textType, -- '10:00'
        FOREIGN KEY (class_id) REFERENCES Classes (id),
        FOREIGN KEY (subject_id) REFERENCES Subjects (id)
      )
    ''');

    // >>>>>>>>>>> BOOTSTRAP: CREATING THE FIRST ADMIN USER <<<<<<<<<<<
    await db.insert('Users', {
      'name': 'Super Admin',
      'email': 'admin@school.com',
      'password_hash': 'admin123',
      'role': 'admin',
      'class_id': null,
      'profile_pic_url': null, // Default
    });
    // >>>>>>>>>>> END BOOTSTRAP <<<<<<<<<<<
  }

  // --- Database Upgrade Logic (FIXED to add subject_id) ---
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Upgrade from v1 (no Announcements/Timetable)
    if (oldVersion < 2) {
      final textType = 'TEXT NOT NULL';
      await db.execute('''
        CREATE TABLE IF NOT EXISTS Announcements (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sender_id INTEGER,
          sender_role $textType,
          title $textType,
          content $textType,
          date $textType,
          FOREIGN KEY (sender_id) REFERENCES Users (id)
        )
      ''');
    }

    // Upgrade from v2 (no Timetable)
    if (oldVersion < 3) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const intType = 'INTEGER NOT NULL';
      const textType = 'TEXT NOT NULL';
      await db.execute('''
        CREATE TABLE IF NOT EXISTS Timetable (
          id $idType,
          class_id $intType,
          subject_id $intType,
          day_of_week $textType,
          period_start $textType,
          period_end $textType,
          FOREIGN KEY (class_id) REFERENCES Classes (id),
          FOREIGN KEY (subject_id) REFERENCES Subjects (id)
        )
      ''');
    }

    // ⭐ FIX FOR THE "no such column: subject_id" ERROR (Upgrade from v3)
    if (oldVersion < 4) {
      // Add the missing subject_id column to the Attendance table
      await db.execute(
        'ALTER TABLE Attendance ADD COLUMN subject_id INTEGER DEFAULT 0;', // Setting a default value is safer
      );
      // NOTE: We cannot add the UNIQUE constraint or the FOREIGN KEY constraint easily
      // with ALTER TABLE ADD COLUMN in all SQLite versions, but adding the column
      // resolves the immediate crash.
    }
  }

  // --- Basic CRUD Operations ---
  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    return await db.insert(_userTableName, user, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> loginUser(String email, String passwordHash) async {
    final db = await instance.database;
    final res = await db.query(
      _userTableName,
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, passwordHash],
    );
    if (res.isNotEmpty) {
      return res.first;
    }
    return null;
  }

  // ===============================================
  // User Update and Delete Methods
  // ===============================================

  /// Updates an existing user record (used for name/email/url).
  Future<int> updateUser(int id, Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      _userTableName,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ⭐ Method to update only the user's password_hash
  Future<int> updatePassword(int userId, String newPasswordHash) async {
    final db = await database;
    return await db.update(
      _userTableName,
      {'password_hash': newPasswordHash},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Deletes a user record by ID.
  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      _userTableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===============================================
  // Generic CRUD Utilities
  // ===============================================

  /// Generic update utility used for Classes and Subjects.
  Future<int> update(String table, Map<String, dynamic> data, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: where,
      whereArgs: whereArgs,
      conflictAlgorithm: ConflictAlgorithm.rollback,
    );
  }

  /// Generic delete utility used for Classes and Subjects.
  Future<int> delete(String table, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  // --- Admin CRUD Operations ---
  Future<int> insertClass(Map<String, dynamic> classMap) async {
    final db = await instance.database;
    return await db.insert('Classes', classMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> insertSubject(Map<String, dynamic> subjectMap) async {
    final db = await instance.database;
    return await db.insert('Subjects', subjectMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ===============================================
  // CRUD for Timetable and Grades
  // ===============================================

  Future<int> insertTimetableEntry(Map<String, dynamic> entry) async {
    final db = await instance.database;
    return await db.insert('Timetable', entry, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Update Timetable Entry
  Future<int> updateTimetableEntry(int id, Map<String, dynamic> entry) async {
    final db = await instance.database;
    return await db.update(
      'Timetable',
      entry,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete Timetable Entry
  Future<int> deleteTimetableEntry(int id) async {
    final db = await instance.database;
    return await db.delete(
      'Timetable',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertGrade(Map<String, dynamic> gradeMap) async {
    final db = await instance.database;
    return await db.insert('Grades', gradeMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Queries an existing grade entry for a student/subject.
  Future<Map<String, dynamic>?> queryExistingGrade({
    required int studentId,
    required int subjectId,
  }) async {
    final db = await instance.database;
    final res = await db.query(
      'Grades',
      columns: ['id', 'score', 'max_score'], // Only need these for update/display
      where: 'student_id = ? AND subject_id = ?',
      whereArgs: [studentId, subjectId],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  /// Updates an existing grade record.
  Future<int> updateGrade(int gradeId, Map<String, dynamic> gradeMap) async {
    final db = await instance.database;
    return await db.update(
      'Grades',
      gradeMap,
      where: 'id = ?',
      whereArgs: [gradeId],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===============================================
  // Grades Queries
  // ===============================================

  /// Queries all grade entries for a specific subject ID.
  Future<List<Map<String, dynamic>>> queryGradesBySubject(int subjectId) async {
    final db = await database;
    return await db.query(
      'Grades', // Table name
      where: 'subject_id = ?',
      whereArgs: [subjectId],
    );
  }

  // ===============================================
  // ⭐ UPDATED: Attendance CRUD and Query Methods
  // ===============================================

  /// Inserts a new attendance record. Uses replace if you want to use it for updates.
  // Note: Expects 'student_id', 'date', 'status', and 'subject_id'
  Future<int> insertAttendanceEntry(Map<String, dynamic> entry) async {
    final db = await instance.database;
    return await db.insert('Attendance', entry, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Updates an existing attendance record by ID.
  Future<int> updateAttendanceEntry(int id, Map<String, dynamic> entry) async {
    final db = await instance.database;
    return await db.update(
      'Attendance',
      entry,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Queries a single attendance entry for a specific student on a specific date AND SUBJECT.
  Future<Map<String, dynamic>?> queryAttendanceByStudentAndDate({
    required int studentId,
    required String date, // Format: YYYY-MM-DD
    required int subjectId, // ⭐ NEW REQUIRED FIELD for period-wise uniqueness
  }) async {
    final db = await instance.database;
    final res = await db.query(
      'Attendance',
      // Added subject_id to the WHERE clause
      where: 'student_id = ? AND date = ? AND subject_id = ?',
      whereArgs: [studentId, date, subjectId],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  /// ⭐ CRITICAL METHOD: Queries all attendance for students in a class on a specific date AND SUBJECT.
  Future<List<Map<String, dynamic>>> queryAttendanceByClassAndDate({
    required int classId,
    required String date, // Format: YYYY-MM-DD
    required int subjectId, // ⭐ NEW REQUIRED FIELD to filter by period/subject
  }) async {
    final db = await database;

    // Joins Users and Attendance tables to get the student name and their status
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        A.id, A.student_id, A.date, A.status, A.subject_id,
        U.name AS student_name
      FROM Attendance A
      JOIN Users U ON A.student_id = U.id
      -- Added A.subject_id filter
      WHERE U.class_id = ? AND A.date = ? AND A.subject_id = ?
      ORDER BY U.name ASC
    ''', [classId, date, subjectId]);

    return result;
  }

  /// ⭐ UPDATED: Queries all attendance records for a single student (for history view), joining Subject name.
  Future<List<Map<String, dynamic>>> queryAttendanceByStudent(int studentId) async {
    final db = await instance.database;
    // Joining Attendance with Subjects to get the subject name
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        A.id, A.student_id, A.date, A.status, A.subject_id,
        S.name AS subject
      FROM Attendance A
      JOIN Subjects S ON A.subject_id = S.id
      WHERE A.student_id = ?
      ORDER BY A.date DESC, A.id DESC
    ''', [studentId]);

    return result;
  }


  // --- General Queries ---
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await instance.database;
    return await db.query(table);
  }

  Future<List<Map<String, dynamic>>> queryStudentsByClass(int classId) async {
    final db = await instance.database;
    return await db.query(
      _userTableName,
      where: 'role = ? AND class_id = ?',
      whereArgs: ['student', classId],
    );
  }

  // ===============================================
  // Teacher Assignment Queries
  // ===============================================

  Future<List<Map<String, dynamic>>> queryClassesByTeacher(int teacherId) async {
    final db = await instance.database;
    return await db.query(
      'Classes',
      where: 'class_teacher_id = ?',
      whereArgs: [teacherId],
    );
  }

  Future<List<Map<String, dynamic>>> querySubjectsByTeacher(int teacherId) async {
    final db = await instance.database;
    return await db.query(
      'Subjects',
      where: 'teacher_id = ?',
      whereArgs: [teacherId],
    );
  }

  // ===============================================
  // ADMIN/MANAGER DATA QUERIES
  // ===============================================

  /// Fetches all timetable entries, with associated Subject, Teacher, AND Class names for management view.
  Future<List<Map<String, dynamic>>> queryAllTimetableEntries() async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        T.id, T.class_id, T.subject_id, T.day_of_week, T.period_start, T.period_end,
        S.teacher_id,
        S.name AS subject_name,
        U.name AS teacher_name,
        C.name AS class_name
      FROM Timetable T
      LEFT JOIN Classes C ON T.class_id = C.id
      LEFT JOIN Subjects S ON T.subject_id = S.id
      LEFT JOIN Users U ON S.teacher_id = U.id
      ORDER BY C.name, T.day_of_week, T.period_start
    ''');

    // ⭐ DEBUG LINE ADDED FOR CONFIRMATION
    print('DB Helper: Raw timetable rows fetched: ${result.length}');

    return result;
  }

  // ===============================================
  // STUDENT DATA QUERIES
  // ===============================================

  // ⭐ NEW METHOD: Fetches the class name by its ID
  Future<Map<String, dynamic>?> queryClassNameById(int classId) async {
    final db = await instance.database;
    final res = await db.query(
      'Classes',
      columns: ['name'], // Only selecting the name
      where: 'id = ?',
      whereArgs: [classId],
    );
    if (res.isNotEmpty) {
      return res.first; // Returns {'name': '...'}
    }
    return null;
  }

  // Method to get the list of students for the Roster Viewer
  Future<List<Map<String, dynamic>>> getStudentsByClassId(int classId) async {
    final db = await instance.database;
    final results = await db.query(
      _userTableName,
      columns: ['id', 'name', 'class_id'],
      where: 'class_id = ? AND role = ?',
      whereArgs: [classId, 'student'],
      orderBy: 'name ASC',
    );
    return results;
  }

  /// Fetches timetable entries for a student's class, joining with Subjects and Teachers.
  Future<List<Map<String, dynamic>>> getTimetableByClassId(int classId) async {
    final db = await database;

    // NOTE: This query for students uses JOINs because if a class/subject is missing,
    // the timetable entry is genuinely invalid for the student's view.
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        T.id, T.class_id, T.subject_id, T.day_of_week, T.period_start, T.period_end,
        C.name AS class_name,
        S.teacher_id,
        S.name AS subject_name,
        U.name AS teacher_name
      FROM Timetable T
      JOIN Classes C ON T.class_id = C.id
      JOIN Subjects S ON T.subject_id = S.id
      JOIN Users U ON S.teacher_id = U.id
      WHERE T.class_id = ?
      ORDER BY T.day_of_week, T.period_start
    ''', [classId]);

    return result;
  }

  /// Fetches grades for a specific student, joining with Subjects.
  Future<List<Map<String, dynamic>>> getGradesByStudentId(int studentId) async {
    final db = await database;

    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT
        G.id, G.student_id, G.subject_id, G.score, G.max_score, G.date,
        S.name AS subject_name
      FROM Grades G
      JOIN Subjects S ON G.subject_id = S.id
      WHERE G.student_id = ?
      ORDER BY G.date DESC
    ''', [studentId]);

    return result;
  }
}