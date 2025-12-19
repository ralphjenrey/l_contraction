import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/contraction_bloc.dart';
import '../bloc/contraction_state.dart';
import '../theme/app_theme.dart';

class PatternAnalysisScreen extends StatelessWidget {
  const PatternAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '5-1-1 Pattern Analysis',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<ContractionBloc, ContractionState>(
        builder: (context, state) {
          if (state is ContractionTracking) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildLaborPredictionCard(context, state),
                  const SizedBox(height: 16),
                  _buildRecentContractionsCard(context, state),
                  const SizedBox(height: 16),
                  _buildStatisticsCard(context, state),
                ],
              ),
            );
          }
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 80,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No contractions to analyze yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Start tracking contractions to see patterns',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }


  Widget _buildLaborPredictionCard(BuildContext context, ContractionTracking state) {
    final prediction = _analyzeLaborPattern(state.contractions);

    if (!prediction['showAlert']) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.cardDecoration,
        child: const Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: AppTheme.primaryColor,
            ),
            SizedBox(height: 12),
            Text(
              'Not enough data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Continue tracking contractions to analyze patterns',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final bool isReady = prediction['isReady'];
    final String message = prediction['message'];
    final List<String> criteria = prediction['criteria'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isReady
              ? [const Color(0xFFFF6B9D), const Color(0xFFFFB6C1)]
              : [const Color(0xFFFFDAE3), const Color(0xFFFFE4EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isReady ? const Color(0xFFFF6B9D) : AppTheme.primaryColor)
                .withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isReady ? Icons.warning_rounded : Icons.info_outline,
                color: isReady ? Colors.white : AppTheme.textPrimary,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isReady ? '⚠️ Time to Go!' : 'Labor Pattern Analysis',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isReady ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: isReady ? Colors.white : AppTheme.textPrimary,
              fontWeight: isReady ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isReady
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '5-1-1 Rule Status:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isReady ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...criteria.map((criterion) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            criterion.startsWith('✓')
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: criterion.startsWith('✓')
                                ? (isReady ? Colors.white : Colors.green)
                                : (isReady
                                    ? Colors.white.withValues(alpha: 0.5)
                                    : AppTheme.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              criterion.substring(2),
                              style: TextStyle(
                                fontSize: 13,
                                color: isReady ? Colors.white : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
          if (isReady) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What to do now:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildGuidelineItem('📞 Call your healthcare provider'),
                  _buildGuidelineItem('🏥 Prepare to go to the hospital'),
                  _buildGuidelineItem('👜 Grab your hospital bag'),
                  _buildGuidelineItem('🚗 Arrange transportation'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildRecentContractionsCard(BuildContext context, ContractionTracking state) {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    final recentContractions = state.contractions
        .where((c) => c.startTime.isAfter(oneHourAgo) && c.isComplete)
        .toList()
        .reversed
        .take(12)
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Contractions (Last Hour)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          if (recentContractions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No contractions in the last hour',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...recentContractions.map((contraction) {
              final timeFormat = DateFormat('h:mm a');
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppTheme.dividerColor),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            timeFormat.format(contraction.startTime),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          if (contraction.intensity != null)
                            Text(
                              contraction.intensity!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatDuration(contraction.duration),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        if (contraction.interval != null)
                          Text(
                            'Gap: ${_formatDuration(contraction.interval!)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context, ContractionTracking state) {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    final recentContractions = state.contractions
        .where((c) => c.startTime.isAfter(oneHourAgo) && c.isComplete)
        .toList();

    // Calculate statistics
    double avgDuration = 0;
    double avgInterval = 0;
    int totalCount = recentContractions.length;

    if (recentContractions.isNotEmpty) {
      final durations = recentContractions.map((c) => c.duration.inSeconds).toList();
      avgDuration = durations.reduce((a, b) => a + b) / durations.length;
    }

    if (recentContractions.length > 1) {
      final intervals = <int>[];
      for (int i = 1; i < recentContractions.length; i++) {
        final interval = recentContractions[i]
            .startTime
            .difference(recentContractions[i - 1].startTime)
            .inSeconds;
        intervals.add(interval);
      }
      if (intervals.isNotEmpty) {
        avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistics (Last Hour)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatBox(
                icon: Icons.format_list_numbered,
                label: 'Total',
                value: '$totalCount',
                color: AppTheme.primaryColor,
              ),
              _buildStatBox(
                icon: Icons.timer,
                label: 'Avg Duration',
                value: _formatDuration(Duration(seconds: avgDuration.round())),
                color: AppTheme.secondaryColor,
              ),
              _buildStatBox(
                icon: Icons.timelapse,
                label: 'Avg Interval',
                value: _formatDuration(Duration(seconds: avgInterval.round())),
                color: AppTheme.accentColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _analyzeLaborPattern(List<dynamic> contractions) {
    if (contractions.length < 3) {
      return {
        'showAlert': false,
        'isReady': false,
        'message': '',
        'criteria': [],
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
        'message': '',
        'criteria': [],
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

    final criteria = [
      '${frequencyMet ? "✓" : "○"} Contractions every 5 minutes',
      '${durationMet ? "✓" : "○"} Each lasting about 1 minute',
      '${consistencyMet ? "✓" : "○"} Consistent for at least 1 hour',
    ];

    String message;
    if (isReady) {
      message =
          'Your contractions match the 5-1-1 rule! This is a strong indication that active labor may be starting. Contact your healthcare provider immediately.';
    } else {
      final metCount = [frequencyMet, durationMet, consistencyMet].where((e) => e).length;
      if (metCount == 2) {
        message =
            'Your contractions are showing labor patterns. Continue monitoring closely.';
      } else if (metCount == 1) {
        message =
            'Your contractions show some patterns. Keep tracking to see if they become regular.';
      } else {
        message = 'Continue monitoring your contractions for patterns.';
      }
    }

    return {
      'showAlert': true,
      'isReady': isReady,
      'message': message,
      'criteria': criteria,
    };
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

