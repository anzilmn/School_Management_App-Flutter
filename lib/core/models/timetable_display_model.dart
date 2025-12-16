// lib/core/models/timetable_display_model.dart (FINAL UPDATE - NO CHANGE)

class TimetableDisplayModel {
  final int id;
  final int classId;
  final String className;
  final int subjectId; 
  final String subjectName;
  final int teacherId; // This field is required
  final String teacherName;
  final String dayOfWeek;
  final String periodStart;
  final String periodEnd;


  const TimetableDisplayModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.subjectId, 
    required this.subjectName,
    required this.teacherId, 
    required this.teacherName,
    required this.dayOfWeek,
    required this.periodStart,
    required this.periodEnd,
  });

  factory TimetableDisplayModel.fromMap(Map<String, dynamic> map) => TimetableDisplayModel(
        id: map['id'] as int,
        classId: map['class_id'] as int,
        className: map['class_name'] as String,
        subjectId: map['subject_id'] as int, 
        subjectName: map['subject_name'] as String,
        teacherId: map['teacher_id'] as int, // This line now receives the data!
        teacherName: map['teacher_name'] as String,
        dayOfWeek: map['day_of_week'] as String,
        periodStart: map['period_start'] as String,
        periodEnd: map['period_end'] as String,
      );
}