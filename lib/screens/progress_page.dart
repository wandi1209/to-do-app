import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todo_bloc.dart';
import '../models/progress_stats.dart';
import '../theme.dart';

const _dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: const Text('Progress'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        buildWhen: (p, c) => p.todos != c.todos,
        builder: (context, state) {
          final stats = computeProgress(state.todos);
          final now = DateTime.now();

          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                child: Text(
                  stats.streakDays == 0
                      ? 'No streak yet'
                      : '${stats.streakDays} day'
                          '${stats.streakDays == 1 ? "" : "s"} in a row',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.8,
                    height: 1.1,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _encouragement(stats),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.graphite,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      value: '${stats.doneToday}',
                      label: 'TODAY',
                    ),
                  ),
                  const SizedBox(
                    height: 72,
                    child: VerticalDivider(width: 1, color: AppColors.mist),
                  ),
                  Expanded(
                    child: _Stat(
                      value: '${stats.doneThisWeek}',
                      label: 'LAST 7 DAYS',
                    ),
                  ),
                ],
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 28, 24, 16),
                child: Text(
                  'LAST 7 DAYS',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ash,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _WeekChart(stats: stats, now: now),
              ),
            ],
          );
        },
      ),
    );
  }

  String _encouragement(ProgressStats stats) {
    if (stats.doneThisWeek == 0) {
      return 'Finish one task and the streak starts today.';
    }
    if (stats.doneToday == 0) {
      return 'Nothing crossed off yet today — one keeps it alive.';
    }
    if (stats.doneToday >= stats.bestDay && stats.bestDay > 1) {
      return 'Your best day this week.';
    }
    return '${stats.doneToday} done today. Keep going.';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w500,
              color: AppColors.ash,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven bars, scaled to the best day so a quiet week still reads clearly.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.stats, required this.now});

  final ProgressStats stats;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final peak = stats.bestDay == 0 ? 1 : stats.bestDay;

    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < stats.lastSevenDays.length; i++)
            Expanded(
              child: _Bar(
                count: stats.lastSevenDays[i],
                fraction: stats.lastSevenDays[i] / peak,
                label: _dayInitials[
                    now.subtract(Duration(days: 6 - i)).weekday - 1],
                isToday: i == stats.lastSevenDays.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.count,
    required this.fraction,
    required this.label,
    required this.isToday,
  });

  final int count;
  final double fraction;
  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          count == 0 ? '' : '$count',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.graphite,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: (76 * fraction).clamp(count == 0 ? 3.0 : 8.0, 76.0),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: count == 0 ? AppColors.mist : AppColors.ink,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            color: isToday ? AppColors.ink : AppColors.ash,
          ),
        ),
      ],
    );
  }
}
