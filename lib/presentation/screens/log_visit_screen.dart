import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/log_visit_controller.dart';
import '../widgets/log_visit_date_field.dart';
import '../widgets/log_visit_dialogs.dart';
import '../widgets/visit_metadata_card.dart';
import '../widgets/visit_outcome_selector.dart';
import '../widgets/visit_photo_picker.dart';

/// Create / Edit screen with adaptive back navigation, unsaved-changes guard,
/// Delete button when editing, and a floating Save/Update CTA.
class LogVisitScreen extends StatelessWidget {
  const LogVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LogVisitController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!controller.hasUnsavedChanges ||
            await LogVisitDialogs.confirmDiscard(context)) {
          Get.back<void>();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            controller.isEditing
                ? TrKeys.editVisitTitle.tr
                : TrKeys.createVisitTitle.tr,
          ),
          actions: [
            if (controller.isEditing)
              IconButton(
                tooltip: TrKeys.deleteVisitTooltip.tr,
                onPressed: () async {
                  final ok = await LogVisitDialogs.confirmDelete(
                    context,
                    shopName: controller.editingVisit.value?.shopName ?? '',
                  );
                  if (ok) await controller.deleteCurrentVisit();
                },
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedDelete02,
                  color: isDark ? AppColors.dangerDark : AppColors.danger,
                  size: 20,
                ),
              ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(color: borderColor, height: 1),
          ),
        ),
        floatingActionButton: Obx(
          () => FloatingActionButton.extended(
            onPressed: controller.isSaving.value ? null : controller.submit,
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedFloppyDisk,
              color: theme.colorScheme.onPrimary,
              size: 18,
            ),
            label: Text(
              controller.isSaving.value
                  ? TrKeys.savingLabel.tr
                  : (controller.isEditing
                        ? TrKeys.updateVisitCta.tr
                        : TrKeys.saveOfflineCta.tr),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: controller.formKey,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
              children: [
                VisitMetadataCard(controller: controller),
                const SizedBox(height: 18),
                _FormLabel(
                  icon: HugeIcons.strokeRoundedStore01,
                  text: TrKeys.shopNameLabel.tr,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.shopNameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(hintText: TrKeys.shopNameHint.tr),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? TrKeys.shopNameRequired.tr
                      : null,
                ),
                const SizedBox(height: 18),
                LogVisitDateField(controller: controller),
                const SizedBox(height: 18),
                VisitOutcomeSelector(controller: controller),
                const SizedBox(height: 18),
                _FormLabel(
                  icon: HugeIcons.strokeRoundedNote01,
                  text: TrKeys.noteLabel.tr,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.noteController,
                  maxLines: 4,
                  decoration: InputDecoration(hintText: TrKeys.noteHint.tr),
                ),
                const SizedBox(height: 18),
                _FormLabel(
                  icon: HugeIcons.strokeRoundedCamera01,
                  text: TrKeys.photoSectionLabel.tr,
                ),
                const SizedBox(height: 8),
                VisitPhotoPicker(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.icon, required this.text});

  final List<List<dynamic>> icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      HugeIcon(
        icon: icon,
        color: Theme.of(context).colorScheme.onSurface,
        size: 15,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
