import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Standard 150ms fade transition for all non-player navigation,
/// respecting system reduce-motion settings.
Route<T> editorialFadeRoute<T>(BuildContext context, Widget page) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionDuration:
        reduceMotion ? Duration.zero : AppTheme.fadeDuration,
    reverseTransitionDuration:
        reduceMotion ? Duration.zero : AppTheme.fadeDuration,
    transitionsBuilder: (_, animation, _, child) {
      if (reduceMotion) return child;
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

/// Shared-element expansion curve from the mini-player into the full-screen player.
Route<T> expandPlayerRoute<T>(BuildContext context, Widget playerScreen) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => playerScreen,
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320),
    reverseTransitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 260),
    transitionsBuilder: (_, animation, _, child) {
      if (reduceMotion) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: child,
        ),
      );
    },
  );
}
