import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../features/audio/presentation/providers/audio_player_controller.dart';
import '../../features/audio/presentation/screens/now_playing_screen.dart';
import '../router/app_router.dart';

/// Makes tapping the "Continue Reading" row of the home-screen prayer widget
/// (see PrayerWidgetProvider.kt) resume playback at the exact surah/ayah
/// shown there and land on Now Playing — instead of just opening the app to
/// Home and leaving the user to find their place again.
///
/// `home_widget` surfaces widget taps two ways depending on whether the app
/// was already running: [HomeWidget.initiallyLaunchedFromHomeWidget] for a
/// cold start, [HomeWidget.widgetClicked] for a warm one. Both need
/// handling — a real device is at least as likely to already have the app
/// in memory as not.
class HomeWidgetDeepLinkHandler extends ConsumerStatefulWidget {
  const HomeWidgetDeepLinkHandler({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HomeWidgetDeepLinkHandler> createState() => _HomeWidgetDeepLinkHandlerState();
}

class _HomeWidgetDeepLinkHandlerState extends ConsumerState<HomeWidgetDeepLinkHandler> {
  StreamSubscription<Uri?>? _clickSub;

  @override
  void initState() {
    super.initState();
    _clickSub = HomeWidget.widgetClicked.listen(_handleUri);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (mounted) _handleUri(initialUri);
    });
  }

  @override
  void dispose() {
    _clickSub?.cancel();
    super.dispose();
  }

  void _handleUri(Uri? uri) {
    if (uri == null || uri.host != 'continue-reading') return;

    final surahNumber = int.tryParse(uri.queryParameters['surah'] ?? '');
    final ayahNumber = int.tryParse(uri.queryParameters['ayah'] ?? '');
    if (surahNumber == null) return;

    ref.read(audioPlayerControllerProvider.notifier).playSurah(surahNumber, startAyahNumber: ayahNumber ?? 1);
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const NowPlayingScreen(showBackButton: false)),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
