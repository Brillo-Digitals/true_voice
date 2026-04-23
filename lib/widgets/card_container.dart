import 'package:flutter/material.dart';
import 'package:true_voice/theme/app_theme.dart';

class CardContainer extends StatelessWidget {
  const CardContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.borderColor = AppColors.borderDefault,
    this.backgroundColor = AppColors.bgSurface,
    this.borderRadius = 14,
    this.leadingAccent,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color borderColor;
  final Color backgroundColor;
  final double borderRadius;
  final Color? leadingAccent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accentWidth = leadingAccent == null ? 0.0 : 3.0;

    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor),
        boxShadow: AppTheme.softShadow,
      ),
      child: Stack(
        children: [
          if (leadingAccent != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: accentWidth,
                decoration: BoxDecoration(
                  color: leadingAccent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(borderRadius),
                    bottomLeft: Radius.circular(borderRadius),
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(left: accentWidth),
            child: Padding(padding: padding, child: child),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return card;
    }

    return GestureDetector(onTap: onTap, child: card);
  }
}
