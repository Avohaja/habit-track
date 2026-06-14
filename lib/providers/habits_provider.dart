import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';

class HabitsProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  final _uuid = const Uuid();
  bool _isLoading = true;

  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading;

  HabitsProvider() {
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('habits');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _habits = decoded.map((e) => Habit.fromJson(e)).toList();
    } else {
      // Default sample habits
      _habits = [
        Habit(
          id: _uuid.v4(),
          name: 'Méditation',
          emoji: '🧘',
          colorIndex: 5,
          description: '10 minutes de pleine conscience',
          completedDates: _sampleDates(20),
        ),
        Habit(
          id: _uuid.v4(),
          name: 'Exercice',
          emoji: '💪',
          colorIndex: 2,
          description: 'Cardio ou musculation',
          completedDates: _sampleDates(15),
        ),
        Habit(
          id: _uuid.v4(),
          name: 'Lecture',
          emoji: '📚',
          colorIndex: 6,
          description: '30 pages par jour',
          completedDates: _sampleDates(25),
        ),
        Habit(
          id: _uuid.v4(),
          name: 'Eau',
          emoji: '💧',
          colorIndex: 4,
          description: 'Boire 2L d\'eau',
          completedDates: _sampleDates(28),
        ),
      ];
    }
    _isLoading = false;
    notifyListeners();
  }

  List<String> _sampleDates(int count) {
    final now = DateTime.now();
    final dates = <String>[];
    for (int i = 0; i < count; i++) {
      if (i % 4 != 3) { // skip some days for realism
        final date = now.subtract(Duration(days: i));
        dates.add('${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}');
      }
    }
    return dates;
  }

  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('habits', jsonEncode(_habits.map((h) => h.toJson()).toList()));
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
    String? description,
  }) {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      emoji: emoji,
      colorIndex: colorIndex,
      description: description,
    );
    _habits.add(habit);
    _saveHabits();
    notifyListeners();
  }

  void toggleHabit(String id, DateTime date) {
    final habit = _habits.firstWhere((h) => h.id == id);
    habit.toggleDate(date);
    _saveHabits();
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _saveHabits();
    notifyListeners();
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index != -1) {
      _habits[index] = updated;
      _saveHabits();
      notifyListeners();
    }
  }

  int totalCompletionsOn(DateTime date) {
    return _habits.where((h) => h.isCompletedOn(date)).length;
  }

  double completionRateOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return totalCompletionsOn(date) / _habits.length;
  }

  int get totalCompletionsToday {
    return totalCompletionsOn(DateTime.now());
  }

  double get todayCompletionRate {
    return completionRateOn(DateTime.now());
  }

  int get longestStreakOverall {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.longestStreak).reduce((a, b) => a > b ? a : b);
  }
}
