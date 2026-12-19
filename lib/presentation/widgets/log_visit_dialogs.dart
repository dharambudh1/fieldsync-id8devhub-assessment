import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';

/// Confirmation dialogs used by [LogVisitScreen].
class LogVisitDialogs {
  LogVisitDialogs._();

  static Future<bool> confirmDelete(
    BuildContext context, {
    required String shopName,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(TrKeys.deleteDialogTitle.tr),
        content: Text(TrKeys.deleteDialogBody.trParams({'shop': shopName})),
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
    return result == true;
  }

  static Future<bool> confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(TrKeys.discardTitle.tr),
        content: Text(TrKeys.discardBody.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(TrKeys.keepEditing.tr),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(TrKeys.discardAction.tr),
          ),
        ],
      ),
    );
    return result == true;
  }
}
