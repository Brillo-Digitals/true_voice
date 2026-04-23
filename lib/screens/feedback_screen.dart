import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/screen_shell.dart';
import 'package:true_voice/widgets/shimmer_placeholder.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  static const route = '/feedback';

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (_requested) {
        return;
      }
      _requested = true;
      final state = ref.read(taskProgressProvider);
      if (state.feedback == null ||
          state.feedback?.sentence != state.userSentence) {
        await ref.read(taskProgressProvider.notifier).generateFeedback();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final feedback = state.feedback;
    final aiResponse = feedback?.aiResponse;
    final userSentence = state.userSentence.trim().isEmpty
        ? '"The city had a fibrant energy I\'d never seen before."'
        : '"${state.userSentence}"';

    return ScreenShell(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentCoral,
                ),
                alignment: Alignment.center,
                child: Text(
                  'AI',
                  style: textTheme.labelLarge?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Coach Articulate', style: textTheme.titleMedium),
                  Text(
                    state.feedbackStatus == AppRequestStatus.loading
                        ? 'Generating feedback now'
                        : 'Reviewing your session now',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          CardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR SENTENCE', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                Text(userSentence, style: textTheme.bodyLarge),
              ],
            ),
          ),
          if (state.feedbackStatus == AppRequestStatus.loading)
            CardContainer(
              leadingAccent: AppColors.accentLime,
              backgroundColor: const Color(0xFF090F09),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CORRECTED',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentLime,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const ShimmerPlaceholder(width: 150, height: 18),
                  const SizedBox(height: 8),
                  const ShimmerPlaceholder(height: 18),
                  const SizedBox(height: 8),
                  const ShimmerPlaceholder(height: 18),
                ],
              ),
            )
          else if (aiResponse != null)
            CardContainer(
              leadingAccent: AppColors.accentLime,
              backgroundColor: const Color(0xFF090F09),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CORRECTED',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentLime,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${aiResponse.improvedSentence}"',
                    style: textTheme.bodyLarge,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1),
                  ),
                  Text('WHAT HAPPENED', style: textTheme.labelMedium),
                  const SizedBox(height: 5),
                  Text(aiResponse.explanation, style: textTheme.bodyMedium),
                ],
              ),
            )
          else
            CardContainer(
              leadingAccent: AppColors.accentLime,
              backgroundColor: const Color(0xFF090F09),
              child: Text(
                state.errorMessage ??
                    'Feedback will appear here once generated.',
                style: textTheme.bodyMedium,
              ),
            ),
          if ((state.feedback?.microInsight ?? '').trim().isNotEmpty)
            CardContainer(
              leadingAccent: AppColors.accentSoft,
              backgroundColor: const Color(0xFF0C0F18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MICRO INSIGHT',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentSoft,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    state.feedback!.microInsight!,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          if (aiResponse != null)
            CardContainer(
              leadingAccent: AppColors.accentCoral,
              backgroundColor: const Color(0xFF0E0B12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SKILL BREAKDOWN', style: textTheme.labelMedium),
                  const SizedBox(height: 8),
                  _ScoreRow(
                    title: 'Pronunciation',
                    score: aiResponse.pronunciationScore,
                    detail: aiResponse.pronunciationReview,
                  ),
                  const SizedBox(height: 10),
                  _ScoreRow(
                    title: 'Meaning Accuracy',
                    score: aiResponse.meaningAccuracyScore,
                    detail: aiResponse.meaningAccuracyReview,
                  ),
                  const SizedBox(height: 10),
                  _ScoreRow(
                    title: 'Natural Usage',
                    score: aiResponse.naturalUsageScore,
                    detail: aiResponse.naturalUsageReview,
                  ),
                ],
              ),
            ),
          CardContainer(
            leadingAccent: AppColors.accentCoral,
            backgroundColor: const Color(0xFF0F0A09),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REMINDER',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.accentCoral,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  aiResponse?.correction ??
                      'V is a voiced F: same lip position, but your throat should buzz.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          CardContainer(
            backgroundColor: const Color(0xFF09110D),
            borderColor: const Color(0xFF152015),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aiResponse?.encouragement ?? 'Strong work today, Uthman.',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.accentLime,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your awareness is growing. Keep going, one day at a time.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          CustomButton(
            label: state.feedbackStatus == AppRequestStatus.error
                ? 'Retry Feedback'
                : 'See My Streak',
            onPressed: state.feedbackStatus == AppRequestStatus.error
                ? () =>
                      ref.read(taskProgressProvider.notifier).generateFeedback()
                : () => Navigator.pushNamed(context, '/progress'),
            icon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.title,
    required this.score,
    required this.detail,
  });

  final String title;
  final int score;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safe = score.clamp(1, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: textTheme.titleMedium),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1320),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.accentCoral),
              ),
              child: Text('$safe/10', style: textTheme.labelMedium),
            ),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          minHeight: 7,
          value: safe / 10,
          backgroundColor: AppColors.borderDefault,
          valueColor: const AlwaysStoppedAnimation<Color>(
            AppColors.accentCoral,
          ),
        ),
        const SizedBox(height: 6),
        Text(detail, style: textTheme.bodySmall),
      ],
    );
  }
}
