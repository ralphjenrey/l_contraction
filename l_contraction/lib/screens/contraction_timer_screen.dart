import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/contraction_bloc.dart';
import '../bloc/contraction_event.dart';
import '../bloc/contraction_state.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';
import 'labor_ready_screen.dart';

class ContractionTimerScreen extends StatefulWidget {
  const ContractionTimerScreen({super.key});

  @override
  State<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends State<ContractionTimerScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _laborReadyShown = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Contraction Timer',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
      ),
      body: BlocListener<ContractionBloc, ContractionState>(
        listener: (context, state) {
          if (state is ContractionTracking && !_laborReadyShown) {
            final prediction = _analyzeLaborPattern(state.contractions);
            if (prediction['showAlert'] && prediction['isReady']) {
              _laborReadyShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context)
                    .push(
                  PageRouteBuilder(
                    opaque: true,
                    fullscreenDialog: true,
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const LaborReadyScreen(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                  ),
                )
                    .then((_) {
                  // Reset flag when overlay is closed so it can show again if needed
                  setState(() {
                    _laborReadyShown = false;
                  });
                });
              });
            }
          }
        },
        child: BlocBuilder<ContractionBloc, ContractionState>(
          builder: (context, state) {
            return Stack(
              children: [
                if (state is ContractionInitial)
                  _buildInitialState(context)
                else if (state is ContractionTracking)
                  _buildTrackingState(context, state)
                else
                  const SizedBox(),
                // Floating Start/Stop Button
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24,
                  child: Center(
                    child: _buildFloatingStartButton(context, state),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInitialState(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Start tracking contractions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingState(BuildContext context, ContractionTracking state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
      child: Column(
        children: [
          _buildHourlyStatsCard(context, state),
          const SizedBox(height: 16),
          _buildTodayCard(context, state),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHourlyStatsCard(
      BuildContext context, ContractionTracking state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          const Text(
            'Hourly stats',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                _formatDuration(Duration(seconds: state.avgDuration.round())),
                'avg. duration',
              ),
              Container(
                width: 1,
                height: 50,
                color: AppTheme.dividerColor,
              ),
              _buildStatItem(
                '${state.contractionsPerHour}',
                'contractions / hour',
              ),
              Container(
                width: 1,
                height: 50,
                color: AppTheme.dividerColor,
              ),
              _buildStatItem(
                _formatDuration(Duration(seconds: state.avgInterval.round())),
                'avg. interval',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayCard(BuildContext context, ContractionTracking state) {
    final selectedDayContractions = _getContractionsForDate(state.contractions);
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          // Date selector with prev/next buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Previous Day Button
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 28),
                onPressed: () {
                  setState(() {
                    _selectedDate =
                        _selectedDate.subtract(const Duration(days: 1));
                  });
                },
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  foregroundColor: AppTheme.primaryColor,
                ),
              ),
              // Date Display
              Expanded(
                child: GestureDetector(
                  onTap: () => _showDatePicker(context),
                  child: Column(
                    children: [
                      Text(
                        isToday
                            ? 'Today'
                            : DateFormat('EEEE').format(_selectedDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (!isToday)
                        Text(
                          DateFormat('MMM d, yyyy').format(_selectedDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Next Day Button
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 28),
                onPressed: isToday
                    ? null
                    : () {
                        setState(() {
                          _selectedDate =
                              _selectedDate.add(const Duration(days: 1));
                        });
                      },
                style: IconButton.styleFrom(
                  backgroundColor: isToday
                      ? AppTheme.dividerColor
                      : AppTheme.primaryColor.withValues(alpha: 0.1),
                  foregroundColor:
                      isToday ? AppTheme.textSecondary : AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildTableHeader(),
          const Divider(height: 1),
          if (selectedDayContractions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No contractions recorded',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            )
          else
            ...selectedDayContractions.reversed
                .toList()
                .asMap()
                .entries
                .map((entry) {
              final contraction = entry.value;
              final index = state.contractions.indexOf(contraction);
              return _buildContractionRow(context, contraction, index, state);
            }).toList(),
        ],
      ),
    );
  }

  List<dynamic> _getContractionsForDate(List<dynamic> contractions) {
    final startOfDay =
        DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return contractions
        .where((c) =>
            c.startTime.isAfter(startOfDay) && c.startTime.isBefore(endOfDay))
        .toList();
  }

  void _showDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: AppTheme.cardColor,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Time',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Interval',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Duration',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Intensity',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractionRow(
    BuildContext context,
    contraction,
    int index,
    ContractionTracking state,
  ) {
    final timeFormat = DateFormat('h:mm a');
    final isRunning =
        state.isTimerRunning && index == state.contractions.length - 1;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.dividerColor),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              timeFormat.format(contraction.startTime),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              contraction.interval != null
                  ? _formatDuration(contraction.interval!)
                  : '-',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              isRunning
                  ? _formatDuration(state.currentDuration)
                  : contraction.isComplete
                      ? _formatDuration(contraction.duration)
                      : '-',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isRunning ? AppTheme.primaryColor : AppTheme.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: () => _showIntensityDialog(context, index),
              child: Text(
                contraction.intensity ?? 'Add',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: contraction.intensity == null
                      ? Colors.blue
                      : Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingStartButton(
      BuildContext context, ContractionState state) {
    final isRunning = state is ContractionTracking && state.isTimerRunning;

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isRunning
                ? [Colors.red.shade400, Colors.red.shade600]
                : [AppTheme.primaryColor, AppTheme.primaryColor.withBlue(200)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: (isRunning ? Colors.red : AppTheme.primaryColor)
                  .withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          key: Key(isRunning ? 'stopButton' : 'startButton'),
          onPressed: () {
            if (isRunning) {
              context.read<ContractionBloc>().add(const StopContraction());
            } else {
              context.read<ContractionBloc>().add(const StartContraction());
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRunning ? Icons.stop : Icons.play_arrow,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                isRunning ? 'Stop Timer' : 'Start Timer',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showIntensityDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contraction Intensity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _intensityOption(context, index, 'Mild'),
            _intensityOption(context, index, 'Moderate'),
            _intensityOption(context, index, 'Strong'),
            _intensityOption(context, index, 'Very Strong'),
          ],
        ),
      ),
    );
  }

  Widget _intensityOption(BuildContext context, int index, String intensity) {
    return ListTile(
      title: Text(intensity),
      onTap: () {
        context.read<ContractionBloc>().add(
              UpdateContractionIntensity(index: index, intensity: intensity),
            );
        Navigator.pop(context);
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _analyzeLaborPattern(List<dynamic> contractions) {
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
    final durations =
        recentContractions.map((c) => c.duration.inSeconds).toList();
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
}
