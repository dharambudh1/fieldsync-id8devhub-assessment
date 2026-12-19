import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/visit_enums.dart';
import '../controllers/visits_controller.dart';
import 'status_badges.dart';

/// Compact search input (with clear button) and outcome filter chips.
class VisitsFilterBar extends StatefulWidget {
  const VisitsFilterBar({required this.controller, super.key});

  final VisitsController controller;

  @override
  State<VisitsFilterBar> createState() => _VisitsFilterBarState();
}

class _VisitsFilterBarState extends State<VisitsFilterBar> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final subtleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Column(
        children: [
          Obx(
            () => TextField(
              controller: _searchCtrl,
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: TrKeys.searchHint.tr,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
                prefixIcon: Center(
                  widthFactor: 1,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedSearch01,
                    color: subtleText,
                    size: 16,
                  ),
                ),
                suffixIcon: controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          controller.setSearchQuery('');
                        },
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedCancel01,
                          color: subtleText,
                          size: 16,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipItem(
                    label: TrKeys.filterAll.tr,
                    selected: controller.outcomeFilter.value == null,
                    onTap: () => controller.setOutcomeFilter(null),
                    theme: theme,
                    subtleBg: subtleBg,
                    subtleText: subtleText,
                    borderColor: borderColor,
                  ),
                  ...VisitOutcome.values.map(
                    (o) => _FilterChipItem(
                      label: OutcomeBadge.labelFor(o),
                      selected: controller.outcomeFilter.value == o,
                      onTap: () => controller.setOutcomeFilter(o),
                      theme: theme,
                      subtleBg: subtleBg,
                      subtleText: subtleText,
                      borderColor: borderColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.theme,
    required this.subtleBg,
    required this.subtleText,
    required this.borderColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;
  final Color subtleBg;
  final Color subtleText;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: selected ? theme.colorScheme.onPrimary : subtleText,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primary,
      backgroundColor: subtleBg,
      side: BorderSide(
        color: selected ? theme.colorScheme.primary : borderColor,
      ),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
    ),
  );
}
