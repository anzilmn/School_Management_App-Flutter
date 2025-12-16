// lib/core/models/user_model.dart (FINAL UPDATE with Profile Picture URL)

class UserFields {
  static final List<String> values = [
    id, name, email, passwordHash, role, classId, className, profilePicUrl // ⭐ profilePicUrl added
  ];
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String passwordHash = 'password_hash'; 
  static const String role = 'role';
  static const String classId = 'class_id';
  static const String className = 'class_name'; 
  static const String profilePicUrl = 'profile_pic_url'; // ⭐ NEW FIELD KEY
}

class UserModel {
  // All user properties are final, ensuring immutability.
  final int? id;
  final String name;
  final String email;
  final String role; // 'admin', 'teacher', 'student'
  final int? classId; 
  final String? className; 
  final String? passwordHash; 
  final String? profilePicUrl; // ⭐ NEW: Field to store network image URL

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.classId,
    this.className,
    this.passwordHash,
    this.profilePicUrl, // ⭐ ADDED to constructor
  });

  // Convert a map (from database) to a UserModel object
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map[UserFields.id] as int?,
        name: map[UserFields.name] as String,
        email: map[UserFields.email] as String,
        role: map[UserFields.role] as String,
        classId: map[UserFields.classId] as int?,
        className: map[UserFields.className] as String?, 
        passwordHash: map[UserFields.passwordHash] as String?,
        profilePicUrl: map[UserFields.profilePicUrl] as String?, // ⭐ MAPPED HERE
      );

  // Convert a UserModel object to a map (for database insertion/update)
  Map<String, dynamic> toMap() => {
        if (id != null) UserFields.id: id,
        UserFields.name: name,
        UserFields.email: email,
        UserFields.role: role,
        UserFields.classId: classId,
        
        if (className != null) UserFields.className: className, 
        if (passwordHash != null) UserFields.passwordHash: passwordHash,
        if (profilePicUrl != null) UserFields.profilePicUrl: profilePicUrl, // ⭐ MAPPED HERE
      };

  // Allows creating a new UserModel instance by copying existing values
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    int? classId,
    String? className, 
    String? passwordHash, 
    String? profilePicUrl, // ⭐ ADDED to copyWith parameter
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      passwordHash: passwordHash ?? this.passwordHash,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl, // ⭐ COPIED HERE
    );
  }
}