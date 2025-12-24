import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends StatefulWidget {
  static SettingsScreen builder(BuildContext context, GoRouterState state) =>
      const SettingsScreen();

  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _sleepModeService = SleepModeService();
  bool _sleepEnabled = true;
  TimeOfDay _sleepStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _sleepEnd = const TimeOfDay(hour: 6, minute: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final enabled = await _sleepModeService.isSleepEnabled();
    final start = await _sleepModeService.getSleepStartTime();
    final end = await _sleepModeService.getSleepEndTime();

    setState(() {
      _sleepEnabled = enabled;
      _sleepStart = start;
      _sleepEnd = end;
      _loading = false;
    });
  }

  Future<void> _toggleSleepMode(bool value) async {
    setState(() => _sleepEnabled = value);
    await _sleepModeService.setSleepEnabled(value);
  }

  Future<void> _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _sleepStart,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() => _sleepStart = time);
      await _sleepModeService.setSleepTimes(_sleepStart, _sleepEnd);
    }
  }

  Future<void> _selectEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _sleepEnd,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() => _sleepEnd = time);
      await _sleepModeService.setSleepTimes(_sleepStart, _sleepEnd);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const DisplayWhiteText(
          text: 'Settings',
          size: 20,
        ),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: AppBackground(
        headerHeight: 0,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sleep Mode Section
              CommonContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bedtime,
                          color: colors.primary,
                          size: 28,
                        ),
                        const Gap(12),
                        const Expanded(
                          child: Text(
                            'Sleep Mode',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Switch(
                          value: _sleepEnabled,
                          onChanged: _toggleSleepMode,
                        ),
                      ],
                    ),
                    const Gap(8),
                    const Text(
                      'Prevents scheduling tasks during sleep hours',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    if (_sleepEnabled) ...[
                      const Gap(20),
                      const Divider(),
                      const Gap(20),
                      
                      // Sleep Start Time
                      InkWell(
                        onTap: _selectStartTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.nightlight_round,
                                color: colors.primary,
                              ),
                              const Gap(12),
                              const Expanded(
                                child: Text(
                                  'Sleep Start Time',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                _formatTime(_sleepStart),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                              const Gap(8),
                              Icon(
                                Icons.chevron_right,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const Gap(12),
                      
                      // Sleep End Time
                      InkWell(
                        onTap: _selectEndTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.wb_sunny,
                                color: colors.primary,
                              ),
                              const Gap(12),
                              const Expanded(
                                child: Text(
                                  'Wake Up Time',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                _formatTime(_sleepEnd),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                              const Gap(8),
                              Icon(
                                Icons.chevron_right,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Gap(16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Colors.blue,
                              size: 20,
                            ),
                            const Gap(12),
                            Expanded(
                              child: Text(
                                'Active: ${_formatTime(_sleepStart)} - ${_formatTime(_sleepEnd)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Gap(24),

              // Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.primary.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: colors.primary,
                          size: 20,
                        ),
                        const Gap(8),
                        Text(
                          'How it works',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    const Text(
                      '• When enabled, you cannot create tasks during sleep hours\n'
                      '• Helps maintain a healthy sleep schedule\n'
                      '• Prevents accidental late-night task scheduling\n'
                      '• Customize your sleep hours to match your routine',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
