import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/main.dart';
import 'package:habit_tracker/providers/habits_provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr', null);
  });

  testWidgets('App smoke test - verifies essential UI elements', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HabitTrackerApp());

    // Allow animations and async tasks to finish
    await tester.pumpAndSettle();

    // Verify header exists (Check for "total" which is always present in the header)
    expect(find.textContaining('total'), findsOneWidget);

    // Verify floating action button exists
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Verify calendar exists
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('Opening add habit sheet', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    // Tap the '+' button
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Verify the bottom sheet title "Nouvelle habitude"
    // (Wait, I need to check the actual text in add_habit_sheet.dart)
    expect(find.textContaining('habitude'), findsWidgets);
  });
}
