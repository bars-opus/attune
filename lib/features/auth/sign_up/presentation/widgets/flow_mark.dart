import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:flutter/material.dart';

/// The still mark above a stop page's title (X1, a hold, offline, an invite
/// that can't be used; owner 2026-11-30): an icon, or "18+", in soft green
/// rings. Decoration: the title and body say it, so it is never read out.
class FlowMark extends StatelessWidget {
  const FlowMark.icon(IconData this.icon, {super.key}) : text = null;
  const FlowMark.text(String this.text, {super.key}) : icon = null;

  final IconData? icon;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;
    Widget ring(double size, double alpha, Widget child) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: green.withValues(alpha: alpha),
      ),
      child: child,
    );
    final text = this.text;
    return Center(
      child: ExcludeSemantics(
        child: ring(
          152,
          0.06,
          ring(
            116,
            0.09,
            Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child:
                  text == null
                      ? Icon(icon, size: 34, color: flowAccent(context))
                      : Text(
                        text,
                        textDirection: TextDirection.ltr,
                        // A mark, not words: it keeps its size.
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 26,
                          color: flowAccent(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
            ),
          ),
        ),
      ),
    );
  }
}
