import 'package:flutter/material.dart';

import '../theme/axis_tokens.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: padding ?? const EdgeInsets.all(AxisSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131D2E) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AxisRadii.md),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.09)
              : colorScheme.outline.withValues(alpha: 0.08),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                )
              ]
            : AxisShadows.softGlow,
      ),
      child: child,
    );
  }
}
