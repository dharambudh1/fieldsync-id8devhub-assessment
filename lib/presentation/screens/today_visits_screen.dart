import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/visits_controller.dart';
import '../widgets/language_menu_button.dart';
import '../widgets/visit_card.dart';
import '../widgets/visits_date_bar.dart';
import '../widgets/visits_dialogs.dart';
import '../widgets/visits_empty_state.dart';
import '../widgets/visits_filter_bar.dart';
import '../widgets/visits_kpi_strip.dart';
import '../widgets/visits_network_bar.dart';

/// Primary screen listing visits for the chosen date with a live
/// [LinearProgressIndicator] directly below the AppBar.
class TodayVisitsScreen extends StatelessWidget {
  const TodayVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VisitsController>();
    final auth = Get.find<AuthController>();
    final themeCtrl = Get.find<ThemeController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final agent = auth.activeAgent.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                agent?.name ?? TrKeys.visitsTitle.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                controller.isRemoteConfigured
                    ? TrKeys.firestoreLive.tr
                    : TrKeys.localFallback.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: subtleText,
                ),
              ),
            ],
          );
        }),
        actions: [
          const LanguageMenuButton(),
          Obx(
            () => IconButton(
              tooltip: TrKeys.syncAllTooltip.tr,
              onPressed: controller.hasActiveSyncing
                  ? null
                  : () => controller.syncAllPending(force: true),
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedCloudUpload,
                color: controller.pendingCountAll > 0
                    ? (isDark ? AppColors.infoDark : AppColors.info)
                    : theme.colorScheme.onSurface,
                size: 20,
              ),
            ),
          ),
          Obx(
            () => IconButton(
              tooltip: themeCtrl.isDark
                  ? TrKeys.switchToLight.tr
                  : TrKeys.switchToDark.tr,
              onPressed: themeCtrl.toggleTheme,
              icon: HugeIcon(
                icon: themeCtrl.isDark
                    ? HugeIcons.strokeRoundedSun03
                    : HugeIcons.strokeRoundedMoon02,
                color: theme.colorScheme.onSurface,
                size: 20,
              ),
            ),
          ),
          IconButton(
            tooltip: TrKeys.logoutTooltip.tr,
            onPressed: () => VisitsDialogs.confirmLogout(
              context: context,
              auth: auth,
              controller: controller,
            ),
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedLogout03,
              color: theme.colorScheme.onSurface,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Obx(
            () => LinearProgressIndicator(
              value: controller.syncProgressValue,
              minHeight: 3.5,
              backgroundColor: subtleBg,
              valueColor: AlwaysStoppedAnimation<Color>(
                controller.failedCountAll > 0
                    ? (isDark ? AppColors.dangerDark : AppColors.danger)
                    : (controller.pendingCountAll > 0
                          ? (isDark ? AppColors.warningDark : AppColors.warning)
                          : (isDark
                                ? AppColors.successDark
                                : AppColors.success)),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          VisitsNetworkBar(controller: controller),
          Divider(color: borderColor, height: 1),
          VisitsDateBar(controller: controller),
          Divider(color: borderColor, height: 1),
          VisitsKpiStrip(controller: controller),
          VisitsFilterBar(controller: controller),
          Expanded(
            child: Obx(() {
              final visits = controller.visitsForSelectedDate;
              if (visits.isEmpty) return const VisitsEmptyState();
              return RefreshIndicator(
                onRefresh: () => controller.syncAllPending(force: true),
                child: ListView.separated(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
                  itemCount: visits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final visit = visits[index];
                    return VisitCard(
                      visit: visit,
                      onEdit: () => controller.openEditVisit(visit),
                      onDelete: () => VisitsDialogs.confirmDelete(
                        context: context,
                        controller: controller,
                        visit: visit,
                      ),
                      onRetry: () => controller.retryVisit(visit.id),
                      onOpenImage: () => controller.openImageViewer(visit),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openCreateVisit,
        icon: HugeIcon(
          icon: HugeIcons.strokeRoundedAdd01,
          color: theme.colorScheme.onPrimary,
          size: 20,
        ),
        label: Text(
          TrKeys.logVisitCta.tr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
