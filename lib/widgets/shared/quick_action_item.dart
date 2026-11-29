import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? borderRadius;
  final double padding;
  final double iconSize;

  const QuickActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.borderRadius,
    this.padding = 16,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: backgroundColor ?? const Color(0xFFF0F4FF),
              shape: borderRadius == null ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: borderRadius != null ? BorderRadius.circular(borderRadius!) : null,
            ),
            child: Icon(
              icon,
              color: iconColor ?? AppColors.primary,
              size: iconSize,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: iconColor ?? AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
