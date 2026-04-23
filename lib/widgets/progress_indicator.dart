import 'package:flutter/material.dart' hide ProgressIndicator;
import 'package:true_voice/theme/app_theme.dart';

class ProgressIndicator extends StatelessWidget {
  const ProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final step = index + 1;
        final isDone = step < currentStep;
        final isCurrent = step == currentStep;

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: step == totalSteps ? 0 : 6),
            height: 3,
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.accentCoral
                  : isCurrent
                  ? const Color(0xFF7A2A1A)
                  : AppColors.borderDefault,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
