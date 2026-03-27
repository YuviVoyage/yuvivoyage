// lib/widgets/common/app_widgets.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';

// ── App Card ─────────────────────────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final BorderRadius? borderRadius;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap != null
          ? () {
              HapticFeedback.lightImpact();
              onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color ?? (isDark ? AppColors.cardDark : AppColors.cardLight),
            borderRadius: borderRadius ?? BorderRadius.circular(18),
            boxShadow: [
              isDark ? AppColors.cardShadowDark : AppColors.cardShadow
            ],
            border: border,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Gradient FAB ─────────────────────────────────────────────────────────────
class GradientFAB extends StatelessWidget {
  final VoidCallback onPressed;
  const GradientFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onPressed();
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          shape: BoxShape.circle,
          boxShadow: [AppColors.fabShadow],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}

// ── Orange Button ─────────────────────────────────────────────────────────────
class OrangeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final bool small;
  final IconData? icon;

  const OrangeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = false,
    this.small = false,
    this.icon,
  });

  @override
  State<OrangeButton> createState() => _OrangeButtonState();
}

class _OrangeButtonState extends State<OrangeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween(begin: 1.0, end: 0.95)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _ctrl.forward();
      },
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: widget.fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: widget.small ? 18 : 28,
            vertical: widget.small ? 8 : 13,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(widget.small ? 12 : 16),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
              else ...[
                if (widget.icon != null) ...[
                  Icon(widget.icon,
                      color: Colors.white, size: widget.small ? 16 : 20),
                  const SizedBox(width: 6),
                ],
                Text(widget.label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: widget.small ? 13 : 15,
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Ghost Button ─────────────────────────────────────────────────────────────
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool small;

  const GhostButton(
      {super.key, required this.label, this.onPressed, this.small = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: small ? 14 : 22, vertical: small ? 7 : 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(small ? 10 : 14),
          border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Text(label,
            style: TextStyle(
              color: isDark ? AppColors.textDark : AppColors.textLight,
              fontWeight: FontWeight.w700,
              fontSize: small ? 12 : 14,
            )),
      ),
    );
  }
}

// ── Danger Button ─────────────────────────────────────────────────────────────
class DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool small;

  const DangerButton(
      {super.key, required this.label, this.onPressed, this.small = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: small ? 14 : 22, vertical: small ? 7 : 10),
        decoration: BoxDecoration(
          color: AppColors.redLight,
          borderRadius: BorderRadius.circular(small ? 10 : 14),
        ),
        child: Text(label,
            style: TextStyle(
              color: AppColors.red,
              fontWeight: FontWeight.w700,
              fontSize: small ? 12 : 14,
            )),
      ),
    );
  }
}

// ── Filter Chip Row ─────────────────────────────────────────────────────────────
class FilterChipRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final Color? activeColor;

  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (ctx, i) {
          final opt = options[i];
          final isActive = opt == selected;
          return GestureDetector(
            onTap: () => onSelect(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? (activeColor ?? AppColors.accent)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: isActive
                    ? null
                    : Border.all(
                        color: Theme.of(ctx).brightness == Brightness.dark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
              ),
              child: Text(opt,
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : (Theme.of(ctx).brightness == Brightness.dark
                            ? AppColors.text2Dark
                            : AppColors.text2Light),
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 13,
                  )),
            ),
          );
        },
      ),
    );
  }
}

// ── Tag Chip ─────────────────────────────────────────────────────────────────
class TagChip extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? bgColor;

  const TagChip({super.key, required this.label, this.color, this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor ?? AppColors.accentLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
            color: color ?? AppColors.accent,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          )),
    );
  }
}

// ── Icon Box ─────────────────────────────────────────────────────────────────
class IconBox extends StatelessWidget {
  final String icon;
  final Color? bgColor;
  final double size;

  const IconBox({super.key, required this.icon, this.bgColor, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor ?? AppColors.accentLight,
        borderRadius: BorderRadius.circular(size / 2.8),
      ),
      child: Center(child: Text(icon, style: TextStyle(fontSize: size * 0.44))),
    );
  }
}

// ── Search Bar ─────────────────────────────────────────────────────────────────
class AppSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final VoidCallback? onClear;

  const AppSearchBar({
    super.key,
    required this.controller,
    this.placeholder = 'Search...',
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [isDark ? AppColors.cardShadowDark : AppColors.cardShadow],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: placeholder,
          border: InputBorder.none,
          prefixIcon:
              const Icon(Icons.search, color: AppColors.text2Light, size: 20),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    controller.clear();
                    onClear?.call();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// ── Empty State ─────────────────────────────────────────────────────────────────
class EmptyStateWidget extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 52),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 14),
            Text(title,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.text2Dark
                          : AppColors.text2Light,
                    ),
                textAlign: TextAlign.center),
            if (ctaLabel != null) ...[
              const SizedBox(height: 20),
              OrangeButton(label: ctaLabel!, onPressed: onCta, small: true),
            ],
          ],
        ),
      ),
    );
  }
}

// ── SOS Button ─────────────────────────────────────────────────────────────────
class SOSButton extends StatelessWidget {
  final VoidCallback onPressed;
  const SOSButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.heavyImpact();
        onPressed();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF453A), Color(0xFFFF0000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.red.withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🆘', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Text('SOS — Call 112',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 0.5,
                )),
          ],
        ),
      ),
    );
  }
}

// ── Confirm Dialog ─────────────────────────────────────────────────────────────
Future<bool?> showConfirmDialog(BuildContext context, String message) =>
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('⚠️ Confirm', textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

// ── Section Label ─────────────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(text.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.text2Dark
                : AppColors.text2Light,
          )),
    );
  }
}

// ── Upload Card ─────────────────────────────────────────────────────────────────
class UploadCardWidget extends StatelessWidget {
  final String label;
  final String? previewUrl;
  final VoidCallback onTap;
  final String note;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  const UploadCardWidget({
    super.key,
    required this.label,
    this.previewUrl,
    required this.onTap,
    required this.note,
    this.onView,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasFile = previewUrl != null && previewUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hasFile
                  ? AppColors.accentLight
                  : (isDark ? AppColors.cardDark : AppColors.bgLight),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasFile
                    ? AppColors.accent
                    : (isDark ? AppColors.borderDark : AppColors.borderLight),
                width: hasFile ? 1.5 : 1,
                style: hasFile ? BorderStyle.solid : BorderStyle.solid,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                      child: Text(hasFile ? '✅' : '📎',
                          style: const TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hasFile ? 'File attached' : 'Choose file',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.textDark
                                : AppColors.textLight)),
                    Text(note,
                        style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.text2Dark
                                : AppColors.text2Light)),
                  ],
                )),
                if (hasFile)
                  Text('Change',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent)),
              ],
            ),
          ),
        ),
        if (hasFile) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              if (onView != null)
                Expanded(
                    child: GestureDetector(
                  onTap: onView,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Center(
                        child: Text('👁️ View',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent))),
                  ),
                )),
              if (onView != null && onDownload != null)
                const SizedBox(width: 8),
              if (onDownload != null)
                Expanded(
                    child: GestureDetector(
                  onTap: onDownload,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Center(
                        child: Text('⬇️ Download',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.blue))),
                  ),
                )),
            ],
          ),
        ],
      ],
    );
  }
}

// ── Shimmer loading ─────────────────────────────────────────────────────────────
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 80,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE8E8E8),
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}

// ── Field Row ─────────────────────────────────────────────────────────────────
class FieldRow extends StatelessWidget {
  final String label;
  final Widget child;

  const FieldRow({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.text2Dark
                    : AppColors.text2Light,
              )),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

// ── Screen Scaffold with proper bottom padding ─────────────────────────────────
class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? fab;
  final List<Widget>? actions;
  final bool showBack;
  final Widget? bottomNavigationBar;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.fab,
    this.actions,
    this.showBack = true,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: showBack
            ? IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.cardDark
                        : AppColors.cardLight,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [AppColors.cardShadow],
                  ),
                  child: const Icon(Icons.chevron_left,
                      color: AppColors.accent, size: 24),
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: actions,
      ),
      body: body,
      floatingActionButton: fab,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
