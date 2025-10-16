import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double baselineWPM;

  @HiveField(2)
  double currentWPM;

  @HiveField(3)
  double improvementPercentage;

  @HiveField(4)
  bool isPremium;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime lastActiveAt;

  @HiveField(7)
  int streakDays;

  @HiveField(8)
  int totalExercisesCompleted;

  @HiveField(9)
  bool isGuest;

  User({
    required this.id,
    required this.baselineWPM,
    required this.currentWPM,
    required this.improvementPercentage,
    required this.isPremium,
    required this.createdAt,
    required this.lastActiveAt,
    this.streakDays = 0,
    this.totalExercisesCompleted = 0,
    this.isGuest = false,
  });

  factory User.createNew() {
    final now = DateTime.now();
    return User(
      id: now.millisecondsSinceEpoch.toString(),
      baselineWPM: 0.0,
      currentWPM: 0.0,
      improvementPercentage: 0.0,
      isPremium: false,
      createdAt: now,
      lastActiveAt: now,
      isGuest: false,
    );
  }

  factory User.createGuest() {
    final now = DateTime.now();
    return User(
      id: 'guest_${now.millisecondsSinceEpoch}',
      baselineWPM: 0.0,
      currentWPM: 0.0,
      improvementPercentage: 0.0,
      isPremium: false,
      createdAt: now,
      lastActiveAt: now,
      isGuest: true,
    );
  }

  void updateWPM(double newWPM) {
    currentWPM = newWPM;
    if (baselineWPM > 0) {
      improvementPercentage = ((newWPM - baselineWPM) / baselineWPM) * 100;
    }
    lastActiveAt = DateTime.now();
    _updateStreak();
  }

  void incrementStreak() {
    streakDays++;
  }

  void resetStreak() {
    streakDays = 0;
  }

  void completeExercise() {
    totalExercisesCompleted++;
    lastActiveAt = DateTime.now();
    _updateStreak();
  }

  /// Manually increment streak for daily activities
  void incrementDailyStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActiveDate = DateTime(lastActiveAt.year, lastActiveAt.month, lastActiveAt.day);
    
    final daysDifference = today.difference(lastActiveDate).inDays;
    
    print('🔥 STREAK DEBUG: Days difference: $daysDifference');
    print('🔥 STREAK DEBUG: Current streak: $streakDays');
    print('🔥 STREAK DEBUG: Last active: $lastActiveDate');
    print('🔥 STREAK DEBUG: Today: $today');
    
    if (daysDifference == 0) {
      // Same day - no change to streak
      print('🔥 STREAK DEBUG: Same day - no change');
      return;
    } else if (daysDifference == 1) {
      // Next day - increment streak
      if (streakDays == 0) {
        streakDays = 1;
        print('🔥 STREAK DEBUG: First day - streak set to 1');
      } else {
        streakDays++;
        print('🔥 STREAK DEBUG: Consecutive day - streak incremented to $streakDays');
      }
      lastActiveAt = now;
    } else {
      // More than 1 day gap or first time - start/restart streak
      print('🔥 STREAK DEBUG: Gap detected ($daysDifference days) - streak reset to 1');
      streakDays = 1;
      lastActiveAt = now;
    }
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActiveDate = DateTime(lastActiveAt.year, lastActiveAt.month, lastActiveAt.day);
    
    // Calculate days difference
    final daysDifference = today.difference(lastActiveDate).inDays;
    
    if (daysDifference == 0) {
      // Same day - no change to streak
      return;
    } else if (daysDifference == 1) {
      // Next day - increment streak
      if (streakDays == 0) {
        streakDays = 1; // First day
      } else {
        streakDays++;
      }
    } else {
      // More than 1 day gap - reset streak
      streakDays = 1;
    }
  }

  /// Check and update streak when app starts
  void checkStreakOnAppStart() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActiveDate = DateTime(lastActiveAt.year, lastActiveAt.month, lastActiveAt.day);
    
    final daysDifference = today.difference(lastActiveDate).inDays;
    
    print('✅ CHECK STREAK: Days difference: $daysDifference');
    print('✅ CHECK STREAK: Current streak before check: $streakDays');
    
    if (daysDifference == 0) {
      // Same day - no change to streak
      print('✅ CHECK STREAK: Same day - no change');
      return;
    } else if (daysDifference == 1) {
      // New day - do not increment on app start without an activity
      // Streak will be incremented when a valid activity occurs today
      print('✅ CHECK STREAK: Next day - waiting for activity to increment');
      return;
    } else if (daysDifference > 1) {
      // More than 1 day gap - reset streak (no activity yet today)
      print('✅ CHECK STREAK: Gap > 1 day - resetting streak to 0');
      streakDays = 0;
    }
  }
}

