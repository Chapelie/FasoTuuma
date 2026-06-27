import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';

/// Horaires simplifiés pour la création d'un commerce.
class BusinessHoursDraft {
  BusinessHoursDraft({
    this.openTime = const TimeOfDay(hour: 8, minute: 0),
    this.closeTime = const TimeOfDay(hour: 18, minute: 0),
    Set<int>? openDays,
  }) : openDays = openDays ?? {0, 1, 2, 3, 4, 5};

  TimeOfDay openTime;
  TimeOfDay closeTime;

  /// 0 = lundi … 6 = dimanche
  Set<int> openDays;

  static const dayLabels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  List<Map<String, dynamic>> toApiPayload() {
    const dayNames = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    String fmt(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    return List.generate(7, (i) {
      final isOpen = openDays.contains(i);
      return {
        'day': dayNames[i],
        'open': isOpen,
        if (isOpen) 'openHour': fmt(openTime),
        if (isOpen) 'closeHour': fmt(closeTime),
      };
    });
  }
}

class BusinessHoursSection extends StatelessWidget {
  const BusinessHoursSection({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final BusinessHoursDraft draft;
  final VoidCallback onChanged;

  Future<void> _pickTime(
    BuildContext context, {
    required TimeOfDay initial,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primaryGreen,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Horaires d\'ouverture',
          style: TextStyle(
            fontSize: width * 0.034,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: width * 0.02),
        Row(
          children: [
            Expanded(
              child: _TimeTile(
                label: 'Ouverture',
                time: draft.openTime,
                onTap: () => _pickTime(
                  context,
                  initial: draft.openTime,
                  onPicked: (t) {
                    draft.openTime = t;
                    onChanged();
                  },
                ),
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: _TimeTile(
                label: 'Fermeture',
                time: draft.closeTime,
                onTap: () => _pickTime(
                  context,
                  initial: draft.closeTime,
                  onPicked: (t) {
                    draft.closeTime = t;
                    onChanged();
                  },
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: width * 0.025),
        Wrap(
          spacing: width * 0.018,
          runSpacing: width * 0.018,
          children: List.generate(7, (i) {
            final selected = draft.openDays.contains(i);
            return FilterChip(
              label: Text(BusinessHoursDraft.dayLabels[i]),
              selected: selected,
              onSelected: (v) {
                if (v) {
                  draft.openDays.add(i);
                } else {
                  draft.openDays.remove(i);
                }
                onChanged();
              },
              selectedColor: AppColors.lightGreen,
              checkmarkColor: AppColors.primaryGreen,
              labelStyle: TextStyle(
                color: selected ? AppColors.primaryGreen : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: width * 0.028,
              ),
              side: BorderSide(
                color: selected ? AppColors.primaryGreen : AppColors.borderLight,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final text =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Iconsax.clock, color: AppColors.primaryGreen),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: width * 0.036,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
