import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/theme/app_colors.dart';
import '../../data/datasources/firestore_photo_store.dart';

/// Square cover thumbnail for a visit's photos with expand and count badges.
/// Tapping opens the swipeable full-screen photo viewer.
class VisitPhotoThumbnail extends StatelessWidget {
  const VisitPhotoThumbnail({
    required this.localPaths,
    required this.remoteUrls,
    required this.onTap,
    super.key,
  });

  final List<String> localPaths;
  final List<String> remoteUrls;
  final VoidCallback onTap;

  int get _count => localPaths.length > remoteUrls.length
      ? localPaths.length
      : remoteUrls.length;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final firstLocal =
        localPaths.isNotEmpty && File(localPaths.first).existsSync()
        ? localPaths.first
        : null;
    final firstRemote = remoteUrls.isNotEmpty ? remoteUrls.first : null;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 72,
              height: 72,
              color: isDark
                  ? AppColors.darkSurfaceSubtle
                  : AppColors.lightSurfaceSubtle,
              child: firstLocal != null
                  ? Image.file(File(firstLocal), fit: BoxFit.cover)
                  : _remoteOrFallback(firstRemote),
            ),
          ),
          if (_count > 1)
            Positioned(
              left: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '+${_count - 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedMaximize02,
                color: Colors.white,
                size: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _remoteOrFallback(String? url) {
    if (url != null &&
        url.isNotEmpty &&
        !FirestorePhotoStore.isFirestoreRef(url)) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Center(
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedImageNotFound01,
            color: AppColors.lightTextMuted,
            size: 22,
          ),
        ),
      );
    }
    return const Center(
      child: HugeIcon(
        icon: HugeIcons.strokeRoundedImage01,
        color: AppColors.lightTextMuted,
        size: 22,
      ),
    );
  }
}
