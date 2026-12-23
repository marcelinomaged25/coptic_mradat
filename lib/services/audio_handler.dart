import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../models/mardat_models.dart';

class PlayerSnapshot {
  const PlayerSnapshot({
    this.queue = const [],
    this.currentIndex = -1,
    this.sectionId,
    this.sectionTitle,
    this.isPlaying = false,
    this.isLoading = false,
    this.audioMissing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatOne = false,
    this.sleepRemaining,
  });

  final List<ChantItem> queue;
  final int currentIndex;
  final String? sectionId;
  final String? sectionTitle;
  final bool isPlaying;
  final bool isLoading;
  final bool audioMissing;
  final Duration position;
  final Duration duration;
  final double speed;
  final bool repeatOne;
  final Duration? sleepRemaining;

  ChantItem? get currentItem =>
      (currentIndex >= 0 && currentIndex < queue.length)
      ? queue[currentIndex]
      : null;

  bool get hasPrevious => currentIndex > 0;
  bool get hasNext => currentIndex >= 0 && currentIndex < queue.length - 1;

  PlayerSnapshot copyWith({
    List<ChantItem>? queue,
    int? currentIndex,
    String? sectionId,
    String? sectionTitle,
    bool? isPlaying,
    bool? isLoading,
    bool? audioMissing,
    Duration? position,
    Duration? duration,
    double? speed,
    bool? repeatOne,
    Duration? sleepRemaining,
    bool clearSleepTimer = false,
  }) {
    return PlayerSnapshot(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      sectionId: sectionId ?? this.sectionId,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      audioMissing: audioMissing ?? this.audioMissing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatOne: repeatOne ?? this.repeatOne,
      sleepRemaining:
          clearSleepTimer ? null : (sleepRemaining ?? this.sleepRemaining),
    );
  }
}

typedef PositionPersistCallback = void Function(
  String itemId,
  int positionSec, {
  String? sectionId,
});

/// Background audio handler integrating just_audio + audio_service for lock-screen
/// and notification controls in Arabic, continuous rite playback with a brief
/// silence gap, repeat-one, speed control, sleep timer, and missing-asset safety.
class MardatAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  MardatAudioHandler({
    AudioPlayer? player,
    this.onPositionPersist,
    this.hasAssetCheck,
  }) : _player = player ?? AudioPlayer() {
    _init();
  }

  final AudioPlayer _player;
  final PositionPersistCallback? onPositionPersist;
  final bool Function(ChantItem item)? hasAssetCheck;

  static const Duration interItemSilenceGap = Duration(milliseconds: 1200);

  final _snapshotController = StreamController<PlayerSnapshot>.broadcast();
  PlayerSnapshot _snapshot = const PlayerSnapshot();

  PlayerSnapshot get currentSnapshot => _snapshot;
  Stream<PlayerSnapshot> get snapshotStream => _snapshotController.stream;

  Timer? _gapTimer;
  Timer? _sleepTimer;
  DateTime _lastPersistedAt = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlaybackEvent>? _eventSub;

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (_) {
      // Safe fallback in unit tests where platform channels are absent.
    }

    _eventSub = _player.playbackEventStream.listen(_broadcastPlaybackState);

    _playerStateSub = _player.playerStateStream.listen((state) {
      final loading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      } else {
        _emit(_snapshot.copyWith(
          isPlaying: state.playing,
          isLoading: loading,
        ));
      }
    });

    _positionSub = _player.positionStream.listen((pos) {
      _emit(_snapshot.copyWith(position: pos));
      final item = _snapshot.currentItem;
      if (item != null && !_snapshot.audioMissing) {
        final now = DateTime.now();
        if (now.difference(_lastPersistedAt) >= const Duration(seconds: 2)) {
          _lastPersistedAt = now;
          onPositionPersist?.call(
            item.id,
            pos.inSeconds,
            sectionId: _snapshot.sectionId,
          );
        }
      }
    });

    _durationSub = _player.durationStream.listen((dur) {
      if (dur != null && dur > Duration.zero) {
        _emit(_snapshot.copyWith(duration: dur));
      }
    });
  }

  void _emit(PlayerSnapshot next) {
    _snapshot = next;
    if (!_snapshotController.isClosed) {
      _snapshotController.add(next);
    }
  }

  void _broadcastPlaybackState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        if (_snapshot.hasPrevious) MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        if (_snapshot.hasNext) MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: _snapshot.hasPrevious
          ? const [0, 1, 2]
          : const [0, 1],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _snapshot.currentIndex >= 0 ? _snapshot.currentIndex : null,
    ));
  }

  Future<void> loadQueue({
    required List<ChantItem> items,
    required int startIndex,
    String? sectionId,
    String? sectionTitle,
    Duration? initialPosition,
    double? speed,
    bool autoPlay = true,
  }) async {
    _gapTimer?.cancel();
    if (items.isEmpty) return;
    final clampedIndex = startIndex.clamp(0, items.length - 1);

    final mediaItems = items
        .map((it) => MediaItem(
              id: it.id,
              title: it.title,
              album: sectionTitle ?? 'مردات الشماس داخل الهيكل',
              artist: 'مردات وألحان الشماس',
              duration: Duration(seconds: it.durationSec),
            ))
        .toList(growable: false);
    queue.add(mediaItems);

    _emit(_snapshot.copyWith(
      queue: items,
      currentIndex: clampedIndex,
      sectionId: sectionId,
      sectionTitle: sectionTitle,
      speed: speed ?? _snapshot.speed,
    ));

    await _loadCurrentIndex(
      initialPosition: initialPosition,
      autoPlay: autoPlay,
    );
  }

  Future<void> _loadCurrentIndex({
    Duration? initialPosition,
    required bool autoPlay,
  }) async {
    _gapTimer?.cancel();
    final item = _snapshot.currentItem;
    if (item == null) return;

    mediaItem.add(MediaItem(
      id: item.id,
      title: item.title,
      album: _snapshot.sectionTitle ?? 'مردات الشماس داخل الهيكل',
      artist: 'مردات وألحان الشماس',
      duration: Duration(seconds: item.durationSec),
    ));

    final assetExists = hasAssetCheck?.call(item) ?? true;
    if (!assetExists || item.audio.isEmpty) {
      await _player.stop();
      _emit(_snapshot.copyWith(
        isPlaying: false,
        isLoading: false,
        audioMissing: true,
        position: Duration.zero,
        duration: Duration(seconds: item.durationSec),
      ));
      return;
    }

    _emit(_snapshot.copyWith(
      isLoading: true,
      audioMissing: false,
      position: initialPosition ?? Duration.zero,
      duration: Duration(seconds: item.durationSec),
    ));

    try {
      await _player.stop();
      final loadedDur = await _player.setAsset(item.assetPath);
      await _player.setSpeed(_snapshot.speed);

      final effectiveDur = loadedDur ?? Duration(seconds: item.durationSec);
      Duration startPos = initialPosition ?? Duration.zero;
      if (effectiveDur > Duration.zero &&
          startPos >= effectiveDur - const Duration(seconds: 2)) {
        startPos = Duration.zero;
      }
      if (startPos > Duration.zero) {
        await _player.seek(startPos);
      }

      onPositionPersist?.call(
        item.id,
        startPos.inSeconds,
        sectionId: _snapshot.sectionId,
      );

      _emit(_snapshot.copyWith(
        isLoading: false,
        audioMissing: false,
        position: startPos,
        duration: effectiveDur,
      ));

      if (autoPlay) {
        unawaited(_player.play());
      }
    } catch (_) {
      _emit(_snapshot.copyWith(
        isPlaying: false,
        isLoading: false,
        audioMissing: true,
      ));
    }
  }

  void _handleTrackCompleted() {
    final item = _snapshot.currentItem;
    if (item != null) {
      onPositionPersist?.call(item.id, 0, sectionId: _snapshot.sectionId);
    }

    if (_snapshot.repeatOne) {
      _player.seek(Duration.zero);
      unawaited(_player.play());
      return;
    }

    _gapTimer?.cancel();
    _player.pause();
    _player.seek(Duration.zero);
    _emit(_snapshot.copyWith(isPlaying: false, position: Duration.zero));
  }

  Future<void> jumpToIndex(
    int index, {
    Duration? initialPosition,
    bool autoPlay = true,
  }) async {
    if (index < 0 || index >= _snapshot.queue.length) return;
    _persistNow();
    _emit(_snapshot.copyWith(currentIndex: index));
    await _loadCurrentIndex(
      initialPosition: initialPosition,
      autoPlay: autoPlay,
    );
  }

  void _persistNow() {
    final item = _snapshot.currentItem;
    if (item != null && !_snapshot.audioMissing) {
      onPositionPersist?.call(
        item.id,
        _snapshot.position.inSeconds,
        sectionId: _snapshot.sectionId,
      );
    }
  }

  @override
  Future<void> play() async {
    if (_snapshot.audioMissing) return;
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    await _player.play();
  }

  @override
  Future<void> pause() async {
    _gapTimer?.cancel();
    _persistNow();
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    _gapTimer?.cancel();
    _persistNow();
    await _player.stop();
    await super.stop();
  }

  /// Stops playback and clears the current item so the mini-player hides completely
  /// until another recording is played.
  Future<void> dismissPlayer() async {
    _gapTimer?.cancel();
    _sleepTimer?.cancel();
    _persistNow();
    await _player.stop();
    await super.stop();
    _emit(PlayerSnapshot(
      speed: _snapshot.speed,
      repeatOne: _snapshot.repeatOne,
    ));
  }

  @override
  Future<void> seek(Duration position) async {
    if (_snapshot.audioMissing) return;
    await _player.seek(position);
    _emit(_snapshot.copyWith(position: position));
    _persistNow();
  }

  @override
  Future<void> skipToNext() async {
    if (!_snapshot.hasNext) return;
    await jumpToIndex(_snapshot.currentIndex + 1, autoPlay: true);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_snapshot.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    if (!_snapshot.hasPrevious) {
      await seek(Duration.zero);
      return;
    }
    await jumpToIndex(_snapshot.currentIndex - 1, autoPlay: true);
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _emit(_snapshot.copyWith(speed: speed));
  }

  void toggleRepeatOne() {
    _emit(_snapshot.copyWith(repeatOne: !_snapshot.repeatOne));
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null || duration <= Duration.zero) {
      _emit(_snapshot.copyWith(clearSleepTimer: true));
      return;
    }

    _emit(_snapshot.copyWith(sleepRemaining: duration));
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = _snapshot.sleepRemaining;
      if (current == null || current <= const Duration(seconds: 1)) {
        timer.cancel();
        _emit(_snapshot.copyWith(clearSleepTimer: true));
        pause();
      } else {
        _emit(_snapshot.copyWith(
          sleepRemaining: current - const Duration(seconds: 1),
        ));
      }
    });
  }

  Future<void> disposeHandler() async {
    _gapTimer?.cancel();
    _sleepTimer?.cancel();
    await _playerStateSub?.cancel();
    await _positionSub?.cancel();
    await _durationSub?.cancel();
    await _eventSub?.cancel();
    await _player.dispose();
    await _snapshotController.close();
  }
}
