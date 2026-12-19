import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';

/// Swipeable full-screen photo viewer with pinch-to-zoom and prev/next buttons.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({super.key});

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _pageController;
  late final List<String> _localPaths;
  late final List<String> _remoteUrls;
  late final String _title;
  late int _currentIndex;

  int get _total => _localPaths.length > _remoteUrls.length
      ? _localPaths.length
      : _remoteUrls.length;

  @override
  void initState() {
    super.initState();
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    _localPaths =
        (args['localPaths'] as List<dynamic>?)?.whereType<String>().toList() ??
        [];
    _remoteUrls =
        (args['remoteUrls'] as List<dynamic>?)?.whereType<String>().toList() ??
        [];
    _title = args['title'] as String? ?? TrKeys.defaultPhotoTitle.tr;
    final initial = (args['initialIndex'] as int?) ?? 0;
    _currentIndex = _total == 0 ? 0 : initial.clamp(0, _total - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  void _goTo(int index) {
    if (index < 0 || index >= _total) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _total > 1 ? '$_title · ${_currentIndex + 1}/$_total' : _title,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      body: _total == 0
          ? const _MissingImage()
          : Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _total,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (_, index) {
                    final local = index < _localPaths.length
                        ? _localPaths[index]
                        : null;
                    final remote = index < _remoteUrls.length
                        ? _remoteUrls[index]
                        : null;
                    return _ZoomablePhoto(localPath: local, remoteUrl: remote);
                  },
                ),
                if (_total > 1) ...[
                  _NavArrow(
                    alignment: Alignment.centerLeft,
                    icon: HugeIcons.strokeRoundedArrowLeft01,
                    tooltip: TrKeys.prevPhotoTooltip.tr,
                    enabled: _currentIndex > 0,
                    onTap: () => _goTo(_currentIndex - 1),
                  ),
                  _NavArrow(
                    alignment: Alignment.centerRight,
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    tooltip: TrKeys.nextPhotoTooltip.tr,
                    enabled: _currentIndex < _total - 1,
                    onTap: () => _goTo(_currentIndex + 1),
                  ),
                ],
              ],
            ),
    );
  }
}

class _ZoomablePhoto extends StatelessWidget {
  const _ZoomablePhoto({required this.localPath, required this.remoteUrl});

  final String? localPath;
  final String? remoteUrl;

  @override
  Widget build(BuildContext context) {
    final hasLocal =
        localPath != null &&
        localPath!.isNotEmpty &&
        File(localPath!).existsSync();
    final hasRemote = remoteUrl != null && remoteUrl!.isNotEmpty;
    return Center(
      child: InteractiveViewer(
        maxScale: 4,
        child: hasLocal
            ? Image.file(File(localPath!))
            : (hasRemote
                  ? Image.network(
                      remoteUrl!,
                      errorBuilder: (_, _, _) => const _MissingImage(),
                    )
                  : const _MissingImage()),
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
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

class _MissingImage extends StatelessWidget {
  const _MissingImage();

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
