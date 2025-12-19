import 'package:equatable/equatable.dart';
import '../models/contraction.dart';

abstract class ContractionState extends Equatable {
  const ContractionState();

  @override
  List<Object?> get props => [];
}

class ContractionInitial extends ContractionState {
  const ContractionInitial();
}

class ContractionTracking extends ContractionState {
  final List<Contraction> contractions;
  final bool isTimerRunning;
  final Duration currentDuration;

  const ContractionTracking({
    required this.contractions,
    this.isTimerRunning = false,
    this.currentDuration = Duration.zero,
  });

  // Calculate hourly stats
  double get avgDuration {
    final completedContractions = contractions.where((c) => c.isComplete).toList();
    if (completedContractions.isEmpty) return 0;
    
    final totalSeconds = completedContractions
        .map((c) => c.duration.inSeconds)
        .reduce((a, b) => a + b);
    return totalSeconds / completedContractions.length;
  }

  int get contractionsPerHour {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    return contractions.where((c) => c.startTime.isAfter(oneHourAgo)).length;
  }

  double get avgInterval {
    if (contractions.length < 2) return 0;
    
    final intervals = <int>[];
    for (int i = 1; i < contractions.length; i++) {
      final interval = contractions[i].startTime.difference(contractions[i - 1].startTime);
      intervals.add(interval.inSeconds);
    }
    
    if (intervals.isEmpty) return 0;
    return intervals.reduce((a, b) => a + b) / intervals.length;
  }

  List<Contraction> get todayContractions {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return contractions.where((c) => c.startTime.isAfter(today)).toList();
  }

  ContractionTracking copyWith({
    List<Contraction>? contractions,
    bool? isTimerRunning,
    Duration? currentDuration,
  }) {
    return ContractionTracking(
      contractions: contractions ?? this.contractions,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      currentDuration: currentDuration ?? this.currentDuration,
    );
  }

  @override
  List<Object?> get props => [contractions, isTimerRunning, currentDuration];
}
