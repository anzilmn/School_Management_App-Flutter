// lib/models/attendance.dart

class Attendance {
  final int? id; // Null for new entries
  final int studentId;
  final String date; // YYYY-MM-DD format is recommended
  final String status; // e.g., 'Present', 'Absent', 'Late'

  // Constructor
  const Attendance({
    this.id,
    required this.studentId,
    required this.date,
    required this.status,
  });

  // Convert an Attendance object into a Map for the database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'date': date,
      'status': status,
    };
  }

  // Create an Attendance object from a Map (retrieved from the database)
  static Attendance fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      date: map['date'] as String,
      status: map['status'] as String,
    );
  }
}