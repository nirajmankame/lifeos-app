import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/lifeos_feedback.dart';

class AiHealthCoachScreen extends ConsumerStatefulWidget {
  const AiHealthCoachScreen({super.key});

  @override
  ConsumerState<AiHealthCoachScreen> createState() =>
      _AiHealthCoachScreenState();
}

class _AiHealthCoachScreenState extends ConsumerState<AiHealthCoachScreen>
    with SingleTickerProviderStateMixin {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final AnimationController _avatarPulseCtrl;
  bool _isThinking = false;

  static const _promptChips = [
    "Analyze Today's Diet",
    'Suggest My Next Meal',
    'Improve My Sleep',
    "Adjust Today's Schedule",
    'Review My Weekly Progress',
  ];

  @override
  void initState() {
    super.initState();
    _avatarPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _avatarPulseCtrl.stop();
    } else if (!_avatarPulseCtrl.isAnimating) {
      _avatarPulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _avatarPulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _isThinking) return;
    _inputCtrl.clear();
    setState(() => _isThinking = true);
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 420));
    final today = ref.read(todayIsoProvider);
    await ref.read(repositoryProvider).sendCoachPrompt(text, today);
    invalidateLifeosData(ref);
    if (!mounted) return;
    setState(() => _isThinking = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    final messages = ref.watch(coachMessagesProvider).valueOrNull ?? const [];
    final insight = ref.watch(coachDailyInsightProvider).valueOrNull ??
        'Log your meals, water, and activity to unlock personalized guidance.';
    final sync = ref.watch(syncStatusProvider).valueOrNull;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              children: [
                // Header
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _avatarPulseCtrl,
                      builder: (_, child) {
                        final alpha =
                            reduced ? 0.16 : 0.16 + 0.12 * _avatarPulseCtrl.value;
                        return Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.softMint.withValues(alpha: 0.3),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.softMint
                                    .withValues(alpha: alpha),
                                blurRadius: 14,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: const Icon(
                        Icons.auto_awesome,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Personal Health Coach',
                            style: AppTypography.headlineMd,
                          ),
                          Text(
                            (sync?.isOnline ?? false)
                                ? 'On-Device Coach · Tailored to your routine'
                                : 'Offline · Tailored to your routine',
                            style: AppTypography.labelMd
                                .copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Highlighted Daily Insight Card
                LifeosTintedInsightCard(
                  title: 'Daily Insight',
                  body: insight,
                  icon: Icons.lightbulb_outline,
                  badgeText: 'Est. · Live Data',
                ),
                const SizedBox(height: AppSpacing.lg),

                // Chat Feed
                for (final msg in messages) ...[
                  if (msg.sender == 'user')
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppRadii.lg),
                            topRight: Radius.circular(AppRadii.sm),
                            bottomLeft: Radius.circular(AppRadii.lg),
                            bottomRight: Radius.circular(AppRadii.lg),
                          ),
                        ),
                        child: Text(
                          msg.messageText,
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.onPrimary),
                        ),
                      ),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
                        ),
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceCard,
                          border: Border.fromBorderSide(
                            BorderSide(color: AppColors.outlineSubtle),
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(AppRadii.sm),
                            topRight: Radius.circular(AppRadii.lg),
                            bottomLeft: Radius.circular(AppRadii.lg),
                            bottomRight: Radius.circular(AppRadii.lg),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (msg.tag != null) ...[
                              Text(
                                msg.tag!,
                                style: AppTypography.labelMd.copyWith(
                                    color: AppColors.accentOrange),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                            ],
                            Text(msg.messageText, style: AppTypography.bodyMd),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              HealthCalculator.formatIsoTime12h(msg.createdAt),
                              style: AppTypography.labelMd.tabular,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],

                if (_isThinking)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: LifeosTypingIndicator(),
                    ),
                  ),
              ],
            ),
          ),

          // Prompt Chips & Input Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Suggested actions', style: AppTypography.labelMd),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _promptChips.map((chip) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: LifeosChip(
                          label: chip,
                          selected: false,
                          onTap: () => _sendMessage(chip),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        onSubmitted: _sendMessage,
                        decoration: InputDecoration(
                          hintText: 'Ask LIFEOS Coach anything...',
                          border: OutlineInputBorder(
                            borderRadius: AppRadii.fullAll,
                            borderSide:
                                const BorderSide(color: AppColors.outline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadii.fullAll,
                            borderSide:
                                const BorderSide(color: AppColors.outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: AppRadii.fullAll,
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _sendMessage(_inputCtrl.text),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.send,
                            size: 20,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
