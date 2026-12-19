import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/security/agent_pin_verifier.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/agent.dart';

/// Modal 4-digit PIN gate preventing one agent from accidentally or
/// intentionally entering another agent's offline workspace.
class AgentPinDialog extends StatefulWidget {
  const AgentPinDialog({required this.agent, super.key});

  final Agent agent;

  /// Prompts for [agent]'s PIN and returns `true` only if verification passes.
  static Future<bool> prompt(BuildContext context, Agent agent) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AgentPinDialog(agent: agent),
    );
    return result == true;
  }

  @override
  State<AgentPinDialog> createState() => _AgentPinDialogState();
}

class _AgentPinDialogState extends State<AgentPinDialog> {
  final TextEditingController _pinCtrl = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = AgentPinVerifier.verify(
      agentId: widget.agent.id,
      pin: _pinCtrl.text,
    );
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = TrKeys.pinIncorrect.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleBg = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final infoColor = isDark ? AppColors.infoDark : AppColors.info;
    final hintPin = AgentPinVerifier.demoHintFor(widget.agent.id);

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: subtleBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            alignment: Alignment.center,
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedLockPassword,
              color: Theme.of(context).colorScheme.onSurface,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              TrKeys.enterPinTitle.trParams({'agent': widget.agent.name}),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hintPin != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: infoColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: infoColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedInformationCircle,
                      color: infoColor,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        TrKeys.pinHintLabel.trParams({'pin': hintPin}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: infoColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _pinCtrl,
              autofocus: true,
              obscureText: _obscure,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: TrKeys.pinPlaceholder.tr,
                errorText: _error,
                counterText: '',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: HugeIcon(
                    icon: _obscure
                        ? HugeIcons.strokeRoundedView
                        : HugeIcons.strokeRoundedViewOffSlash,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(TrKeys.cancel.tr),
        ),
        FilledButton(onPressed: _submit, child: Text(TrKeys.pinUnlock.tr)),
      ],
    );
  }
}
