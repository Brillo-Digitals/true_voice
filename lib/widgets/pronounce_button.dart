import 'package:flutter/material.dart';
import 'package:true_voice/services/tts_service.dart';
import 'package:true_voice/theme/app_theme.dart';

class PronounceButton extends StatelessWidget {
  const PronounceButton({super.key, required this.text, this.label});

  final String text;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final ok = await TtsService.instance.speak(text);
        if (!context.mounted || ok) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not play pronunciation. Check device TTS settings.'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderDefault),
          color: AppColors.bgSurface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.volume_up_rounded,
              size: 14,
              color: AppColors.accentCoral,
            ),
            if (label != null && label!.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(label!, style: Theme.of(context).textTheme.labelMedium),
            ],
          ],
        ),
      ),
    );
  }
}
