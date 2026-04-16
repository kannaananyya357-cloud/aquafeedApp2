import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/feeder_repository.dart';
import '../domain/feeder_model.dart';
import '../data/schedule_repository.dart';
import '../domain/schedule_model.dart';
import '../../../shared/utils.dart';

class FeederDetailScreen extends ConsumerStatefulWidget {
  final String feederId;

  const FeederDetailScreen({super.key, required this.feederId});

  @override
  ConsumerState<FeederDetailScreen> createState() => _FeederDetailScreenState();
}

class _FeederDetailScreenState extends ConsumerState<FeederDetailScreen>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedSchedules = {};
  late AnimationController _dispenseController;

  @override
  void initState() {
    super.initState();
    _dispenseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _dispenseController.dispose();
    super.dispose();
  }

  void _addSchedule() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null && mounted) {
      final nameController = TextEditingController();
      final kgController = TextEditingController();
      final gController = TextEditingController();

      showDialog(
        context: context,
        builder: (context) {
          bool isSaving = false;
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Add New Alarm'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Alarm Name',
                          hintText: 'e.g. Breakfast',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Feeding Weight',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: kgController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'KG',
                                suffixText: 'kg',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: gController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Grams',
                                suffixText: 'g',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            setDialogState(() => isSaving = true);
                            final name = nameController.text.isEmpty
                                ? 'Alarm ${time.format(context)}'
                                : nameController.text;
                            final kg = double.tryParse(kgController.text) ?? 0;
                            final g = int.tryParse(gController.text) ?? 0;
                            final weight = (kg * 1000).toInt() + g;

                            final feeder = ref
                                .read(feedersProvider)
                                .firstWhere(
                                  (f) => f.id == widget.feederId,
                                  orElse: () => FeederModel.create(
                                    name: 'Unknown',
                                    location: '',
                                    deviceId: 'default',
                                  ),
                                );

                            try {
                              await ref
                                  .read(scheduleProvider.notifier)
                                  .addSchedule(
                                    widget.feederId,
                                    feeder.deviceId,
                                    name,
                                    time.hour,
                                    time.minute,
                                    weight > 0 ? weight : 500,
                                  );
                              if (context.mounted) Navigator.pop(context);
                            } catch (e) {
                              setDialogState(() => isSaving = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to save: $e')),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );
    }
  }

  void _editSchedule(ScheduleModel schedule) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: schedule.hour, minute: schedule.minute),
    );

    if (time != null && mounted) {
      final nameController = TextEditingController(text: schedule.name);
      final kgValue = schedule.amountGrams ~/ 1000;
      final gValue = schedule.amountGrams % 1000;
      final kgController = TextEditingController(
        text: kgValue > 0 ? kgValue.toString() : '',
      );
      final gController = TextEditingController(
        text: gValue > 0 ? gValue.toString() : '',
      );

      showDialog(
        context: context,
        builder: (context) {
          bool isUpdating = false;
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Edit Alarm'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Alarm Name',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Feeding Weight',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: kgController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'KG',
                                suffixText: 'kg',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: gController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Grams',
                                suffixText: 'g',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isUpdating ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: isUpdating
                        ? null
                        : () async {
                            setDialogState(() => isUpdating = true);
                            final kg = double.tryParse(kgController.text) ?? 0;
                            final g = int.tryParse(gController.text) ?? 0;
                            final weight = (kg * 1000).toInt() + g;

                            try {
                              await ref
                                  .read(scheduleProvider.notifier)
                                  .updateSchedule(
                                    schedule.id,
                                    nameController.text,
                                    time.hour,
                                    time.minute,
                                    weight > 0 ? weight : 500,
                                  );
                              if (context.mounted) Navigator.pop(context);
                            } catch (e) {
                              setDialogState(() => isUpdating = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to update: $e'),
                                  ),
                                );
                              }
                            }
                          },
                    child: isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              );
            },
          );
        },
      );
    }
  }

  void _deleteSelectedSchedules() {
    if (_selectedSchedules.isNotEmpty) {
      ref
          .read(scheduleProvider.notifier)
          .removeSchedules(_selectedSchedules.toList());
      setState(() {
        _selectedSchedules.clear();
      });
    }
  }

  void _showSetLimitDialog(BuildContext context, FeederModel feeder) {
    final kgVal = feeder.lastAmountGrams ~/ 1000;
    final gVal = feeder.lastAmountGrams % 1000;
    final kgController = TextEditingController(
      text: kgVal > 0 ? kgVal.toString() : '',
    );
    final gController = TextEditingController(
      text: gVal > 0 ? gVal.toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        bool isSaving = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Set Default Amount'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Configure the default amount to dispense when triggering this feeder.',
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Limit Weight',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: kgController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'KG',
                              suffixText: 'kg',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: gController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Grams',
                              suffixText: 'g',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() => isSaving = true);
                          final kg = double.tryParse(kgController.text) ?? 0;
                          final g = int.tryParse(gController.text) ?? 0;
                          final weight = (kg * 1000).toInt() + g;

                          try {
                            await ref
                                .read(feedersProvider.notifier)
                                .updateFeederAmount(
                                  feeder.id,
                                  weight > 0 ? weight : 500,
                                );
                            if (context.mounted) Navigator.pop(context);
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to set limit: $e'),
                                ),
                              );
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Limit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _selectAllSchedules(List<ScheduleModel> schedules) {
    setState(() {
      if (_selectedSchedules.length == schedules.length) {
        _selectedSchedules.clear();
      } else {
        _selectedSchedules.addAll(schedules.map((s) => s.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final feeders = ref.watch(feedersProvider);
    final feeder = feeders.firstWhere(
      (f) => f.id == widget.feederId,
      orElse: () => FeederModel.create(
        name: 'Unknown',
        location: '',
        deviceId: 'default',
      ),
    );

    final schedules = ref.watch(scheduleForFeederProvider(widget.feederId));
    final isSelectionMode = _selectedSchedules.isNotEmpty;

    if (feeder.state == FeederState.dispensing &&
        !_dispenseController.isAnimating) {
      _dispenseController.repeat();
    } else if (feeder.state != FeederState.dispensing &&
        _dispenseController.isAnimating) {
      _dispenseController.stop();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSelectionMode
              ? '${_selectedSchedules.length} Selected'
              : feeder.name,
        ),
        actions: isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  onPressed: () => _selectAllSchedules(schedules),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: _deleteSelectedSchedules,
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dispense Animation Area
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Falling Feed Animation
                      if (feeder.state == FeederState.dispensing)
                        AnimatedBuilder(
                          animation: _dispenseController,
                          builder: (context, child) {
                            return Stack(
                              children: [
                                // Feed Particles
                                ...List.generate(40, (index) {
                                  double offset =
                                      (_dispenseController.value +
                                          (index / 40.0)) %
                                      1.0;
                                  // Natural falling curve/scatter
                                  double curve =
                                      (index % 2 == 0 ? 1 : -1) *
                                      (index % 5) *
                                      5.0;
                                  return Positioned(
                                    top: offset * 250,
                                    left: 160.0 + curve,
                                    child: Opacity(
                                      opacity: offset < 0.1
                                          ? offset * 10
                                          : (offset > 0.8
                                                ? (1.0 - offset) * 5
                                                : 1.0),
                                      child: Transform.rotate(
                                        angle: offset * 10,
                                        child: Container(
                                          width: 4.0 + (index % 6),
                                          height: 4.0 + (index % 3),
                                          decoration: BoxDecoration(
                                            color: Color.lerp(
                                              Colors.brown[700],
                                              Colors.brown[300],
                                              (index % 10) / 10.0,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                // Ripple Effect at bottom
                                Positioned(
                                  bottom: 20,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      width:
                                          60 + (_dispenseController.value * 40),
                                      height:
                                          10 + (_dispenseController.value * 10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white.withOpacity(
                                            1.0 - _dispenseController.value,
                                          ),
                                          width: 2,
                                        ),
                                        borderRadius: const BorderRadius.all(
                                          Radius.elliptical(100, 50),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                      // Central Feeder Icon
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).colorScheme.primary,
                              boxShadow: [
                                if (feeder.state == FeederState.dispensing)
                                  BoxShadow(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary.withOpacity(0.6),
                                    blurRadius: 30,
                                    spreadRadius: 10,
                                  ),
                              ],
                            ),
                            child: Icon(
                              feeder.state == FeederState.dispensing
                                  ? Icons.grain
                                  : Icons.sensors,
                              size: 60,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'LIMIT: ${formatWeight(feeder.lastAmountGrams)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            feeder.state == FeederState.dispensing
                                ? 'Dispensing Feed...'
                                : 'Standing By',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Actions Area
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: feeder.state == FeederState.dispensing
                            ? null
                            : () {
                                ref
                                    .read(feedersProvider.notifier)
                                    .dispenseSingle(
                                      feeder.id,
                                      feeder.lastAmountGrams,
                                    );
                              },
                        icon: const Icon(Icons.bolt),
                        label: const Text(
                          'DISPENSE',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.tertiary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onTertiary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: OutlinedButton.icon(
                        onPressed: feeder.state == FeederState.dispensing
                            ? null
                            : () => _showSetLimitDialog(context, feeder),
                        icon: const Icon(Icons.tune),
                        label: const Text(
                          'SET LIMIT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Alarms / Schedules section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Feeding Schedules',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.add_alarm,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: _addSchedule,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (schedules.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'No schedules set. Tap + to add an alarm.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    final isSelected = _selectedSchedules.contains(schedule.id);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onLongPress: () {
                          setState(() {
                            if (isSelected) {
                              _selectedSchedules.remove(schedule.id);
                            } else {
                              _selectedSchedules.add(schedule.id);
                            }
                          });
                        },
                        onTap: () {
                          if (isSelectionMode) {
                            setState(() {
                              if (isSelected) {
                                _selectedSchedules.remove(schedule.id);
                              } else {
                                _selectedSchedules.add(schedule.id);
                              }
                            });
                          } else {
                            _editSchedule(schedule);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(
                                    context,
                                  ).colorScheme.errorContainer.withOpacity(0.5)
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.outlineVariant
                                        .withOpacity(0.5),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            title: Row(
                              children: [
                                Text(
                                  '${schedule.hour.toString().padLeft(2, '0')}:${schedule.minute.toString().padLeft(2, '0')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    formatWeight(schedule.amountGrams),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                if (!isSelectionMode)
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                    onPressed: () => _editSchedule(schedule),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    tooltip: 'Edit Schedule',
                                  ),
                              ],
                            ),
                            subtitle: Text(schedule.name),
                            value: schedule.isEnabled,
                            onChanged: isSelectionMode
                                ? null
                                : (val) async {
                                    try {
                                      await ref
                                          .read(scheduleProvider.notifier)
                                          .toggleSchedule(schedule.id);
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Failed to toggle schedule: $e',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
