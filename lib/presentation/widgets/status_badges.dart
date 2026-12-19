import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit_enums.dart';

/// Pill badge showing remote synchronization state and optional retry count.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({required this.status, this.retryCount = 0, super.key});

  final SyncStatus status;
  final int retryCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (color, icon, label) = switch (status) {
      SyncStatus.synced => (
        isDark ? AppColors.successDark : AppColors.success,
        HugeIcons.strokeRoundedCloudCheck,
        TrKeys.syncSynced.tr,
      ),
      SyncStatus.syncing => (
        isDark ? AppColors.infoDark : AppColors.info,
        HugeIcons.strokeRoundedCloudUpload,
        TrKeys.syncSyncing.tr,
      ),
      SyncStatus.pending => (
        isDark ? AppColors.warningDark : AppColors.warning,
        HugeIcons.strokeRoundedClock01,
        TrKeys.syncPending.tr,
      ),
      SyncStatus.failed => (
        isDark ? AppColors.dangerDark : AppColors.danger,
        HugeIcons.strokeRoundedCloudAlert,
        retryCount > 0
            ? '${TrKeys.syncFailed.tr} ($retryCount)'
            : TrKeys.syncFailed.tr,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(icon: icon, color: color, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact badge showing the recorded [VisitOutcome] with its HugeIcon.
class OutcomeBadge extends StatelessWidget {
  const OutcomeBadge({required this.outcome, super.key});

  final VisitOutcome outcome;

  static List<List<dynamic>> iconFor(VisitOutcome outcome) => switch (outcome) {
    VisitOutcome.orderPlaced => HugeIcons.strokeRoundedCheckmarkCircle02,
    VisitOutcome.followUp => HugeIcons.strokeRoundedCalendar03,
    VisitOutcome.shopClosed => HugeIcons.strokeRoundedStoreRemove01,
    VisitOutcome.noOrder => HugeIcons.strokeRoundedCancelCircle,
    VisitOutcome.demoDone => HugeIcons.strokeRoundedPresentation01,
  };

  static Color colorFor(VisitOutcome outcome, {required bool isDark}) =>
      switch (outcome) {
        VisitOutcome.orderPlaced =>
          isDark ? AppColors.successDark : AppColors.success,
        VisitOutcome.followUp => isDark ? AppColors.infoDark : AppColors.info,
        VisitOutcome.shopClosed =>
          isDark ? AppColors.warningDark : AppColors.warning,
        VisitOutcome.noOrder =>
          isDark ? AppColors.outcomeNoOrderDark : AppColors.outcomeNoOrder,
        VisitOutcome.demoDone =>
          isDark ? AppColors.outcomeDemoDark : AppColors.outcomeDemo,
      };

  static String labelFor(VisitOutcome outcome) => switch (outcome) {
    VisitOutcome.orderPlaced => TrKeys.outcomeOrderPlaced.tr,
    VisitOutcome.followUp => TrKeys.outcomeFollowUp.tr,
    VisitOutcome.shopClosed => TrKeys.outcomeShopClosed.tr,
    VisitOutcome.noOrder => TrKeys.outcomeNoOrder.tr,
    VisitOutcome.demoDone => TrKeys.outcomeDemoDone.tr,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = colorFor(outcome, isDark: isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.09),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(icon: iconFor(outcome), color: color, size: 13),
          const SizedBox(width: 5),
          Text(
            labelFor(outcome),
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
