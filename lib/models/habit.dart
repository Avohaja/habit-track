import 'dart:convert';

class Habit {
  final String id;
  String name;
  String emoji;
  int colorIndex;
  String frequency; // 'daily', 'weekly'
  List<String> completedDates; // ISO date strings 'yyyy-MM-dd'
  DateTime createdAt;
  String? description;
  int targetDaysPerWeek;

  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    this.frequency = 'daily',
    List<String>? completedDates,
    DateTime? createdAt,
    this.description,
    this.targetDaysPerWeek = 7,
  })  : completedDates = completedDates ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool isCompletedOn(DateTime date) {
    final dateStr = _dateToString(date);
    return completedDates.contains(dateStr);
  }

  void toggleDate(DateTime date) {
    final dateStr = _dateToString(date);
    if (completedDates.contains(dateStr)) {
      completedDates.remove(dateStr);
    } else {
      completedDates.add(dateStr);
    }
  }

  int get currentStreak {
    int streak = 0;
    DateTime date = DateTime.now();
    while (isCompletedOn(date)) {
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreak {
    if (completedDates.isEmpty) return 0;
    final sorted = completedDates.map(_stringToDate).toList()..sort();
    int longest = 1;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return longest;
  }

  double completionRateLastMonth() {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    int completed = 0;
    for (int i = 0; i < 30; i++) {
      final date = thirtyDaysAgo.add(Duration(days: i));
      if (isCompletedOn(date)) completed++;
    }
    return completed / 30.0;
  }

  List<bool> lastSevenDays() {
    return List.generate(7, (i) {
      final date = DateTime.now().subtract(Duration(days: 6 - i));
      return isCompletedOn(date);
    });
  }

  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static DateTime _stringToDate(String str) {
    final parts = str.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'colorIndex': colorIndex,
        'frequency': frequency,
        'completedDates': completedDates,
        'createdAt': createdAt.toIso8601String(),
        'description': description,
        'targetDaysPerWeek': targetDaysPerWeek,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'],
        name: json['name'],
        emoji: json['emoji'],
        colorIndex: json['colorIndex'],
        frequency: json['frequency'] ?? 'daily',
        completedDates: List<String>.from(json['completedDates'] ?? []),
        createdAt: DateTime.parse(json['createdAt']),
        description: json['description'],
        targetDaysPerWeek: json['targetDaysPerWeek'] ?? 7,
      );
}
