import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';

/// Empty-state placeholder shown when no visits exist for the chosen date.
class VisitsEmptyState extends StatelessWidget {
  const VisitsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Center(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: subtleBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedStoreLocation01,
                color: subtleText,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              TrKeys.emptyVisitsTitle.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              TrKeys.emptyVisitsBody.tr,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: subtleText),
            ),
          ],
        ),
      ),
    );
  }
}
