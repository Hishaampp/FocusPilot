import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
import '../services/firebase_service.dart';
import 'dart:async';

class TaskController extends ChangeNotifier {
  final FirebaseService _firebaseService;
  List<Task> _tasks = [];
  StreamSubscription<List<Task>>? _tasksSubscription;
  StreamSubscription<User?>? _authSubscription;
  bool _isLoading = false;
  String? _error;

  TaskController({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService() {
    _initializeAuthListener();
  }

  // Getters
  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize auth state listener
  void _initializeAuthListener() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (User? user) {
        if (user != null) {
          // User logged in - start listening to tasks
          _firebaseService.setUserId(user.uid);
          print('✅ TaskController initialized for user: ${user.uid}');
          _listenToTasks();
        } else {
          // User logged out - cleanup
          print('✅ User logged out - cleaning up listeners');
          _cancelTasksListener();
          _clearTasks();
        }
      },
      onError: (error) {
        print('❌ Auth state error: $error');
        _error = 'Authentication error: $error';
        notifyListeners();
      },
    );
  }

  /// Cancel tasks listener
  void _cancelTasksListener() {
    _tasksSubscription?.cancel();
    _tasksSubscription = null;
  }

  /// Clear tasks from memory
  void _clearTasks() {
    _tasks = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // Get tasks for today
  List<Task> get tasksToday {
    final today = DateTime.now();
    return _tasks.where((task) {
      return task.createdAt.year == today.year &&
          task.createdAt.month == today.month &&
          task.createdAt.day == today.day;
    }).toList();
  }

  // Get completed tasks count for today
  int get tasksCompletedToday {
    final today = DateTime.now();
    return _tasks.where((task) {
      return task.isCompleted &&
          task.createdAt.year == today.year &&
          task.createdAt.month == today.month &&
          task.createdAt.day == today.day;
    }).length;
  }

  // Get total tasks count for today
  int get totalTasksToday {
    final today = DateTime.now();
    return _tasks.where((task) {
      return task.createdAt.year == today.year &&
          task.createdAt.month == today.month &&
          task.createdAt.day == today.day;
    }).length;
  }

  // Get completed tasks
  List<Task> get completedTasks {
    return _tasks.where((task) => task.isCompleted).toList();
  }

  // Get pending tasks
  List<Task> get pendingTasks {
    return _tasks.where((task) => !task.isCompleted).toList();
  }

  /// Start listening to Firebase tasks stream
  void _listenToTasks() {
    // Cancel any existing subscription first
    _cancelTasksListener();

    _isLoading = true;
    _error = null;
    notifyListeners();

    _tasksSubscription = _firebaseService.getTasks().listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        // Check if it's a permission error (user logged out)
        if (error.toString().contains('permission-denied')) {
          print('⚠️ Permission denied - user may have logged out');
          _cancelTasksListener();
          _clearTasks();
        } else {
          _error = error.toString();
          _isLoading = false;
          notifyListeners();
          print('❌ Error listening to tasks: $error');
        }
      },
    );
  }

  /// Add a new task (saves to Firebase)
  Future<void> addTask(Task task) async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Add to Firebase (will automatically update via stream)
      final docId = await _firebaseService.addTask(task);
      
      print('✅ Task added with ID: $docId');
    } catch (e) {
      _error = 'Failed to add task: $e';
      notifyListeners();
      print('❌ Error adding task: $e');
      rethrow;
    }
  }

  /// Update an existing task (saves to Firebase)
  Future<void> updateTask(Task updatedTask) async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Update in Firebase (will automatically update via stream)
      await _firebaseService.updateTask(updatedTask);
      
      print('✅ Task updated: ${updatedTask.id}');
    } catch (e) {
      _error = 'Failed to update task: $e';
      notifyListeners();
      print('❌ Error updating task: $e');
      rethrow;
    }
  }

  /// Delete a task (removes from Firebase)
  Future<void> deleteTask(String taskId) async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Delete from Firebase (will automatically update via stream)
      await _firebaseService.deleteTask(taskId);
      
      print('✅ Task deleted: $taskId');
    } catch (e) {
      _error = 'Failed to delete task: $e';
      notifyListeners();
      print('❌ Error deleting task: $e');
      rethrow;
    }
  }

  /// Toggle task completion (updates Firebase)
  Future<void> toggleTaskCompletion(String taskId) async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      final task = _tasks.firstWhere((t) => t.id == taskId);
      await _firebaseService.toggleComplete(taskId, task.isCompleted);
      
      print('✅ Task completion toggled: $taskId');
    } catch (e) {
      _error = 'Failed to toggle task: $e';
      notifyListeners();
      print('❌ Error toggling task: $e');
      rethrow;
    }
  }

  /// Delete all completed tasks
  Future<void> deleteCompletedTasks() async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      await _firebaseService.deleteCompletedTasks();
      print('✅ Deleted all completed tasks');
    } catch (e) {
      _error = 'Failed to delete completed tasks: $e';
      notifyListeners();
      print('❌ Error deleting completed tasks: $e');
      rethrow;
    }
  }

  /// Get tasks by category
  Future<List<Task>> getTasksByCategory(TaskCategory category) async {
    try {
      return _tasks.where((task) => task.category == category).toList();
    } catch (e) {
      print('❌ Error getting tasks by category: $e');
      rethrow;
    }
  }

  /// Get tasks by priority
  Future<List<Task>> getTasksByPriority(TaskPriority priority) async {
    try {
      return _tasks.where((task) => task.priority == priority).toList();
    } catch (e) {
      print('❌ Error getting tasks by priority: $e');
      rethrow;
    }
  }

  /// Clear all tasks (use with caution!)
  Future<void> clearAllTasks() async {
    try {
      _error = null;
      
      // Check if user is authenticated
      if (FirebaseAuth.instance.currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      await _firebaseService.clearAllTasks();
      print('✅ All tasks cleared');
    } catch (e) {
      _error = 'Failed to clear tasks: $e';
      notifyListeners();
      print('❌ Error clearing tasks: $e');
      rethrow;
    }
  }

  /// Refresh tasks manually
  void refresh() {
    if (FirebaseAuth.instance.currentUser != null) {
      _listenToTasks();
    }
  }

  /// Stop listening to Firebase (cleanup)
  @override
  void dispose() {
    print('🧹 Cleaning up TaskController');
    _cancelTasksListener();
    _authSubscription?.cancel();
    super.dispose();
  }
}