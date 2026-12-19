import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit.dart';
import '../controllers/auth_controller.dart';
import '../controllers/visits_controller.dart';

/// Confirmation dialogs extracted from [TodayVisitsScreen] for readability.
class VisitsDialogs {
  VisitsDialogs._();

  static Future<void> confirmDelete({
    required BuildContext context,
    required VisitsController controller,
    required Visit visit,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(TrKeys.deleteDialogTitle.tr),
        content: Text(
          TrKeys.deleteDialogBody.trParams({'shop': visit.shopName}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(TrKeys.cancel.tr),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(TrKeys.delete.tr),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteVisit(visit);
    }
  }

  static Future<void> confirmLogout({
    required BuildContext context,
    required AuthController auth,
    required VisitsController controller,
  }) async {
    final pending = controller.pendingCountAll;
    final agentName = auth.activeAgent.value?.name ?? TrKeys.visitsTitle.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(TrKeys.switchDialogTitle.tr),
        content: Text(
          pending > 0
              ? TrKeys.switchPendingBody.trParams({
                  'count': '$pending',
                  'agent': agentName,
                })
              : TrKeys.switchNoPending.tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(TrKeys.stay.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(TrKeys.logout.tr),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.logout();
    }
  }
}
