import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';

/// Floating previous/next navigation arrow overlaid on the swipeable viewer.
class ImageViewerArrow extends StatelessWidget {
  const ImageViewerArrow({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final Alignment alignment;
  final List<List<dynamic>> icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: IconButton.filled(
        tooltip: tooltip,
        onPressed: enabled ? onTap : null,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.55),
          disabledBackgroundColor: Colors.black.withValues(alpha: 0.2),
        ),
        icon: HugeIcon(
          icon: icon,
          color: enabled ? Colors.white : Colors.white38,
          size: 22,
        ),
      ),
    ),
  );
}

/// Placeholder shown when a photo cannot be loaded on this device.
class MissingPhotoPlaceholder extends StatelessWidget {
  const MissingPhotoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HugeIcon(
          icon: HugeIcons.strokeRoundedImageNotFound01,
          color: Colors.white54,
          size: 48,
        ),
        const SizedBox(height: 12),
        Text(
          TrKeys.unavailablePhoto.tr,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    ),
  );
}
