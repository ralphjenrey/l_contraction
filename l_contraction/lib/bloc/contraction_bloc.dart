import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'contraction_event.dart';
import 'contraction_state.dart';
import '../models/contraction.dart';
import '../repository/contraction_repository.dart';

class ContractionBloc extends Bloc<ContractionEvent, ContractionState> {
  final ContractionRepository _repository;
  Timer? _timer;

  ContractionBloc(this._repository) : super(const ContractionInitial()) {
    on<LoadContractions>(_onLoadContractions);
    on<StartContraction>(_onStartContraction);
    on<StopContraction>(_onStopContraction);
    on<UpdateContractionIntensity>(_onUpdateIntensity);
    on<UpdateTimer>(_onUpdateTimer);
    on<ResetAllContractions>(_onResetAllContractions);
  }

  Future<void> _onLoadContractions(
    LoadContractions event,
    Emitter<ContractionState> emit,
  ) async {
    final contractions = await _repository.getAllContractions();
    emit(ContractionTracking(
      contractions: contractions.reversed.toList(),
    ));
  }

  Future<void> _onStartContraction(
    StartContraction event,
    Emitter<ContractionState> emit,
  ) async {
    final currentState = state;
    
    if (currentState is ContractionTracking) {
      // Calculate interval from previous contraction
      Duration? interval;
      if (currentState.contractions.isNotEmpty) {
        final lastContraction = currentState.contractions.last;
        interval = DateTime.now().difference(lastContraction.startTime);
      }

      final newContraction = Contraction(
        startTime: DateTime.now(),
        interval: interval,
      );

      // Save to database
      final id = await _repository.addContraction(newContraction);
      final savedContraction = newContraction.copyWith(id: id);

      final updatedContractions = List<Contraction>.from(currentState.contractions)
        ..add(savedContraction);

      emit(currentState.copyWith(
        contractions: updatedContractions,
        isTimerRunning: true,
        currentDuration: Duration.zero,
      ));
    } else {
      // First contraction
      final newContraction = Contraction(
        startTime: DateTime.now(),
      );

      // Save to database
      final id = await _repository.addContraction(newContraction);
      final savedContraction = newContraction.copyWith(id: id);

      emit(ContractionTracking(
        contractions: [savedContraction],
        isTimerRunning: true,
        currentDuration: Duration.zero,
      ));
    }

    // Start timer
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const UpdateTimer());
    });
  }

  Future<void> _onStopContraction(
    StopContraction event,
    Emitter<ContractionState> emit,
  ) async {
    final currentState = state;
    
    if (currentState is ContractionTracking && currentState.isTimerRunning) {
      _timer?.cancel();

      final contractions = List<Contraction>.from(currentState.contractions);
      if (contractions.isNotEmpty) {
        final lastIndex = contractions.length - 1;
        final updatedContraction = contractions[lastIndex].copyWith(
          endTime: DateTime.now(),
        );
        
        // Update in database
        if (updatedContraction.id != null) {
          await _repository.updateContraction(
            updatedContraction.id!,
            updatedContraction,
          );
        }
        
        contractions[lastIndex] = updatedContraction;
      }

      emit(currentState.copyWith(
        contractions: contractions,
        isTimerRunning: false,
        currentDuration: Duration.zero,
      ));
    }
  }

  Future<void> _onUpdateIntensity(
    UpdateContractionIntensity event,
    Emitter<ContractionState> emit,
  ) async {
    final currentState = state;
    
    if (currentState is ContractionTracking) {
      final contractions = List<Contraction>.from(currentState.contractions);
      if (event.index < contractions.length) {
        final updatedContraction = contractions[event.index].copyWith(
          intensity: event.intensity,
        );
        
        // Update in database
        if (updatedContraction.id != null) {
          await _repository.updateContraction(
            updatedContraction.id!,
            updatedContraction,
          );
        }
        
        contractions[event.index] = updatedContraction;
        emit(currentState.copyWith(contractions: contractions));
      }
    }
  }

  void _onUpdateTimer(
    UpdateTimer event,
    Emitter<ContractionState> emit,
  ) {
    final currentState = state;
    
    if (currentState is ContractionTracking && currentState.isTimerRunning) {
      if (currentState.contractions.isNotEmpty) {
        final lastContraction = currentState.contractions.last;
        final duration = DateTime.now().difference(lastContraction.startTime);
        
        emit(currentState.copyWith(currentDuration: duration));
      }
    }
  }

  Future<void> _onResetAllContractions(
    ResetAllContractions event,
    Emitter<ContractionState> emit,
  ) async {
    _timer?.cancel();
    await _repository.deleteAllContractions();
    emit(const ContractionTracking(contractions: []));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
