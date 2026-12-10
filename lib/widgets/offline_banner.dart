import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.isOffline});

  final bool isOffline;

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    // Keep an invisible child mounted so offline state changes can animate.
    final warning = const Color(0xFFFFB74D);
    final colors = Theme.of(context).colorScheme;

    return AnimatedSize(
      duration: _duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: _duration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.12),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: isOffline
              ? Semantics(
                  key: const ValueKey('offline-banner-visible'),
                  container: true,
                  liveRegion: true,
                  label: "You're offline. Showing your last saved exercises.",
                  child: ExcludeSemantics(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: warning.withValues(alpha: 0.12),
                        border: Border.all(
                          color: warning.withValues(alpha: 0.55),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            color: warning,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "You're offline",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: warning,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Showing your last saved exercises',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(
                  key: ValueKey('offline-banner-hidden'),
                ),
        ),
      ),
    );
  }
}
