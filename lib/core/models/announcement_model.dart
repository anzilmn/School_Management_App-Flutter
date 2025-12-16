// lib/core/models/announcement_model.dart

class Announcement {
  final int id;
  final int senderId;
  final String senderRole; // e.g., 'admin', 'teacher'
  final String title;
  final String content;
  final String date;

  const Announcement({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.title,
    required this.content,
    required this.date,
  });

  factory Announcement.fromMap(Map<String, dynamic> map) {
    return Announcement(
      id: map['id'] as int,
      senderId: map['sender_id'] as int,
      senderRole: map['sender_role'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      date: map['date'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sender_id': senderId,
      'sender_role': senderRole,
      'title': title,
      'content': content,
      'date': date,
    };
  }
}