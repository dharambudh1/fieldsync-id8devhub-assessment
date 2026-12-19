import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';
import 'status_badges.dart';
import 'visit_card_actions.dart';
import 'visit_card_parts.dart';
import 'visit_photo_thumbnail.dart';

/// Displays all visit fields on the schedule screen: ID, shop name, outcome,
/// note, multi-photo thumbnail + count, timestamps, sync status, and actions.
class VisitCard extends StatelessWidget {
  const VisitCard({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
    required this.onRetry,
    required this.onOpenImage,
    super.key,
  });

  final Visit visit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRetry;
  final VoidCallback onOpenImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final mutedText = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VisitIdChip(fullId: visit.id, shortId: visit.shortId),
                const Spacer(),
                SyncStatusBadge(
                  status: visit.syncStatus,
                  retryCount: visit.retryCount,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedStore01,
                            color: theme.colorScheme.onSurface,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              visit.shopName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          OutcomeBadge(outcome: visit.outcome),
                          if (visit.hasPhoto)
                            PhotoSyncChip(
                              label: TrKeys.photoCount.trParams({
                                'count': '${visit.photoCount}',
                              }),
                              bg: subtleBg,
                              border: borderColor,
                              textColor: subtleText,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (visit.hasPhoto) ...[
                  const SizedBox(width: 12),
                  VisitPhotoThumbnail(
                    localPaths: visit.localPhotoPaths,
                    remoteUrls: visit.remotePhotoUrls,
                    onTap: onOpenImage,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            VisitNoteBox(note: visit.note),
            if (visit.syncStatus == SyncStatus.failed &&
                visit.lastError != null) ...[
              const SizedBox(height: 10),
              VisitErrorBanner(
                message: visit.lastError!,
                nextRetryAt: visit.nextRetryAt,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                VisitMetaTime(
                  icon: HugeIcons.strokeRoundedCalendarAdd01,
                  label: TrKeys.createdLabel.tr,
                  value: AppDateUtils.formatDateTime(visit.createdAt),
                  color: mutedText,
                ),
                VisitMetaTime(
                  icon: HugeIcons.strokeRoundedClock04,
                  label: TrKeys.updatedLabel.tr,
                  value: AppDateUtils.formatDateTime(visit.updatedAt),
                  color: mutedText,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 6),
            VisitCardActions(
              visit: visit,
              onRetry: onRetry,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
