import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_task.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not signed in.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _tasksCollection {
    return _firestore.collection('users').doc(_userId).collection('tasks');
  }

  Stream<List<StudyTask>> watchTasks() {
    return _tasksCollection
        .orderBy('deadline')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((document) => StudyTask.fromFirestore(document))
          .toList(),
    );
  }

  Future<void> addTask({
    required String title,
    required String description,
    required DateTime deadline,
    required String status,
  }) async {
    final now = DateTime.now();

    final task = StudyTask(
      id: '',
      title: title,
      description: description,
      deadline: deadline,
      status: status,
      createdAt: now,
      updatedAt: now,
    );

    await _tasksCollection.add(task.toMap());
  }

  Future<void> updateTask(StudyTask task) async {
    await _tasksCollection.doc(task.id).update(task.toMap());
  }

  Future<void> markAsDone(String taskId) async {
    await _tasksCollection.doc(taskId).update({
      'status': 'Done',
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).delete();
  }
}