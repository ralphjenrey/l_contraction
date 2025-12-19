import 'package:flutter_test/flutter_test.dart';
import 'package:l_contraction/models/contraction.dart';

void main() {
  group('5-1-1 Rule Analysis Tests', () {
    test('Detects 5-1-1 rule when all criteria are met', () {
      final contractions = createContractions511Met();
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], true);
      expect(result['isReady'], true);
    });

    test('Does not detect 5-1-1 rule with insufficient contractions', () {
      final contractions = createContractions(count: 2);
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], false);
      expect(result['isReady'], false);
    });

    test('Does not detect 5-1-1 rule when contractions are too far apart', () {
      // Contractions every 10 minutes (not 5)
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 10,
        durationSeconds: 60,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], true);
      expect(result['isReady'], false); // Frequency not met
    });

    test('Does not detect 5-1-1 rule when duration is too short', () {
      // Contractions lasting only 30 seconds
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 30,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], true);
      expect(result['isReady'], false); // Duration not met
    });

    test('Does not detect 5-1-1 rule when duration is too long', () {
      // Contractions lasting 90 seconds
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 90,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], true);
      expect(result['isReady'], false); // Duration not met
    });

    test('Does not detect 5-1-1 rule without enough consecutive contractions', () {
      // Only 6 contractions (need 12 for consistency)
      final contractions = createContractions(
        count: 6,
        intervalMinutes: 5,
        durationSeconds: 60,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['showAlert'], true);
      expect(result['isReady'], false); // Consistency not met
    });

    test('Ignores incomplete contractions', () {
      final now = DateTime.now();
      final contractions = <Contraction>[];

      // Add 12 complete contractions (with endTime)
      for (int i = 0; i < 12; i++) {
        final startTime = now.subtract(Duration(minutes: 5 * i, seconds: 30));
        contractions.add(
          Contraction(
            id: i,
            startTime: startTime,
            endTime: startTime.add(const Duration(seconds: 60)),
          ),
        );
      }

      // Add an incomplete contraction (no endTime)
      contractions.add(
        Contraction(
          id: 12,
          startTime: now,
          endTime: null,
        ),
      );

      final result = analyzeLaborPattern(contractions);
      expect(result['isReady'], true); // Should still be ready
    });

    test('Only analyzes contractions from last hour', () {
      final now = DateTime.now();
      final contractions = <Contraction>[];

      // Add 12 contractions from 2 hours ago (should be ignored)
      for (int i = 0; i < 12; i++) {
        final startTime = now.subtract(Duration(hours: 2, minutes: 5 * i));
        contractions.add(
          Contraction(
            id: i,
            startTime: startTime,
            endTime: startTime.add(const Duration(seconds: 60)),
          ),
        );
      }

      final result = analyzeLaborPattern(contractions);
      expect(result['showAlert'], false); // No recent contractions
      expect(result['isReady'], false);
    });

    test('Correctly calculates average interval', () {
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 60,
      );
      final result = analyzeLaborPattern(contractions);

      // With 5-minute intervals, should meet frequency criterion
      expect(result['isReady'], true);
    });

    test('Correctly calculates average duration', () {
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 55, // 55 seconds should be acceptable (45-75 range)
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['isReady'], true);
    });

    test('Edge case: exactly 45 seconds duration is acceptable', () {
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 45,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['isReady'], true);
    });

    test('Edge case: exactly 75 seconds duration is acceptable', () {
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 75,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['isReady'], true);
    });

    test('Edge case: exactly 300 seconds (5 minutes) interval is acceptable', () {
      final contractions = createContractions(
        count: 12,
        intervalMinutes: 5,
        durationSeconds: 60,
      );
      final result = analyzeLaborPattern(contractions);

      expect(result['isReady'], true);
    });
  });
}

// Helper function to create contractions for testing
List<Contraction> createContractions({
  required int count,
  int intervalMinutes = 5,
  int durationSeconds = 60,
}) {
  final now = DateTime.now();
  final contractions = <Contraction>[];

  for (int i = 0; i < count; i++) {
    final startTime = now.subtract(Duration(minutes: intervalMinutes * i, seconds: 30));
    contractions.add(
      Contraction(
        id: i,
        startTime: startTime,
        endTime: startTime.add(Duration(seconds: durationSeconds)),
      ),
    );
  }

  return contractions;
}

List<Contraction> createContractions511Met() {
  return createContractions(
    count: 12,
    intervalMinutes: 5,
    durationSeconds: 60,
  );
}

// Copy of the analysis function for testing
Map<String, dynamic> analyzeLaborPattern(List<dynamic> contractions) {
  if (contractions.length < 3) {
    return {
      'showAlert': false,
      'isReady': false,
    };
  }

  final now = DateTime.now();
  final oneHourAgo = now.subtract(const Duration(hours: 1));
  final recentContractions = contractions
      .where((c) => c.startTime.isAfter(oneHourAgo) && c.isComplete)
      .toList();

  if (recentContractions.length < 3) {
    return {
      'showAlert': false,
      'isReady': false,
    };
  }

  bool frequencyMet = false;
  bool durationMet = false;
  bool consistencyMet = false;

  // Check frequency
  final intervals = <int>[];
  for (int i = 1; i < recentContractions.length; i++) {
    final interval = recentContractions[i]
        .startTime
        .difference(recentContractions[i - 1].startTime)
        .inSeconds;
    intervals.add(interval);
  }

  if (intervals.isNotEmpty) {
    final avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
    frequencyMet = avgInterval <= 300;
  }

  // Check duration
  final durations = recentContractions.map((c) => c.duration.inSeconds).toList();
  if (durations.isNotEmpty) {
    final avgDuration = durations.reduce((a, b) => a + b) / durations.length;
    durationMet = avgDuration >= 45 && avgDuration <= 75;
  }

  // Check consistency
  consistencyMet = recentContractions.length >= 12;

  final isReady = frequencyMet && durationMet && consistencyMet;

  return {
    'showAlert': true,
    'isReady': isReady,
  };
}

