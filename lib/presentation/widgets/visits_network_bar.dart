import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/network/network_mode.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/visits_controller.dart';

/// Displays live connectivity status, synced ratio, and the reviewer
/// network simulator chips (`Auto`, `Online`, `Offline`, `Flaky`).
class VisitsNetworkBar extends StatelessWidget {
  const VisitsNetworkBar({required this.controller, super.key});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final success = isDark ? AppColors.successDark : AppColors.success;
    final danger = isDark ? AppColors.dangerDark : AppColors.danger;

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        children: [
          Obx(
            () => Row(
              children: [
                HugeIcon(
                  icon: controller.effectiveOnline
                      ? HugeIcons.strokeRoundedWifi01
                      : HugeIcons.strokeRoundedWifiOff01,
                  color: controller.effectiveOnline ? success : danger,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    controller.networkMode.value == NetworkMode.flaky
                        ? TrKeys.signalFlaky.tr
                        : (controller.effectiveOnline
                              ? TrKeys.signalConnected.tr
                              : TrKeys.signalOffline.tr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: controller.effectiveOnline ? success : danger,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  TrKeys.syncedRatio.trParams({
                    'synced': '${controller.syncedForSelectedDate}',
                    'total': '${controller.totalForSelectedDate}',
                  }),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: subtleText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: NetworkMode.values.map((mode) {
                  final selected = controller.networkMode.value == mode;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        switch (mode) {
                          NetworkMode.auto => TrKeys.networkAuto.tr,
                          NetworkMode.online => TrKeys.networkOnline.tr,
                          NetworkMode.offline => TrKeys.networkOffline.tr,
                          NetworkMode.flaky => TrKeys.networkFlaky.tr,
                        },
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? theme.colorScheme.onPrimary
                              : subtleText,
                        ),
                      ),
                      selected: selected,
                      onSelected: (_) => controller.setNetworkMode(mode),
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: subtleBg,
                      side: BorderSide(
                        color: selected
                            ? theme.colorScheme.primary
                            : borderColor,
                      ),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
