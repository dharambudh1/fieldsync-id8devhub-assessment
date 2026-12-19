import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../controllers/locale_controller.dart';

/// Reusable language selector menu (English, Hindi, Gujarati).
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final localeCtrl = Get.find<LocaleController>();
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return PopupMenuButton<String>(
      tooltip: TrKeys.changeLanguage.tr,
      onSelected: localeCtrl.selectLocale,
      icon: HugeIcon(
        icon: HugeIcons.strokeRoundedLanguageCircle,
        color: onSurface,
        size: 20,
      ),
      itemBuilder: (_) => LocaleController.supported
          .map(
            (lang) => PopupMenuItem<String>(
              value: lang.code,
              child: Obx(
                () => Row(
                  children: [
                    Text(
                      lang.label,
                      style: TextStyle(
                        fontWeight: localeCtrl.currentCode == lang.code
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    if (localeCtrl.currentCode == lang.code) ...[
                      const Spacer(),
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                        color: Theme.of(context).colorScheme.secondary,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
