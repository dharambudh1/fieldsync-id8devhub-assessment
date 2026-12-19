import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/agent_card.dart';
import '../widgets/agent_pin_dialog.dart';
import '../widgets/language_menu_button.dart';
import '../widgets/login_banners.dart';

/// Entry screen allowing field agents to pick their profile and resume work
/// without losing any previously queued offline visits.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final themeCtrl = Get.find<ThemeController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedWifiDisconnected02,
                color: theme.colorScheme.onPrimary,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Text(TrKeys.appName.tr),
          ],
        ),
        actions: [
          const LanguageMenuButton(),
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
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: borderColor, height: 1),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LoginHeaderBanner(),
                  const SizedBox(height: 18),
                  Text(
                    TrKeys.loginHeading.tr,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    TrKeys.loginSubtitle.tr,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: subtleText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Obx(
                    () => Column(
                      children: auth.agents.map((agent) {
                        final summary =
                            auth.queueSummaries[agent.id] ??
                            (pending: 0, failed: 0);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AgentCard(
                            agent: agent,
                            pendingCount: summary.pending,
                            failedCount: summary.failed,
                            onTap: () async {
                              final unlocked = await AgentPinDialog.prompt(
                                context,
                                agent,
                              );
                              if (unlocked) await auth.login(agent);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const LoginPersistenceNote(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
