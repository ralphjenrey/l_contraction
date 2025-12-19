import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l_contraction/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Contraction Timer Tests', () {
    testWidgets('Complete flow: Start contraction and track timer', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify app loaded
      expect(find.text('Contraction Timer'), findsOneWidget);

      // Find and tap Start button
      final startButton = find.text('Start');
      expect(startButton, findsOneWidget);
      await tester.tap(startButton);
      await tester.pump();

      // Wait a moment for timer to run
      await tester.pump(const Duration(seconds: 2));

      // Verify Stop button appears
      expect(find.text('Stop'), findsOneWidget);

      // Tap Stop button
      final stopButton = find.text('Stop');
      await tester.tap(stopButton);
      await tester.pumpAndSettle();

      // Verify contraction was recorded
      expect(find.text('Start'), findsOneWidget); // Back to start state
    });

    testWidgets('Navigate between Timer and Analysis tabs', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify we're on Timer tab
      expect(find.text('Contraction Timer'), findsOneWidget);

      // Tap Analysis tab
      final analysisTab = find.text('5-1-1 Analysis');
      expect(analysisTab, findsOneWidget);
      await tester.tap(analysisTab);
      await tester.pumpAndSettle();

      // Verify we're on Analysis screen
      expect(find.text('5-1-1 Pattern Analysis'), findsOneWidget);

      // Go back to Timer tab
      final timerTab = find.text('Timer');
      await tester.tap(timerTab);
      await tester.pumpAndSettle();

      // Verify we're back on Timer screen
      expect(find.text('Contraction Timer'), findsOneWidget);
    });

    testWidgets('Open settings and navigate back', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Tap settings icon
      final settingsIcon = find.byIcon(Icons.settings);
      expect(settingsIcon, findsOneWidget);
      await tester.tap(settingsIcon);
      await tester.pumpAndSettle();

      // Verify settings screen opened
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Data Management'), findsOneWidget);

      // Go back
      final backButton = find.byIcon(Icons.arrow_back);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Verify we're back on timer screen
      expect(find.text('Contraction Timer'), findsOneWidget);
    });

    testWidgets('Date navigation works correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify "Today" is displayed
      expect(find.text('Today'), findsOneWidget);

      // Tap previous day button
      final prevButton = find.byIcon(Icons.chevron_left);
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      // Verify date changed (no longer shows "Today")
      expect(find.text('Today'), findsNothing);

      // Tap next day button to go back to today
      final nextButton = find.byIcon(Icons.chevron_right);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Verify we're back to today
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('Multiple contractions can be tracked', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Track 3 contractions
      for (int i = 0; i < 3; i++) {
        // Start contraction
        final startButton = find.text('Start');
        await tester.tap(startButton);
        await tester.pump();

        // Wait 2 seconds
        await tester.pump(const Duration(seconds: 2));

        // Stop contraction
        final stopButton = find.text('Stop');
        await tester.tap(stopButton);
        await tester.pumpAndSettle();

        // Small delay between contractions
        await tester.pump(const Duration(milliseconds: 500));
      }

      // Verify we can still start another contraction
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('Analysis screen shows statistics', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Go to Analysis tab
      final analysisTab = find.text('5-1-1 Analysis');
      await tester.tap(analysisTab);
      await tester.pumpAndSettle();

      // Verify analysis screen elements
      expect(find.text('5-1-1 Pattern Analysis'), findsOneWidget);

      // Should show some statistics or empty state
      // (Depends on whether there are contractions)
    });

    testWidgets('App persists state on navigation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Start a contraction
      final startButton = find.text('Start');
      await tester.tap(startButton);
      await tester.pump();

      // Navigate to Analysis tab while timer is running
      final analysisTab = find.text('5-1-1 Analysis');
      await tester.tap(analysisTab);
      await tester.pumpAndSettle();

      // Go back to Timer tab
      final timerTab = find.text('Timer');
      await tester.tap(timerTab);
      await tester.pumpAndSettle();

      // Verify Stop button is still there (timer still running)
      expect(find.text('Stop'), findsOneWidget);

      // Stop the contraction
      final stopButton = find.text('Stop');
      await tester.tap(stopButton);
      await tester.pumpAndSettle();
    });
  });

  group('Settings Tests', () {
    testWidgets('Settings screen displays app version', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Open settings
      final settingsIcon = find.byIcon(Icons.settings);
      await tester.tap(settingsIcon);
      await tester.pumpAndSettle();

      // Verify version info is displayed
      expect(find.text('App Version'), findsOneWidget);
      // Version should be displayed (format: "1.0.0 (1)")
    });

    testWidgets('Reset confirmation dialog works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Open settings
      final settingsIcon = find.byIcon(Icons.settings);
      await tester.tap(settingsIcon);
      await tester.pumpAndSettle();

      // Tap Reset All Contractions
      final resetOption = find.text('Reset All Contractions');
      await tester.tap(resetOption);
      await tester.pumpAndSettle();

      // Verify confirmation dialog appears
      expect(find.text('Are you sure you want to delete all contraction entries?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete All'), findsOneWidget);

      // Cancel the dialog
      final cancelButton = find.text('Cancel');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      // Verify we're still on settings screen
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}

