import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../screens/player_screen.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import 'fade_route.dart';

/// Persistent mini-player pinned above the bottom navigation bar.
/// Has a single top hairline, no shadow, and expands into the full player.
class MiniPlayerBar extends ConsumerWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(playerSnapshotProvider).valueOrNull;
    final item = snapshot?.currentItem;
    if (snapshot == null || item == null) {
      return const SizedBox.shrink();
    }

    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final handler = ref.read(audioHandlerProvider);

    final durMs = snapshot.duration.inMilliseconds;
    final posMs = snapshot.position.inMilliseconds;
    final progress = durMs > 0 ? (posMs / durMs).clamp(0.0, 1.0) : 0.0;

    return Hero(
      tag: 'mardat_player_surface',
      flightShuttleBuilder: (context, _, _, _, _) => Material(
        color: p.background,
        child: const SizedBox.expand(),
      ),
      child: Material(
        color: p.background,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              expandPlayerRoute(context, const PlayerScreen()),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Single top hairline with gold progress indicator overlaid
              Stack(
                children: [
                  Container(height: 1.5, color: p.hairline),
                  FractionallySizedBox(
                    widthFactor: progress,
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(height: 1.5, color: p.gold),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.pageMargin,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    // Play / Pause button in gold
                    Semantics(
                      button: true,
                      label: snapshot.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                      child: InkWell(
                        onTap: snapshot.audioMissing
                            ? null
                            : () {
                                if (snapshot.isPlaying) {
                                  handler.pause();
                                } else {
                                  handler.play();
                                }
                              },
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.gold, width: 1.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: CopticIcon(
                            snapshot.isPlaying
                                ? CopticSvgs.pause
                                : CopticSvgs.play,
                            size: 18,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            style: textTheme.titleMedium?.copyWith(fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            snapshot.audioMissing
                                ? 'التسجيل غير متوفر'
                                : (snapshot.sectionTitle ?? 'مردات الشماس'),
                            style: textTheme.labelSmall?.copyWith(
                              color: snapshot.audioMissing
                                  ? p.oxblood
                                  : p.inkSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        formatDurationLatin(snapshot.position),
                        style: textTheme.labelSmall?.copyWith(
                          color: p.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
