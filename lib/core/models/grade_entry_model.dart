// lib/core/models/grade_entry_model.dart (FINAL, FIXED VERSION)
class GradeEntryFields {
 static const String gradeId = 'id'; 
 static const String studentId = 'student_id';
 static const String subjectId = 'subject_id';
 static const String score = 'score';
 static const String maxScore = 'max_score';
static const String date = 'date';
 static const String subjectName = 'subject_name'; 
}

class GradeEntry {
 final int gradeId; 
 final int studentId; 
 final int subjectId;
 final String subjectName; 
 final int score;
 final int maxScore;
 final String date;

 const GradeEntry({
 required this.gradeId,
 required this.studentId,
 required this.subjectId,
 required this.subjectName,
 required this.score,
 required this.maxScore,
 required this.date,
 });
 
 double get percentage => maxScore > 0 ? (score / maxScore) * 100.0 : 0.0;

 factory GradeEntry.fromMap(Map<String, dynamic> map) {
 // ⭐ THE CRITICAL FIX: Read as num, then convert to int.
 final int scoreInt = (map[GradeEntryFields.score] as num? ?? 0).toInt();
 final int maxScoreInt = (map[GradeEntryFields.maxScore] as num? ?? 1).toInt();
 
 return GradeEntry(
 gradeId: map[GradeEntryFields.gradeId] as int? ?? 0, 
 studentId: map[GradeEntryFields.studentId] as int? ?? 0,
 subjectId: map[GradeEntryFields.subjectId] as int? ?? 0,
 
 score: scoreInt,
 maxScore: maxScoreInt,

subjectName: map[GradeEntryFields.subjectName] as String? ?? 'Unknown Subject', 
 date: map[GradeEntryFields.date] as String? ?? 'N/A Date',
 );
 }
}