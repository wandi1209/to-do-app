import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/settings/settings_cubit.dart';
import '../models/reminder_settings.dart';
import '../services/reminder_service.dart';
import '../theme.dart';

Future<void> showReminderSettingsSheet(BuildContext context) {
  final cubit = context.read<SettingsCubit>();
  final service = context.read<ReminderService>();

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    showDragHandle: true,
    builder: (sheetContext) => BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: SafeArea(
        child: BlocBuilder<SettingsCubit, ReminderSettings>(
          builder: (context, settings) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text(
                  'Deadline reminders',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const Divider(),
              SwitchListTile(
                value: settings.enabled,
                onChanged: cubit.setEnabled,
                title: const Text('Remind me'),
                activeThumbColor: AppColors.paper,
                activeTrackColor: AppColors.ink,
                inactiveThumbColor: AppColors.paper,
                inactiveTrackColor: AppColors.mist,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              if (settings.enabled) ...[
                const Divider(),
                const _GroupLabel('HOW EARLY'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var days = 0;
                          days <= ReminderSettings.maxDaysBefore;
                          days++)
                        _Choice(
                          label: switch (days) {
                            0 => 'Same day',
                            1 => '1 day',
                            _ => '$days days',
                          },
                          selected: settings.daysBefore == days,
                          onTap: () => cubit.setDaysBefore(days),
                        ),
                    ],
                  ),
                ),
                const _GroupLabel('AT'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      // A handful of sensible hours beats a time picker for a
                      // reminder that is deliberately not precise.
                      for (final hour in const [6, 7, 8, 9, 12, 18, 20, 21])
                        _Choice(
                          label: '${hour.toString().padLeft(2, '0')}:00',
                          selected: settings.hour == hour,
                          onTap: () => cubit.setHour(hour),
                        ),
                    ],
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                child: ValueListenableBuilder<int>(
                  valueListenable: service.scheduledCount,
                  builder: (context, count, _) => Text(
                    settings.enabled
                        ? '$count reminder${count == 1 ? "" : "s"} scheduled. '
                            'Only tasks with a deadline still ahead get one.'
                        : 'Reminders are off. Nothing is scheduled.',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.ash,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    ),
  );
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w500,
          color: AppColors.ash,
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.paper,
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.mist,
          ),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            color: selected ? AppColors.paper : AppColors.graphite,
          ),
        ),
      ),
    );
  }
}
