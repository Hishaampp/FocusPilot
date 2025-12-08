import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final bool emailVerified;
  
  // Preferences
  final String? defaultCategory;
  final String? defaultPriority;
  final String? workHoursStart;
  final String? workHoursEnd;
  final String? timezone;
  final String theme;
  final bool notificationsEnabled;
  
  // Stats
  final int tasksCompleted;
  final int currentStreak;
  final int longestStreak;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.phoneNumber,
    required this.createdAt,
    required this.lastLoginAt,
    this.emailVerified = false,
    this.defaultCategory,
    this.defaultPriority,
    this.workHoursStart,
    this.workHoursEnd,
    this.timezone,
    this.theme = 'light',
    this.notificationsEnabled = true,
    this.tasksCompleted = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'phoneNumber': phoneNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'emailVerified': emailVerified,
      'defaultCategory': defaultCategory,
      'defaultPriority': defaultPriority,
      'workHoursStart': workHoursStart,
      'workHoursEnd': workHoursEnd,
      'timezone': timezone,
      'theme': theme,
      'notificationsEnabled': notificationsEnabled,
      'tasksCompleted': tasksCompleted,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      photoURL: json['photoURL'],
      phoneNumber: json['phoneNumber'],
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (json['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      emailVerified: json['emailVerified'] ?? false,
      defaultCategory: json['defaultCategory'],
      defaultPriority: json['defaultPriority'],
      workHoursStart: json['workHoursStart'],
      workHoursEnd: json['workHoursEnd'],
      timezone: json['timezone'],
      theme: json['theme'] ?? 'light',
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      tasksCompleted: json['tasksCompleted'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? emailVerified,
    String? defaultCategory,
    String? defaultPriority,
    String? workHoursStart,
    String? workHoursEnd,
    String? timezone,
    String? theme,
    bool? notificationsEnabled,
    int? tasksCompleted,
    int? currentStreak,
    int? longestStreak,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      emailVerified: emailVerified ?? this.emailVerified,
      defaultCategory: defaultCategory ?? this.defaultCategory,
      defaultPriority: defaultPriority ?? this.defaultPriority,
      workHoursStart: workHoursStart ?? this.workHoursStart,
      workHoursEnd: workHoursEnd ?? this.workHoursEnd,
      timezone: timezone ?? this.timezone,
      theme: theme ?? this.theme,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
    );
  }
}