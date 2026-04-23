import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_voice/state/task_progress_provider.dart';
import 'package:true_voice/theme/app_theme.dart';
import 'package:true_voice/widgets/card_container.dart';
import 'package:true_voice/widgets/custom_button.dart';
import 'package:true_voice/widgets/screen_shell.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  const LoadingScreen({super.key});

  static const route = '/loading';

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  static const _messages = [
    'Analyzing your weakness...',
    'Identifying sound patterns...',
    'Building your personal plan...',
    'Finalizing your schedule...',
  ];

  late final AnimationController _controller;
  bool _animationComplete = false;
  bool _planReady = false;
  bool _didNavigate = false;

  double get _progress => 0.12 + (_controller.value * 0.88);

  int get _messageIndex {
    final index = (_controller.value * _messages.length).floor();
    return index.clamp(0, _messages.length - 1);
  }

  double get _orbScale => 0.9 + (_controller.value * 0.18);

  double get _ringScale => 0.82 + ((_controller.value * 0.35) % 0.35);

  List<String> _detectingItems(String focusArea, String currentWord) {
    final normalizedFocus = focusArea.trim().isEmpty
        ? 'Pronunciation fundamentals'
        : focusArea.trim();
    final normalizedWord = currentWord.trim().isEmpty
        ? 'today\'s word'
        : currentWord;
    return [
      normalizedFocus,
      '$normalizedWord sound precision',
      'Word stress and speaking fluency',
    ];
  }

  void _goHome() {
    if (_didNavigate || !mounted) {
      return;
    }
    _didNavigate = true;
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _tryNavigate() {
    if (_animationComplete && _planReady) {
      _goHome();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 2200),
          )
          ..addListener(() {
            if (mounted) {
              setState(() {});
            }
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _animationComplete = true;
              _tryNavigate();
            }
          })
          ..forward();

    Future.microtask(() async {
      await ref.read(taskProgressProvider.notifier).generatePlan();
      if (!mounted) {
        return;
      }
      final state = ref.read(taskProgressProvider);
      _planReady = state.planStatus == AppRequestStatus.success;
      _tryNavigate();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskProgressProvider);
    final textTheme = Theme.of(context).textTheme;
    final focusArea = state.currentPlan?.focusArea ?? state.weaknessInput;
    final currentWord = state.currentDay?.word ?? 'today\'s word';
    final detectingItems = _detectingItems(focusArea, currentWord);

    return ScreenShell(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.88,
        child: Stack(
          children: [
            Positioned(
              top: 24,
              left: 18,
              child: _FloatingGlow(
                size: 180,
                color: AppColors.accentCoral.withValues(alpha: 0.12),
                scale: _orbScale,
              ),
            ),
            Positioned(
              right: 0,
              top: 120,
              child: _FloatingGlow(
                size: 120,
                color: AppColors.accentSoft.withValues(alpha: 0.14),
                scale: _ringScale,
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.96, end: 1.0),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [Color(0xFFFF7A52), Color(0xFF7A2FFF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentCoral.withValues(
                              alpha: 0.32,
                            ),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: ClipOval(
                          child: Image.asset(
                            'logo.png',
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'AI AT WORK',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentCoral,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      _messages[_messageIndex],
                      key: ValueKey(_messageIndex),
                      style: textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mapping sound patterns and structuring your daily challenge plan.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: _progress,
                      backgroundColor: AppColors.borderDefault,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accentCoral,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Preparing your plan...', style: textTheme.bodySmall),
                  if (state.planStatus == AppRequestStatus.error) ...[
                    const SizedBox(height: 8),
                    Text(
                      state.errorMessage ?? 'Could not generate your plan.',
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFFF4444),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 22),
                  CardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DETECTING', style: textTheme.labelMedium),
                        const SizedBox(height: 8),
                        _LoadingLine(text: '• ${detectingItems[0]}'),
                        _LoadingLine(
                          text: '• ${detectingItems[1]}',
                          muted: true,
                        ),
                        _LoadingLine(
                          text: '• ${detectingItems[2]}',
                          subdued: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    label: state.planStatus == AppRequestStatus.error
                        ? 'Retry'
                        : 'View My Plan',
                    onPressed: state.planStatus == AppRequestStatus.error
                        ? () {
                            ref
                                .read(taskProgressProvider.notifier)
                                .generatePlan();
                          }
                        : _goHome,
                    icon: Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingGlow extends StatelessWidget {
  const _FloatingGlow({
    required this.size,
    required this.color,
    required this.scale,
  });

  final double size;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _LoadingLine extends StatelessWidget {
  const _LoadingLine({
    required this.text,
    this.muted = false,
    this.subdued = false,
  });

  final String text;
  final bool muted;
  final bool subdued;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: textTheme.bodyLarge?.copyWith(
          color: subdued
              ? AppColors.textMuted
              : muted
              ? const Color(0xFF7C7C98)
              : AppColors.textPrimary,
        ),
      ),
    );
  }
}
