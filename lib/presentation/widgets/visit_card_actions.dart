import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';

/// Bottom action strip on [VisitCard].
///
/// - Shows **Retry upload** *only* when the visit still needs sync.
///   Once synced, a subtle "Up to date" confirmation replaces the button.
/// - Omits a duplicate full-screen button because the photo thumbnail
///   itself already displays the expand icon and opens the viewer on tap.
class VisitCardActions extends StatelessWidget {
  const VisitCardActions({
    required this.visit,
    required this.onRetry,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Visit visit;
  final VoidCallback onRetry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final infoColor = isDark ? AppColors.infoDark : AppColors.info;
    final successColor = isDark ? AppColors.successDark : AppColors.success;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: visit.needsSync
                ? TextButton.icon(
                    onPressed: visit.syncStatus == SyncStatus.syncing
                        ? null
                        : onRetry,
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedRefresh,
                      color: infoColor,
                      size: 15,
                    ),
                    label: Text(
                      TrKeys.retryUpload.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: infoColor,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                          color: successColor,
                          size: 14,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            TrKeys.upToDate.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: successColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        IconButton(
          tooltip: TrKeys.editVisitTooltip.tr,
          onPressed: onEdit,
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedPencilEdit02,
            color: subtleText,
            size: 18,
          ),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          tooltip: TrKeys.deleteVisitTooltip.tr,
          onPressed: onDelete,
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedDelete02,
            color: isDark ? AppColors.dangerDark : AppColors.danger,
            size: 18,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
