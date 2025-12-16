// lib/core/models/student_list_item_model.dart

class StudentListItemModel {
  final int id;
  final String name;
  final int classId; // For confirmation/debugging

  const StudentListItemModel({
    required this.id,
    required this.name,
    required this.classId,
  });

  // Factory constructor to convert a Map (from the database) into the model
  // This assumes the database query (in the provider) only pulls these safe fields.
  factory StudentListItemModel.fromMap(Map<String, dynamic> map) {
    return StudentListItemModel(
      id: map['id'] as int,
      name: map['name'] as String,
      classId: map['class_id'] as int,
    );
  }

  // A helper method for sorting by name, if needed
  int compareByName(StudentListItemModel other) {
    return name.compareTo(other.name);
  }
}