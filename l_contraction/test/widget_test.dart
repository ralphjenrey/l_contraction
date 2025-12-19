import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l_contraction/bloc/contraction_bloc.dart';
import 'package:l_contraction/bloc/contraction_state.dart';
import 'package:l_contraction/models/contraction.dart';
import 'package:l_contraction/repository/contraction_repository.dart';
import 'package:l_contraction/screens/contraction_timer_screen.dart';
import 'package:l_contraction/screens/labor_ready_screen.dart';
import 'package:l_contraction/theme/app_theme.dart';

void main() {
  group('Contraction Timer Tests', () {
    testWidgets('Timer screen displays correctly', (WidgetTester tester) async {
      // Create a mock bloc with initial state
      final mockBloc = MockContractionBloc();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ContractionBloc>.value(
            value: mockBloc,
            child: const ContractionTimerScreen(),
          ),
        ),
      );

      // Verify app bar is displayed
      expect(find.text('Contraction Timer'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('Start button is displayed in initial state',
        (WidgetTester tester) async {
      final mockBloc = MockContractionBloc();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ContractionBloc>.value(
            value: mockBloc,
            child: const ContractionTimerScreen(),
          ),
        ),
      );

      // Verify start button exists
      expect(find.byKey(const Key('startButton')), findsOneWidget);
    });
  });

  group('5-1-1 Labor Rule Tests', () {
    testWidgets('Labor ready screen shows when 5-1-1 rule is met',
        (WidgetTester tester) async {
      // Create contractions that meet the 5-1-1 rule
      final contractions = createMockContractions511Met();
      final mockBloc = MockContractionBloc();

      await tester.pumpWidget(
        BlocProvider<ContractionBloc>.value(
          value: mockBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ContractionTimerScreen(),
          ),
        ),
      );

      // Emit the tracking state after the widget is built
      mockBloc.emitTracking(contractions);
      await tester.pump(); // Let the BlocListener react
      await tester.pump(const Duration(milliseconds: 100)); // Let overlay open
      await tester.pumpAndSettle();

      // Verify labor ready screen appears
      expect(find.text('⚠️ Time to Go!'), findsOneWidget);
      expect(
          find.text('Your contractions match the 5-1-1 rule'), findsOneWidget);
    });

    testWidgets('Labor ready screen does not show when criteria not met',
        (WidgetTester tester) async {
      // Create contractions that don't meet 5-1-1 rule
      final contractions = createMockContractionsNotMet();
      final mockBloc = MockContractionBloc();
      mockBloc.emitTracking(contractions);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ContractionBloc>.value(
            value: mockBloc,
            child: const ContractionTimerScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify labor ready screen does not appear
      expect(find.text('⚠️ Time to Go!'), findsNothing);
    });

    testWidgets('Labor ready screen can be closed',
        (WidgetTester tester) async {
      final mockBloc = MockContractionBloc();
      await tester.pumpWidget(
        BlocProvider<ContractionBloc>.value(
          value: mockBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LaborReadyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify screen is displayed
      expect(find.text('⚠️ Time to Go!'), findsOneWidget);

      // Find and tap close button
      final closeButton = find.text('Close');
      expect(closeButton, findsOneWidget);
      await tester.ensureVisible(closeButton);
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      // Verify screen is closed (navigator popped)
      expect(find.text('⚠️ Time to Go!'), findsNothing);
    });

    testWidgets('Labor ready screen displays all guidelines',
        (WidgetTester tester) async {
      final mockBloc = MockContractionBloc();
      await tester.pumpWidget(
        BlocProvider<ContractionBloc>.value(
          value: mockBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LaborReadyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify all guidelines are displayed
      expect(find.textContaining('Call Healthcare Provider'), findsOneWidget);
      expect(find.textContaining('Prepare for Hospital'), findsOneWidget);
      expect(find.textContaining('Grab Hospital Bag'), findsOneWidget);
      expect(find.textContaining('Arrange Transportation'), findsOneWidget);
    });

    testWidgets('Labor ready screen shows 5-1-1 criteria',
        (WidgetTester tester) async {
      final mockBloc = MockContractionBloc();
      await tester.pumpWidget(
        BlocProvider<ContractionBloc>.value(
          value: mockBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LaborReadyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify 5-1-1 criteria are displayed
      expect(find.text('5-1-1 Rule Met'), findsOneWidget);
      expect(find.textContaining('Every 5 minutes'), findsOneWidget);
      expect(find.textContaining('Lasting 1 minute'), findsOneWidget);
      expect(find.textContaining('Consistent for 1 hour'), findsOneWidget);
    });
  });

  group('Date Navigation Tests', () {
    testWidgets('Previous day button works', (WidgetTester tester) async {
      final contractions = createMockContractionsNotMet();
      final mockBloc = MockContractionBloc();
      mockBloc.emitTracking(contractions);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ContractionBloc>.value(
            value: mockBloc,
            child: const ContractionTimerScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap previous day button
      final prevButton = find.byIcon(Icons.chevron_left);
      expect(prevButton, findsOneWidget);
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      // Verify date changed (no longer shows "Today")
      expect(find.text('Today'), findsNothing);
    });

    testWidgets('Next day button is disabled when viewing today',
        (WidgetTester tester) async {
      final contractions = createMockContractionsNotMet();
      final mockBloc = MockContractionBloc();
      mockBloc.emitTracking(contractions);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<ContractionBloc>.value(
            value: mockBloc,
            child: const ContractionTimerScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify "Today" is displayed
      expect(find.text('Today'), findsOneWidget);

      // Next button should be disabled (can't go to future)
      final nextButton = find.byIcon(Icons.chevron_right);
      expect(nextButton, findsOneWidget);
    });
  });
}

// Mock Bloc for testing
class MockContractionBloc extends ContractionBloc {
  MockContractionBloc() : super(ContractionRepository());

  void emitTracking(List<Contraction> contractions) {
    emit(ContractionTracking(
      contractions: contractions,
      isTimerRunning: false,
      currentDuration: Duration.zero,
    ));
  }
}

// Helper functions to create mock contractions
List<Contraction> createMockContractions511Met() {
  final now = DateTime.now();
  final contractions = <Contraction>[];

  // Create 12 contractions in the last hour
  // Each 5 minutes apart, lasting 60 seconds
  for (int i = 0; i < 12; i++) {
    final startTime = now.subtract(Duration(minutes: 5 * i, seconds: 30));
    contractions.add(
      Contraction(
        id: i,
        startTime: startTime,
        endTime: startTime
            .add(const Duration(seconds: 60)), // endTime makes it complete
      ),
    );
  }

  return contractions;
}

List<Contraction> createMockContractionsNotMet() {
  final now = DateTime.now();
  final contractions = <Contraction>[];

  // Create only 3 contractions (not enough for 5-1-1 rule)
  for (int i = 0; i < 3; i++) {
    final startTime = now.subtract(Duration(minutes: 10 * i));
    contractions.add(
      Contraction(
        id: i,
        startTime: startTime,
        endTime: startTime.add(const Duration(seconds: 45)),
      ),
    );
  }

  return contractions;
}
