import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../screens/player_screen.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import 'fade_route.dart';

/// Docked white mini-player above the bottom navigation bar (never covers list content).
/// Supports dismiss via trailing × button or downward swipe.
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

    return GestureDetector(
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 180) {
          handler.dismissPlayer();
        }
      },
      child: Container(
        color: p.bgCanvas,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        child: Hero(
          tag: 'mardat_player_surface',
          flightShuttleBuilder: (context, _, _, _, _) => Material(
            color: p.bgCanvas,
            child: const SizedBox.expand(),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: p.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.border, width: 0.9),
              boxShadow: [
                BoxShadow(
                  color: p.shadowColor,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    expandPlayerRoute(context, const PlayerScreen()),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: snapshot.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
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
                                  shape: BoxShape.circle,
                                  color: p.gold,
                                ),
                                child: CopticIcon(
                                  snapshot.isPlaying
                                      ? CopticSvgs.pause
                                      : CopticSvgs.play,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item.title,
                                  style: textTheme.titleMedium
                                      ?.copyWith(fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  snapshot.audioMissing
                                      ? 'التسجيل غير متوفر'
                                      : (snapshot.sectionTitle ??
                                          'مردات الشماس'),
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
                          const SizedBox(width: 8),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${formatDurationLatin(snapshot.position)} / ${formatDurationLatin(snapshot.duration)}',
                              style: textTheme.labelSmall?.copyWith(
                                color: p.goldDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Semantics(
                            button: true,
                            label: 'إغلاق المشغّل',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: handler.dismissPlayer,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: CopticIcon(
                                  CopticSvgs.close,
                                  size: 18,
                                  color: p.inkSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stack(
                      children: [
                        Container(height: 3, color: p.creamTint),
                        FractionallySizedBox(
                          widthFactor: progress,
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(height: 3, color: p.gold),
                        ),
                      ],
                    ),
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
