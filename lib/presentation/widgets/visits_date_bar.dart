import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/utils/date_utils.dart';
import '../controllers/visits_controller.dart';

/// Date navigation bar allowing agents to browse visits across any day.
class VisitsDateBar extends StatelessWidget {
  const VisitsDateBar({required this.controller, super.key});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Obx(
        () => Row(
          children: [
            IconButton(
              tooltip: TrKeys.prevDayTooltip.tr,
              onPressed: controller.previousDay,
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft01,
                color: theme.colorScheme.onSurface,
                size: 18,
              ),
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _pickDate(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedCalendar03,
                        color: theme.colorScheme.onSurface,
                        size: 16,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          AppDateUtils.formatDayHeader(
                            controller.selectedDate.value,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!AppDateUtils.isSameDay(
              controller.selectedDate.value,
              DateTime.now(),
            ))
              TextButton(
                onPressed: controller.goToToday,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                ),
                child: Text(
                  TrKeys.today.tr,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            IconButton(
              tooltip: TrKeys.nextDayTooltip.tr,
              onPressed: controller.nextDay,
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: theme.colorScheme.onSurface,
                size: 18,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.changeDate(picked);
    }
  }
}
