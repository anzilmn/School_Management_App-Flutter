class AttendanceRecord {
  final int id;
  final int studentId;
  final String date;   // Date of the attendance record (YYYY-MM-DD)
  final String status; // e.g., 'Present', 'Absent', 'Late'
  final String subject; // Optional: Subject/Period Name

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
    required this.subject,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'] as int,
      studentId: map['student_id'] as int,
      date: map['date'] as String,
      status: map['status'] as String,
      subject: map['subject'] as String? ?? 'N/A',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'date': date,
      'status': status,
      'subject': subject,
    };
  }
}