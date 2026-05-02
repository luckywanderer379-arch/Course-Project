import 'package:cloud_firestore/cloud_firestore.dart';

class StudyTask {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  static const List<String> statuses = [
    'To Do',
    'In Progress',
    'Done',
  ];

  factory StudyTask.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data() ?? {};

    return StudyTask(
      id: document.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      deadline: _dateFromFirestore(data['deadline']),
      status: data['status'] ?? 'To Do',
      createdAt: _dateFromFirestore(data['createdAt']),
      updatedAt: _dateFromFirestore(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'deadline': Timestamp.fromDate(deadline),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  StudyTask copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    String? status,
    DateTime? updatedAt,
  }) {
    return StudyTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime _dateFromFirestore(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }
}