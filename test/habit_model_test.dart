import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/habit.dart';

void main() {
  group('Habit Model Tests', () {
    test('Habit should correctly toggle completion status', () {
      final habit = Habit(
        id: '1',
        name: 'Test Habit',
        emoji: '🧪',
        colorIndex: 0,
      );

      final today = DateTime.now();

      expect(habit.isCompletedOn(today), false);

      habit.toggleDate(today);
      expect(habit.isCompletedOn(today), true);

      habit.toggleDate(today);
      expect(habit.isCompletedOn(today), false);
    });

    test('Habit should correctly calculate current streak', () {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      final twoDaysAgo = today.subtract(const Duration(days: 2));

      final habit = Habit(
        id: '2',
        name: 'Streak Habit',
        emoji: '🔥',
        colorIndex: 1,
        completedDates: [
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
          '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}',
          '${twoDaysAgo.year}-${twoDaysAgo.month.toString().padLeft(2, '0')}-${twoDaysAgo.day.toString().padLeft(2, '0')}',
        ],
      );

      expect(habit.currentStreak, 3);
    });

    test('Habit should correctly calculate longest streak', () {
      final habit = Habit(
        id: '3',
        name: 'Longest Streak Habit',
        emoji: '🏆',
        colorIndex: 2,
        completedDates: [
          '2023-01-01',
          '2023-01-02',
          '2023-01-03',
          '2023-01-05', // Gap
          '2023-01-06',
          '2023-01-07',
          '2023-01-08',
          '2023-01-09',
        ],
      );

      expect(habit.longestStreak, 5);
    });

    test('Habit should serialize to/from JSON correctly', () {
      final habit = Habit(
        id: '4',
        name: 'JSON Habit',
        emoji: '📦',
        colorIndex: 3,
        description: 'Testing JSON',
      );

      final json = habit.toJson();
      final fromJson = Habit.fromJson(json);

      expect(fromJson.id, habit.id);
      expect(fromJson.name, habit.name);
      expect(fromJson.description, habit.description);
    });
  });
}
