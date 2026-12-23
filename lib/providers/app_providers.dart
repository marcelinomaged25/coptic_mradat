import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/guide_charts_repository.dart';
import '../data/xopoc_repository.dart';
import '../models/guide_chart_models.dart';
import '../models/mardat_models.dart';
import '../models/xopoc_models.dart';
import '../services/audio_handler.dart';
import '../services/storage_service.dart';
import '../utils/coptic_calendar.dart';

/// Overridden in main.dart once SharedPreferences, Catalog, and AudioService are initialized.
final catalogProvider = Provider<MardatCatalog>(
  (ref) => throw UnimplementedError('catalogProvider must be overridden'),
);

final storageProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError('storageProvider must be overridden'),
);

final audioHandlerProvider = Provider<MardatAudioHandler>(
  (ref) => throw UnimplementedError('audioHandlerProvider must be overridden'),
);

/// Settings state: theme, text size (3 steps: 0, 1, 2), default speed.
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.textSizeStep,
    required this.defaultSpeed,
  });

  final ThemeMode themeMode;
  final int textSizeStep;
  final double defaultSpeed;

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? textSizeStep,
    double? defaultSpeed,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      textSizeStep: textSizeStep ?? this.textSizeStep,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._storage)
      : super(AppSettings(
          themeMode: _storage.loadThemeMode(),
          textSizeStep: _storage.loadTextSizeStep(),
          defaultSpeed: _storage.loadDefaultSpeed(),
        ));

  final StorageService _storage;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.saveThemeMode(mode);
  }

  Future<void> setTextSizeStep(int step) async {
    final clamped = step.clamp(0, 2);
    state = state.copyWith(textSizeStep: clamped);
    await _storage.saveTextSizeStep(clamped);
  }

  Future<void> setDefaultSpeed(double speed) async {
    state = state.copyWith(defaultSpeed: speed);
    await _storage.saveDefaultSpeed(speed);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(storageProvider));
});

/// Favourites (shared by item ID across all rites).
class FavouritesNotifier extends StateNotifier<Set<String>> {
  FavouritesNotifier(this._storage) : super(_storage.loadFavourites());

  final StorageService _storage;

  Future<void> toggle(String itemId) async {
    final next = Set<String>.from(state);
    if (next.contains(itemId)) {
      next.remove(itemId);
    } else {
      next.add(itemId);
    }
    state = next;
    await _storage.saveFavourites(next);
  }
}

final favouritesProvider =
    StateNotifierProvider<FavouritesNotifier, Set<String>>((ref) {
  return FavouritesNotifier(ref.watch(storageProvider));
});

/// Per-item saved positions + last played item/section ("متابعة من حيث توقفت").
class ListeningProgress {
  const ListeningProgress({
    required this.positionsSec,
    this.lastItemId,
    this.lastSectionId,
  });

  final Map<String, int> positionsSec;
  final String? lastItemId;
  final String? lastSectionId;

  int positionFor(String itemId) => positionsSec[itemId] ?? 0;

  ListeningProgress copyWith({
    Map<String, int>? positionsSec,
    String? lastItemId,
    String? lastSectionId,
    bool clearLast = false,
  }) {
    return ListeningProgress(
      positionsSec: positionsSec ?? this.positionsSec,
      lastItemId: clearLast ? null : (lastItemId ?? this.lastItemId),
      lastSectionId: clearLast ? null : (lastSectionId ?? this.lastSectionId),
    );
  }
}

class ProgressNotifier extends StateNotifier<ListeningProgress> {
  ProgressNotifier(this._storage)
      : super(ListeningProgress(
          positionsSec: _storage.loadPositions(),
          lastItemId: _storage.loadLastItemId(),
          lastSectionId: _storage.loadLastSectionId(),
        ));

  final StorageService _storage;

  void recordPosition(
    String itemId,
    int positionSec, {
    String? sectionId,
  }) {
    final nextMap = Map<String, int>.from(state.positionsSec);
    nextMap[itemId] = positionSec;
    state = state.copyWith(
      positionsSec: nextMap,
      lastItemId: itemId,
      lastSectionId: sectionId ?? state.lastSectionId,
    );
    unawaited(_storage.savePositions(nextMap));
    unawaited(_storage.saveLastPlayed(itemId: itemId, sectionId: sectionId));
  }

  Future<void> clearHistory() async {
    state = const ListeningProgress(positionsSec: {});
    await _storage.clearListeningHistory();
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ListeningProgress>((ref) {
  return ProgressNotifier(ref.watch(storageProvider));
});

/// Live stream of player snapshot from MardatAudioHandler.
final playerSnapshotProvider = StreamProvider<PlayerSnapshot>((ref) async* {
  final handler = ref.watch(audioHandlerProvider);
  yield handler.currentSnapshot;
  yield* handler.snapshotStream;
});

/// Convenience controller to launch playback with saved positions & default speed.
class PlaybackController {
  PlaybackController(this._ref);
  final Ref _ref;

  Future<void> playRite(RiteSection section, {int startIndex = 0}) async {
    final catalog = _ref.read(catalogProvider);
    final items = catalog.itemsForSection(section);
    if (items.isEmpty) return;
    final idx = startIndex.clamp(0, items.length - 1);
    final savedSec = _ref.read(progressProvider).positionFor(items[idx].id);
    final speed = _ref.read(settingsProvider).defaultSpeed;

    await _ref.read(audioHandlerProvider).loadQueue(
          items: items,
          startIndex: idx,
          sectionId: section.id,
          sectionTitle: section.title,
          initialPosition: Duration(seconds: savedSec),
          speed: speed,
          autoPlay: true,
        );
  }

  Future<void> playSingleOrInSection(
    ChantItem item, {
    RiteSection? section,
  }) async {
    final catalog = _ref.read(catalogProvider);
    final resolvedSection = section ?? catalog.firstSectionForItem(item.id);
    if (resolvedSection != null) {
      final items = catalog.itemsForSection(resolvedSection);
      final idx = items.indexWhere((e) => e.id == item.id);
      if (idx >= 0) {
        await playRite(resolvedSection, startIndex: idx);
        return;
      }
    }
    final savedSec = _ref.read(progressProvider).positionFor(item.id);
    final speed = _ref.read(settingsProvider).defaultSpeed;
    await _ref.read(audioHandlerProvider).loadQueue(
          items: [item],
          startIndex: 0,
          sectionId: null,
          sectionTitle: 'مردات الشماس داخل الهيكل',
          initialPosition: Duration(seconds: savedSec),
          speed: speed,
          autoPlay: true,
        );
  }

  Future<bool> resumeLastPlayed() async {
    final progress = _ref.read(progressProvider);
    final lastId = progress.lastItemId;
    if (lastId == null) return false;

    final catalog = _ref.read(catalogProvider);
    final item = catalog.itemsById[lastId];
    if (item == null) return false;

    final sec = progress.lastSectionId != null
        ? catalog.sectionsById[progress.lastSectionId!]
        : catalog.firstSectionForItem(lastId);

    await playSingleOrInSection(item, section: sec);
    return true;
  }
}

final playbackControllerProvider = Provider<PlaybackController>((ref) {
  return PlaybackController(ref);
});

final xopocRepositoryProvider = Provider<XopocRepository>((ref) {
  return XopocRepository();
});

/// Resolves today's Coptic date from device clock, persisting it and falling back
/// to the last resolved Coptic date if the device date cannot be resolved.
final todayCopticDateProvider = Provider<CopticDate>((ref) {
  final storage = ref.watch(storageProvider);
  try {
    final now = DateTime.now();
    if (now.year >= 2000 && now.year <= 2150) {
      final computed = CopticDate.fromGregorian(now);
      unawaited(storage.saveLastCopticDate(computed.toStorageString()));
      return computed;
    }
  } catch (_) {}

  final cached = CopticDate.tryParseStorage(storage.loadLastCopticDate());
  if (cached != null) return cached;
  return CopticDate.fromGregorian(DateTime(2026, 9, 11));
});

final dailyBundleProvider = FutureProvider<DailyBundle>((ref) {
  return ref.watch(xopocRepositoryProvider).loadDailyBundle();
});

final dictionaryProvider = FutureProvider<List<DictionaryEntry>>((ref) {
  return ref.watch(xopocRepositoryProvider).loadDictionary();
});

final encyclopediaProvider = FutureProvider<List<EncyclopediaTopic>>((ref) {
  return ref.watch(xopocRepositoryProvider).loadEncyclopedia();
});

final servicesProvider = FutureProvider<List<ChurchService>>((ref) {
  return ref.watch(xopocRepositoryProvider).loadServices();
});

final guideChartsRepositoryProvider = Provider<GuideChartsRepository>((ref) {
  return GuideChartsRepository();
});

final guideChartsProvider = FutureProvider<List<GuideChart>>((ref) {
  return ref.watch(guideChartsRepositoryProvider).loadCharts();
});

