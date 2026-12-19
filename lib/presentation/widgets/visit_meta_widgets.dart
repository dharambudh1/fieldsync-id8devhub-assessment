import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/constants/visit_strings.dart';
import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';

/// Inline danger banner showing the failure reason and a live countdown
/// until the next automatic exponential-backoff retry.
class VisitErrorBanner extends StatefulWidget {
  const VisitErrorBanner({required this.message, this.nextRetryAt, super.key});

  final String message;
  final DateTime? nextRetryAt;

  @override
  State<VisitErrorBanner> createState() => _VisitErrorBannerState();
}

class _VisitErrorBannerState extends State<VisitErrorBanner> {
  Timer? _ticker;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant VisitErrorBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nextRetryAt != widget.nextRetryAt) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _ticker?.cancel();
    _secondsLeft = _remainingSeconds();
    if (_secondsLeft > 0) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final next = _remainingSeconds();
        setState(() => _secondsLeft = next);
        if (next <= 0) _ticker?.cancel();
      });
    }
  }

  int _remainingSeconds() {
    final target = widget.nextRetryAt;
    if (target == null) return 0;
    final diff = target.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final danger = isDark ? AppColors.dangerDark : AppColors.danger;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedAlert02,
            color: danger,
            size: 14,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              widget.message,
              style: TextStyle(
                fontSize: 11.5,
                color: danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_secondsLeft > 0) ...[
            const SizedBox(width: 6),
            Text(
              TrKeys.retryInSeconds.trParams({'secs': '$_secondsLeft'}),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: danger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact timestamp label (`Created: ...` / `Updated: ...`).
class VisitMetaTime extends StatelessWidget {
  const VisitMetaTime({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final List<List<dynamic>> icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      HugeIcon(icon: icon, color: color, size: 12),
      const SizedBox(width: 4),
      Text(
        VisitStrings.metaTimestamp(label, value),
        style: TextStyle(fontSize: 11, color: color),
      ),
    ],
  );
}

/// Compact pill showing photo count beside the visit outcome badge.
class PhotoSyncChip extends StatelessWidget {
  const PhotoSyncChip({
    required this.label,
    required this.bg,
    required this.border,
    required this.textColor,
    super.key,
  });

  final String label;
  final Color bg;
  final Color border;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: HugeIcons.strokeRoundedImage01,
          color: textColor,
          size: 12,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    ),
  );
}
