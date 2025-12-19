import 'package:equatable/equatable.dart';

class Contraction extends Equatable {
  final int? id;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? interval;
  final String? intensity;

  const Contraction({
    this.id,
    required this.startTime,
    this.endTime,
    this.interval,
    this.intensity,
  });

  Duration get duration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }

  bool get isComplete => endTime != null;

  Contraction copyWith({
    int? id,
    DateTime? startTime,
    DateTime? endTime,
    Duration? interval,
    String? intensity,
  }) {
    return Contraction(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      interval: interval ?? this.interval,
      intensity: intensity ?? this.intensity,
    );
  }

  @override
  List<Object?> get props => [id, startTime, endTime, interval, intensity];
}
