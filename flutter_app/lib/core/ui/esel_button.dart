import 'package:flutter/widgets.dart';
import '../design/tokens.g.dart';
import '../design/typography.dart';
import 'esel_pressable.dart';

enum EselButtonVariant { primary, secondary, text }

class EselButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final EselButtonVariant variant;
  final bool? isPrimary;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final double? width;
  final bool enabled;

  const EselButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = EselButtonVariant.primary,
    this.isPrimary,
    this.icon,
    this.leading,
    this.trailing,
    this.width,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Border? border;

    final resolvedVariant = isPrimary != null
        ? (isPrimary! ? EselButtonVariant.primary : EselButtonVariant.secondary)
        : variant;

    switch (resolvedVariant) {
      case EselButtonVariant.primary:
        bg = enabled ? EselColors.ink : EselColors.sub;
        fg = EselColors.paper;
        break;
      case EselButtonVariant.secondary:
        bg = EselColors.paper;
        fg = enabled ? EselColors.ink : EselColors.muted;
        border = Border.all(color: EselColors.hairline);
        break;
      case EselButtonVariant.text:
        bg = const Color(0x00000000);
        fg = enabled ? EselColors.ink : EselColors.muted;
        break;
    }

    final leadWidget =
        leading ?? (icon != null ? Icon(icon, size: 18, color: fg) : null);

    // 모션 무드보드 B7·B8: 켜지고 꺼질 때 색이 200ms로 바뀌고, 문구가 바뀌면 위로 굴러 바뀐다(240ms).
    final calm = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final labelText = Text(
      label,
      key: ValueKey(label),
      textAlign: TextAlign.center,
      style: EselTypography.label(fontSize: 15.0, color: fg),
    );
    return EselPressable(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      semanticsLabel: label,
      child: AnimatedContainer(
        duration: calm ? Duration.zero : const Duration(milliseconds: 200),
        curve: EselMotion.easeOut,
        width: width,
        constraints: const BoxConstraints(minHeight: EselSizes.button),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(EselRadius.pill),
          border: border,
        ),
        child: Row(
          mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadWidget != null) ...[leadWidget, const SizedBox(width: 8.0)],
            Flexible(
              child: calm
                  ? labelText
                  : ClipRect(
                      child: AnimatedSwitcher(
                        duration: EselMotion.issueRoll,
                        switchInCurve: EselMotion.easeOut,
                        switchOutCurve: EselMotion.easeOut,
                        transitionBuilder: (child, animation) {
                          final incoming = child.key == ValueKey(label);
                          final offset = Tween<Offset>(
                            begin: incoming
                                ? const Offset(0, 1)
                                : const Offset(0, -1),
                            end: Offset.zero,
                          ).animate(animation);
                          // 나가는 문구는 빨리 흐려져 두 문구가 겹쳐 읽히지 않게 한다.
                          return FadeTransition(
                            opacity: CurvedAnimation(
                              parent: animation,
                              curve: incoming
                                  ? const Interval(0.3, 1)
                                  : const Interval(0.6, 1),
                            ),
                            child: SlideTransition(
                              position: offset,
                              child: child,
                            ),
                          );
                        },
                        child: labelText,
                      ),
                    ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8.0), trailing!],
          ],
        ),
      ),
    );
  }
}
