import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class LifeosBottomNavBar extends StatelessWidget {
  const LifeosBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<({String label, IconData icon, IconData activeIcon})>
      _tabs = [
    (label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home),
    (
      label: 'Nutrition',
      icon: Icons.restaurant_outlined,
      activeIcon: Icons.restaurant,
    ),
    (
      label: 'Activity',
      icon: Icons.directions_run_outlined,
      activeIcon: Icons.directions_run,
    ),
    (
      label: 'AI Coach',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome,
    ),
    (label: 'Profile', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.stateChange);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(
          top: BorderSide(color: AppColors.outlineSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final active = index == currentIndex;
              return Expanded(
                child: _NavTabButton(
                  label: tab.label,
                  icon: active ? tab.activeIcon : tab.icon,
                  active: active,
                  duration: dur,
                  onTap: () => onTap(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatefulWidget {
  const _NavTabButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Duration duration;
  final VoidCallback onTap;

  @override
  State<_NavTabButton> createState() => _NavTabButtonState();
}

class _NavTabButtonState extends State<_NavTabButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color =
        widget.active ? AppColors.primary : AppColors.onSurfaceMuted;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: widget.duration,
        scale: _pressed ? 0.95 : 1.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 22, color: color),
              const SizedBox(height: AppSpacing.xs),
              AnimatedDefaultTextStyle(
                duration: widget.duration,
                curve: AppMotion.stateChangeCurve,
                style: AppTypography.labelMd.copyWith(color: color),
                child: Text(widget.label, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
