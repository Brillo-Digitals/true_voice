import 'package:flutter/material.dart';
import 'package:true_voice/theme/app_theme.dart';

enum ButtonVariant { primary, outlined, danger }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == ButtonVariant.primary;
    final isDanger = variant == ButtonVariant.danger;

    Color borderColor = AppColors.accentCoral;
    Color textColor = AppColors.accentCoral;
    Color backgroundColor = Colors.transparent;

    if (isPrimary) {
      borderColor = AppColors.accentCoral;
      textColor = Colors.white;
      backgroundColor = AppColors.accentCoral;
    } else if (isDanger) {
      borderColor = const Color(0xFFFF4444);
      textColor = const Color(0xFFFF4444);
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon == null
            ? const SizedBox.shrink()
            : Icon(icon, size: 18, color: textColor),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          foregroundColor: textColor,
          backgroundColor: backgroundColor,
          elevation: isPrimary ? 2 : 0,
          shadowColor: AppColors.accentCoral.withValues(alpha: 0.3),
          minimumSize: const Size.fromHeight(50),
          textStyle: Theme.of(context).textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(color: borderColor),
          ),
        ),
      ),
    );
  }
}
