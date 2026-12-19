import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/visit_enums.dart';
import '../controllers/log_visit_controller.dart';
import 'app_alerts.dart';
import 'status_badges.dart';
import 'visit_card_parts.dart';

/// Displays visit ID, sync status, timestamps, error details, and the
/// manual retry button on the Create / Edit visit screen.
class VisitMetadataCard extends StatelessWidget {
  const VisitMetadataCard({required this.controller, super.key});

  final LogVisitController controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;

    return Obx(() {
      final existing = controller.editingVisit.value;
      final shortLen = controller.currentId.length.clamp(0, 8);
      final shortId = controller.currentId.substring(0, shortLen).toUpperCase();

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: controller.currentId),
                      );
                      AppAlerts.info(TrKeys.visitIdCopied.tr);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: subtleBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedTag01,
                            color: subtleText,
                            size: 12,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'ID: $shortId',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: subtleText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  SyncStatusBadge(
                    status: existing?.syncStatus ?? SyncStatus.pending,
                    retryCount: existing?.retryCount ?? 0,
                  ),
                ],
              ),
              if (existing != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    VisitMetaTime(
                      icon: HugeIcons.strokeRoundedCalendarAdd01,
                      label: TrKeys.createdLabel.tr,
                      value: AppDateUtils.formatDateTime(existing.createdAt),
                      color: subtleText,
                    ),
                    VisitMetaTime(
                      icon: HugeIcons.strokeRoundedClock04,
                      label: TrKeys.updatedLabel.tr,
                      value: AppDateUtils.formatDateTime(existing.updatedAt),
                      color: subtleText,
                    ),
                  ],
                ),
                if (existing.lastError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    existing.lastError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.dangerDark : AppColors.danger,
                    ),
                  ),
                ],
                if (existing.needsSync) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: controller.isRetrying.value
                        ? null
                        : controller.retryUpload,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedRefresh,
                      color: isDark ? AppColors.infoDark : AppColors.info,
                      size: 16,
                    ),
                    label: Text(
                      controller.isRetrying.value
                          ? TrKeys.retrying.tr
                          : TrKeys.retryUpload.tr,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      );
    });
  }
}
