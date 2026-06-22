import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ActionButtons extends StatelessWidget {
  final VoidCallback onAddCategory;
  final VoidCallback onAddFood;

  const ActionButtons({
    super.key,
    required this.onAddCategory,
    required this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    // RTL row: food right, category left on screen
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: _FlatButton(
              label: 'زیادکردنی خواردن',
              filled: true,
              onTap: onAddFood,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _FlatButton(
              label: 'زیادکردنی بەش',
              filled: false,
              onTap: onAddCategory,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlatButton extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _FlatButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  static const _outlineGreen = Color(0xFF6BC992);
  static const _outlineGreenText = Color(0xFF45B876);

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : _outlineGreenText;
    final bg = filled ? AppColors.primary : Colors.white;
    final borderColor = filled ? AppColors.primary : _outlineGreen;

    return Material(
      color: bg,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: borderColor, width: filled ? 2 : 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                _PlusBadge(filled: filled, soft: !filled),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusBadge extends StatelessWidget {
  final bool filled;
  final bool soft;

  const _PlusBadge({required this.filled, this.soft = false});

  @override
  Widget build(BuildContext context) {
    final circleColor = filled
        ? Colors.white
        : (soft ? const Color(0xFF6BC992) : AppColors.primary);
    final plusColor = filled
        ? AppColors.primary
        : Colors.white;

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: circleColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.add,
        size: 16,
        color: plusColor,
      ),
    );
  }
}
