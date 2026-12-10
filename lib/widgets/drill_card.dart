import 'package:flutter/material.dart';

import '../models/drill.dart';

class DrillCard extends StatelessWidget {
  const DrillCard({super.key, required this.drill, this.onTap, this.trailing});

  final Drill drill;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final tags = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            drill.targetMusclesLabel,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: colors.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            drill.equipmentLabel,
            style: textTheme.labelMedium?.copyWith(
              color: colors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return Card(
      color: colors.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outline.withValues(alpha: 0.35)),
      ),
      // Clip the InkWell feedback to the card's rounded outline.
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (trailing != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: trailing!,
                          ),
                        tags,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: tags),
                      if (trailing != null) trailing!,
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              Text(
                drill.displayTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                drill.body,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final label = Text(
                    'VIEW EXERCISE',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  );
                  final arrow = Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: colors.primary,
                  );

                  if (constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label,
                        Align(
                          alignment: Alignment.centerRight,
                          child: arrow,
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      label,
                      const Spacer(),
                      arrow,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
