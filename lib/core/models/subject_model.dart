// lib/core/models/subject_model.dart
class SubjectModel {
  final int id;
  final String name;
  final int? teacherId; // Nullable if subject is not yet assigned
  
  // ⭐ FIX: Add the missing property required by the UI
  final String? teacherName;


  SubjectModel({
    required this.id,
    required this.name,
    this.teacherId,
    // ⭐ FIX: Include it in the constructor
    this.teacherName,
  });

  // Factory constructor to create a SubjectModel from a database map
  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'] as int,
      name: map['name'] as String,
      // Dart treats SQLite NULL as null, which is fine for the nullable int
      teacherId: map['teacher_id'] as int?,
      // ⭐ FIX: Map the teacher name if it exists in the joined data
      teacherName: map['teacher_name'] as String?,
    );
  }

  // Method to convert the model to a database map (for storage, name is ignored)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'teacher_id': teacherId,
    };
  }

  // Method for updating the model immutably
  SubjectModel copyWith({
    int? id,
    String? name,
    int? teacherId,
    // ⭐ FIX: Include it in copyWith
    String? teacherName,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      // If a new teacherId is provided, use it. If not, use the existing one.
      // If the existing one is null and the new one is explicitly passed as null, it stays null.
      teacherId: teacherId ?? this.teacherId,
      // ⭐ FIX: Include the teacher name
      teacherName: teacherName ?? this.teacherName,
    );
  }

  // Override toString for better logging/debugging
  @override
  String toString() {
    return 'SubjectModel(id: $id, name: $name, teacherId: $teacherId, teacherName: $teacherName)';
  }

  // Override equality operators for proper comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubjectModel &&
        other.id == id &&
        other.name == name &&
        other.teacherId == teacherId &&
        // ⭐ FIX: Include the new field in equality check
        other.teacherName == teacherName;
  }

  // Override hashCode for efficiency in sets and maps
  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ teacherId.hashCode ^ teacherName.hashCode;
}