import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/mardat_repository.dart';
import 'providers/app_providers.dart';
import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/sections_screen.dart';
import 'screens/settings_screen.dart';
import 'services/audio_handler.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/mini_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final catalog = await MardatRepository().loadCatalog();

  late final ProviderContainer rootContainer;
  late final MardatAudioHandler audioHandler;

  void persistPosition(
    String itemId,
    int positionSec, {
    String? sectionId,
  }) {
    rootContainer.read(progressProvider.notifier).recordPosition(
          itemId,
          positionSec,
          sectionId: sectionId,
        );
  }

  try {
    audioHandler = await AudioService.init<MardatAudioHandler>(
      builder: () => MardatAudioHandler(
        onPositionPersist: persistPosition,
        hasAssetCheck: catalog.hasAudioAsset,
      ),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'org.coptic.mardat.audio',
        androidNotificationChannelName: 'مردات وألحان الشماس',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (_) {
    // Safe fallback if background service fails to bind on non-Android hosts.
    audioHandler = MardatAudioHandler(
      onPositionPersist: persistPosition,
      hasAssetCheck: catalog.hasAudioAsset,
    );
  }

  rootContainer = ProviderContainer(
    overrides: [
      catalogProvider.overrideWithValue(catalog),
      storageProvider.overrideWithValue(storage),
      audioHandlerProvider.overrideWithValue(audioHandler),
    ],
  );

  runApp(
    UncontrolledProviderScope(
      container: rootContainer,
      child: const MardatApp(),
    ),
  );
}

class MardatApp extends ConsumerWidget {
  const MardatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'مردات وألحان الشماس',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShell(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    // Keep Riverpod progressProvider synced whenever audio handler persists position.
    // Listen to snapshot changes to ensure live UI updates of "متابعة من حيث توقفت".
  }

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final pages = [
      HomeScreen(
        onOpenRites: () => _selectTab(1),
        onOpenGuide: () => _selectTab(2),
      ),
      const SectionsScreen(),
      const GuideScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : AppTheme.fadeDuration,
        child: KeyedSubtree(
          key: ValueKey(_tabIndex),
          child: pages[_tabIndex],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayerBar(),
          EditorialBottomNav(
            currentIndex: _tabIndex,
            onSelect: _selectTab,
          ),
        ],
      ),
    );
  }
}
