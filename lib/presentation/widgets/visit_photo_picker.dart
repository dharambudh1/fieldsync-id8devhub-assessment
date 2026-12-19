import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/log_visit_controller.dart';

/// Multi-photo picker supporting camera capture, gallery multi-select,
/// live photo count badge, per-photo delete, and tap-to-preview.
class VisitPhotoPicker extends StatelessWidget {
  const VisitPhotoPicker({required this.controller, super.key});

  final LogVisitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Obx(() {
      final count = controller.photoCount;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (count > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: subtleBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                TrKeys.photoCount.trParams({'count': '$count'}),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: subtleText,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 104,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: count,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, index) => _PickerTile(
                  localPath: index < controller.localPhotoPaths.length
                      ? controller.localPhotoPaths[index]
                      : null,
                  remoteUrl: index < controller.remotePhotoUrls.length
                      ? controller.remotePhotoUrls[index]
                      : null,
                  onTap: () => controller.openImageViewer(initialIndex: index),
                  onRemove: () => controller.removePhotoAt(index),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.captureFromCamera,
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedCamera01,
                    color: theme.colorScheme.onSurface,
                    size: 18,
                  ),
                  label: Text(TrKeys.cameraLabel.tr),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.pickMultipleFromGallery,
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedImageAdd02,
                    color: theme.colorScheme.onSurface,
                    size: 18,
                  ),
                  label: Text(
                    count > 0 ? TrKeys.addMoreLabel.tr : TrKeys.galleryLabel.tr,
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.localPath,
    required this.remoteUrl,
    required this.onTap,
    required this.onRemove,
  });

  final String? localPath;
  final String? remoteUrl;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasLocal = localPath != null && File(localPath!).existsSync();
    return Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 104,
              height: 104,
              child: hasLocal
                  ? Image.file(File(localPath!), fit: BoxFit.cover)
                  : (remoteUrl != null && remoteUrl!.isNotEmpty
                        ? Image.network(remoteUrl!, fit: BoxFit.cover)
                        : const ColoredBox(
                            color: AppColors.lightSurfaceSubtle,
                          )),
            ),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedCancel01,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
