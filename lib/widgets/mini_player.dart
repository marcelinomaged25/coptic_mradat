import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../screens/player_screen.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import 'fade_route.dart';

/// Floating frosted-glass mini-player that expands into the full PlayerScreen.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Hero(
        tag: 'mardat_player_surface',
        flightShuttleBuilder: (context, _, _, _, _) => Material(
          color: p.bgBottom,
          child: const SizedBox.expand(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    expandPlayerRoute(context, const PlayerScreen()),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        p.cardStart.withValues(alpha: 0.92),
                        p.cardEnd.withValues(alpha: 0.95),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            // Glowing circular play/pause button
                            Semantics(
                              button: true,
                              label: snapshot.isPlaying
                                  ? 'إيقاف مؤقت'
                                  : 'تشغيل',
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
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: CopticIcon(
                                    snapshot.isPlaying
                                        ? CopticSvgs.pause
                                        : CopticSvgs.play,
                                    size: 18,
                                    color: const Color(0xFF48319D),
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
                                    style: textTheme.titleMedium?.copyWith(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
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
                                          ? const Color(0xFFFF9BB0)
                                          : const Color(0xB3EBEBF5),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                formatDurationLatin(snapshot.position),
                                style: textTheme.labelSmall?.copyWith(
                                  color: p.cyanAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Bottom progress line
                      Stack(
                        children: [
                          Container(
                            height: 2.5,
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                          FractionallySizedBox(
                            widthFactor: progress,
                            alignment: AlignmentDirectional.centerStart,
                            child: Container(
                              height: 2.5,
                              color: p.cyanAccent,
                            ),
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
      ),
    );
  }
}
