import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit_enums.dart';
import '../controllers/visits_controller.dart';

/// Four-tile summary strip showing Total, Synced, Pending, and Failed counts
/// for the currently selected calendar date.
class VisitsKpiStrip extends StatelessWidget {
  const VisitsKpiStrip({required this.controller, super.key});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Obx(() {
        final items = controller.visitsForSelectedDate;
        final pending = items
            .where((v) => v.syncStatus == SyncStatus.pending)
            .length;
        final failed = items
            .where((v) => v.syncStatus == SyncStatus.failed)
            .length;
        final synced = controller.syncedForSelectedDate;

        return Row(
          children: [
            _KpiTile(
              label: TrKeys.kpiTotal.tr,
              value: '${items.length}',
              color: theme.colorScheme.onSurface,
              icon: HugeIcons.strokeRoundedStore01,
            ),
            const SizedBox(width: 8),
            _KpiTile(
              label: TrKeys.kpiSynced.tr,
              value: '$synced',
              color: isDark ? AppColors.successDark : AppColors.success,
              icon: HugeIcons.strokeRoundedCloudCheck,
            ),
            const SizedBox(width: 8),
            _KpiTile(
              label: TrKeys.kpiPending.tr,
              value: '$pending',
              color: isDark ? AppColors.warningDark : AppColors.warning,
              icon: HugeIcons.strokeRoundedClock01,
            ),
            const SizedBox(width: 8),
            _KpiTile(
              label: TrKeys.kpiFailed.tr,
              value: '$failed',
              color: isDark ? AppColors.dangerDark : AppColors.danger,
              icon: HugeIcons.strokeRoundedCloudAlert,
            ),
          ],
        );
      }),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final List<List<dynamic>> icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HugeIcon(icon: icon, color: color, size: 13),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
