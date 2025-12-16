// lib/core/models/class_model.dart
class ClassModel {
  final int id;
  final String name;
  final int? classTeacherId; // Nullable if class is not yet assigned
  
  // ⭐ FIX: Add the missing property required by the UI
  final String? classTeacherName;

  ClassModel({
    required this.id,
    required this.name,
    this.classTeacherId,
    // ⭐ FIX: Include it in the constructor
    this.classTeacherName,
  });

  // Factory constructor to create a ClassModel from a database map
  // NOTE: This factory should only be used if the map ALREADY contains classTeacherName,
  // which implies the provider has handled the lookup.
  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'] as int,
      name: map['name'] as String,
      // Dart treats SQLite NULL as null, which is fine for the nullable int
      classTeacherId: map['class_teacher_id'] as int?,
      // ⭐ FIX: Map the teacher name if it exists in the joined data
      classTeacherName: map['class_teacher_name'] as String?,
    );
  }

  // Method to convert the model to a database map (for storage, name is ignored)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'class_teacher_id': classTeacherId,
    };
  }

  // Method for updating the model immutably
  ClassModel copyWith({
    int? id,
    String? name,
    int? classTeacherId,
    // ⭐ FIX: Include it in copyWith
    String? classTeacherName,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      classTeacherId: classTeacherId ?? this.classTeacherId,
      // ⭐ FIX: Include the teacher name
      classTeacherName: classTeacherName ?? this.classTeacherName,
    );
  }

  // Override toString for better logging/debugging
  @override
  String toString() {
    return 'ClassModel(id: $id, name: $name, classTeacherId: $classTeacherId, classTeacherName: $classTeacherName)';
  }

  // Override equality operators for proper comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClassModel &&
        other.id == id &&
        other.name == name &&
        other.classTeacherId == classTeacherId &&
        // ⭐ FIX: Include the new field in equality check
        other.classTeacherName == classTeacherName;
  }

  // Override hashCode for efficiency in sets and maps
  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ classTeacherId.hashCode ^ classTeacherName.hashCode;
}