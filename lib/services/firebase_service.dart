import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'tasks';
  String? _userId;

  FirebaseService({String? userId}) : _userId = userId;

  void setUserId(String userId) {
    _userId = userId;
  }

  CollectionReference get _tasksCollection {
    if (_userId != null) {
      return _firestore
          .collection('users')
          .doc(_userId)
          .collection(_collectionName);
    } else {
      return _firestore.collection(_collectionName);
    }
  }

  /// Add a new task
  Future<String> addTask(Task task) async {
    try {
      final taskData = task.toJson();
      taskData['createdAtServer'] = FieldValue.serverTimestamp();
      taskData['updatedAt'] = FieldValue.serverTimestamp();

      final docRef = await _tasksCollection.add(taskData);
      print('✅ Task added: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding task: $e');
      rethrow;
    }
  }

  /// Get all tasks as a stream
  Stream<List<Task>> getTasks() {
    return _tasksCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromJson(data, doc.id);
      }).toList();
    });
  }

  /// Update a task
  Future<void> updateTask(Task task) async {
    try {
      final data = task.toJson();
      data.remove('id');
      data['updatedAt'] = FieldValue.serverTimestamp();

      await _tasksCollection.doc(task.id).update(data);
      print('✅ Task updated: ${task.id}');
    } catch (e) {
      print('❌ Error updating task: $e');
      rethrow;
    }
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    try {
      await _tasksCollection.doc(taskId).delete();
      print('✅ Task deleted: $taskId');
    } catch (e) {
      print('❌ Error deleting task: $e');
      rethrow;
    }
  }

  /// Toggle task completion
  Future<void> toggleComplete(String taskId, bool currentStatus) async {
    try {
      await _tasksCollection.doc(taskId).update({
        'isCompleted': !currentStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Task completion toggled: $taskId');
    } catch (e) {
      print('❌ Error toggling task: $e');
      rethrow;
    }
  }

  /// Delete all completed tasks
  Future<void> deleteCompletedTasks() async {
    try {
      final snapshot = await _tasksCollection
          .where('isCompleted', isEqualTo: true)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      print('✅ Deleted ${snapshot.docs.length} completed tasks');
    } catch (e) {
      print('❌ Error deleting completed tasks: $e');
      rethrow;
    }
  }

  /// Get tasks by category
  Stream<List<Task>> getTasksByCategory(TaskCategory category) {
    return _tasksCollection
        .where('category', isEqualTo: category.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromJson(data, doc.id);
      }).toList();
    });
  }

  /// Get tasks by priority
  Stream<List<Task>> getTasksByPriority(TaskPriority priority) {
    return _tasksCollection
        .where('priority', isEqualTo: priority.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromJson(data, doc.id);
      }).toList();
    });
  }

  /// Get tasks due today
  Stream<List<Task>> getTasksDueToday() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _tasksCollection
        .where('dueDate', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .where('dueDate', isLessThanOrEqualTo: endOfDay.toIso8601String())
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromJson(data, doc.id);
      }).toList();
    });
  }

  /// Get overdue tasks
  Stream<List<Task>> getOverdueTasks() {
    final now = DateTime.now();
    return _tasksCollection
        .where('isCompleted', isEqualTo: false)
        .where('dueDate', isLessThan: now.toIso8601String())
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task.fromJson(data, doc.id);
      }).toList();
    });
  }

  /// Clear all tasks
  Future<void> clearAllTasks() async {
    try {
      final snapshot = await _tasksCollection.get();
      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      print('✅ Cleared all tasks');
    } catch (e) {
      print('❌ Error clearing tasks: $e');
      rethrow;
    }
  }
}
