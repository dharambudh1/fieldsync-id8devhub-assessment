import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/visit_strings.dart';
import 'core/l10n/app_translations.dart';
import 'core/l10n/tr_keys.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bindings/initial_binding.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/locale_controller.dart';
import 'presentation/controllers/theme_controller.dart';
import 'presentation/routes/app_routes.dart';
import 'presentation/screens/image_viewer_screen.dart';
import 'presentation/screens/log_visit_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/today_visits_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase when platform config exists; otherwise fall back to
  // the persistent local outbox so the repo always runs in one command.
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (_) {
    debugPrint(VisitStrings.firebaseFallbackLog);
  }

  final prefs = await SharedPreferences.getInstance();
  await AppDependencies.register(prefs: prefs, firebaseReady: firebaseReady);

  final auth = Get.find<AuthController>();
  final savedAgent = prefs.getString(AppConstants.activeAgentIdKey);
  final initialRoute =
      (savedAgent != null &&
          savedAgent.isNotEmpty &&
          auth.agents.any((a) => a.id == savedAgent))
      ? AppRoutes.visits
      : AppRoutes.login;

  runApp(FieldSyncApp(initialRoute: initialRoute));
}

/// Root widget configuring GetX routing, translations (EN/HI/GU), theming,
/// adaptive transitions, and global tap-outside keyboard dismissal.
class FieldSyncApp extends StatelessWidget {
  const FieldSyncApp({required this.initialRoute, super.key});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final localeCtrl = Get.find<LocaleController>();

    return Obx(
      () => GetMaterialApp(
        title: TrKeys.appName.tr,
        debugShowCheckedModeBanner: false,
        translations: AppTranslations(),
        locale: localeCtrl.locale.value,
        fallbackLocale: const Locale('en', 'US'),
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeCtrl.themeMode.value,
        defaultTransition: Platform.isIOS
            ? Transition.cupertino
            : Transition.rightToLeft,
        // Dismiss active input focus when tapping any non-interactive area.
        builder: (_, child) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: initialRoute,
        getPages: [
          GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
          GetPage(
            name: AppRoutes.visits,
            page: () => const TodayVisitsScreen(),
            binding: VisitsBinding(),
          ),
          GetPage(
            name: AppRoutes.logVisit,
            page: () => const LogVisitScreen(),
            binding: LogVisitBinding(),
          ),
          GetPage(
            name: AppRoutes.imageViewer,
            page: () => const ImageViewerScreen(),
          ),
        ],
      ),
    );
  }
}
