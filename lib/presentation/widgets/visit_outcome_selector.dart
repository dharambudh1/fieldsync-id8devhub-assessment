import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit_enums.dart';
import '../controllers/log_visit_controller.dart';
import 'status_badges.dart';

/// Selectable chip group for choosing the [VisitOutcome] on the visit form.
class VisitOutcomeSelector extends StatelessWidget {
  const VisitOutcomeSelector({required this.controller, super.key});

  final LogVisitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedCheckmarkCircle02,
              color: theme.colorScheme.onSurface,
              size: 15,
            ),
            const SizedBox(width: 6),
            Text(
              TrKeys.visitOutcomeLabel.tr,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: VisitOutcome.values.map((item) {
              final selected = controller.outcome.value == item;
              final color = OutcomeBadge.colorFor(item, isDark: isDark);
              return ChoiceChip(
                selected: selected,
                onSelected: (_) => controller.outcome.value = item,
                avatar: HugeIcon(
                  icon: OutcomeBadge.iconFor(item),
                  color: selected ? Colors.white : color,
                  size: 15,
                ),
                label: Text(
                  switch (item) {
                    VisitOutcome.orderPlaced => TrKeys.outcomeOrderPlaced.tr,
                    VisitOutcome.followUp => TrKeys.outcomeFollowUp.tr,
                    VisitOutcome.shopClosed => TrKeys.outcomeShopClosed.tr,
                    VisitOutcome.noOrder => TrKeys.outcomeNoOrder.tr,
                    VisitOutcome.demoDone => TrKeys.outcomeDemoDone.tr,
                  },
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
                selectedColor: color,
                backgroundColor: theme.colorScheme.surface,
                side: BorderSide(color: selected ? color : borderColor),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
