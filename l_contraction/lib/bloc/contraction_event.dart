import 'package:equatable/equatable.dart';

abstract class ContractionEvent extends Equatable {
  const ContractionEvent();

  @override
  List<Object?> get props => [];
}

class StartContraction extends ContractionEvent {
  const StartContraction();
}

class StopContraction extends ContractionEvent {
  const StopContraction();
}

class UpdateContractionIntensity extends ContractionEvent {
  final int index;
  final String intensity;

  const UpdateContractionIntensity({
    required this.index,
    required this.intensity,
  });

  @override
  List<Object?> get props => [index, intensity];
}

class UpdateTimer extends ContractionEvent {
  const UpdateTimer();
}

class LoadContractions extends ContractionEvent {
  const LoadContractions();
}

class ResetAllContractions extends ContractionEvent {
  const ResetAllContractions();
}
