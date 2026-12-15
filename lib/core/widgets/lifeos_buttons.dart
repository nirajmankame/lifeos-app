import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class LifeosPrimaryButton extends StatefulWidget {
  const LifeosPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.xxl,
      vertical: AppSpacing.lg,
    ),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool isLoading;
  final EdgeInsetsGeometry padding;

  @override
  State<LifeosPrimaryButton> createState() => _LifeosPrimaryButtonState();
}

class _LifeosPrimaryButtonState extends State<LifeosPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;
    final dur = AppMotion.resolve(context, AppMotion.stateChange);

    return AnimatedOpacity(
      duration: dur,
      opacity: disabled ? 0.6 : 1.0,
      child: AnimatedScale(
        duration: dur,
        curve: AppMotion.stateChangeCurve,
        scale: _pressed && !disabled ? 0.98 : 1.0,
        child: Material(
          color: AppColors.primary,
          borderRadius: AppRadii.fullAll,
          child: InkWell(
            borderRadius: AppRadii.fullAll,
            onTap: disabled ? null : widget.onPressed,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            child: Padding(
              padding: widget.padding,
              child: AnimatedSwitcher(
                duration: dur,
                child: widget.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Flexible(
                            child: Text(
                              widget.label,
                              style: AppTypography.labelLg
                                  .copyWith(color: AppColors.onPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.trailingIcon != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              widget.trailingIcon,
                              size: 18,
                              color: AppColors.onPrimary,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LifeosSecondaryButton extends StatefulWidget {
  const LifeosSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.xxl,
      vertical: AppSpacing.lg,
    ),
  });

  final String label;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;

  @override
  State<LifeosSecondaryButton> createState() => _LifeosSecondaryButtonState();
}

class _LifeosSecondaryButtonState extends State<LifeosSecondaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.stateChange);
    return AnimatedScale(
      duration: dur,
      curve: AppMotion.stateChangeCurve,
      scale: _pressed && widget.onPressed != null ? 0.98 : 1.0,
      child: Material(
        color: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.fullAll,
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
        child: InkWell(
          borderRadius: AppRadii.fullAll,
          splashColor: AppColors.primaryTint,
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Padding(
            padding: widget.padding,
            child: Center(
              child: Text(
                widget.label,
                style:
                    AppTypography.labelLg.copyWith(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LifeosIconButton extends StatelessWidget {
  const LifeosIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.showBadgeDot = false,
    this.backgroundColor = AppColors.surfaceCard,
    this.borderColor = AppColors.outlineSubtle,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final bool showBadgeDot;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: backgroundColor,
        shape: CircleBorder(side: BorderSide(color: borderColor, width: 1)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 20, color: iconColor),
                if (showBadgeDot)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.accentOrange,
                        shape: BoxShape.circle,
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

class LifeosQuickActionTile extends StatelessWidget {
  const LifeosQuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.lgAll,
        side: const BorderSide(color: AppColors.outlineSubtle, width: 1),
      ),
      child: InkWell(
        borderRadius: AppRadii.lgAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color:
                      isAccent ? AppColors.accentTint : AppColors.primaryTint,
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color:
                      isAccent ? AppColors.accentOrange : AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.textPrimary),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
