import 'dart:async';
import 'dart:io';

import 'dart:ui' show AppExitResponse;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants/build_flavor.dart';
import 'utils/platform_utils.dart' as plat;
import 'utils/app_storage.dart';
import 'l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart'; // §legacy: selectedAudioPathProvider
// remains a StateProvider because it is a trivial value holder mutated from 5
// call sites via `.notifier).state =`. Riverpod 3's Notifier marks `state`
// @protected, so external assignment would require a wrapper method and
// updating every consumer — not worth it for a single String? slot.
import 'package:go_router/go_router.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/transcription_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/cloud_llm_settings_screen.dart';
import 'screens/hotkey_settings_screen.dart';
import 'screens/local_llm_settings_screen.dart';
import 'screens/speaker_management_screen.dart';
import 'screens/model_management_screen.dart';
import 'screens/history_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/about_screen.dart';
import 'screens/storage_screen.dart';
import 'screens/synthesize_screen.dart';
import 'screens/browser_synthesize_screen.dart';
import 'screens/browser_models_screen.dart';
import 'screens/voice_clone_wizard_screen.dart';
import 'screens/translate_screen.dart';
import 'screens/voice_bake_screen.dart';
import 'screens/edit_audio_screen.dart';
import 'screens/live_translate_screen.dart';
import 'screens/subtitle_overlay_screen.dart';
import 'screens/music_transcription_screen.dart';
import 'screens/transcript_compare_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/transcript_workspace_screen.dart';
import 'services/watch_folder_service.dart';
import 'services/audio_service.dart';
import 'services/batch_queue_service.dart';
import 'services/desktop_open_with_bridge.dart';
import 'services/diagnostics_service.dart';
import 'services/dictation_service.dart';
import 'native/env_helpers_import.dart';
import 'services/espeak_data_service.dart';
import 'services/history_service.dart';
import 'services/crash_breadcrumb_service.dart';
import 'services/log_service.dart';
import 'services/native_licenses.dart';
import 'services/security_scoped_bookmarks.dart';
import 'services/share_intake_service.dart';
import 'services/speaker_id_service.dart';
import 'services/transcription_service.dart';
import 'services/baked_catalog_loader.dart';
import 'services/model_service.dart';
import 'services/hotkey_service.dart';
import 'services/preset_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';
import 'native/crispembed_import.dart' show CrispEmbed;
import 'engines/transcription_engine.dart'; // Use engine TranscriptionSegment

/// Desktop-side argv intake — populated in [main] from the args
/// Flutter passes after the executable name. Linux `.desktop`
/// launches with `Exec=crisper_weaver %F` feed file paths here;
/// macOS `Open With` (when fully wired in a future pass) will
/// route through the same list. The CrisperWeaverApp's
/// postFrameCallback drains this into ShareIntakeService.acceptPaths
/// once the provider graph is up.
List<String> _bootArgs = const [];

/// One headless Android keyboard request. Skip the app's permission dialogs,
/// audio session, network services, history and persistent logging.
@pragma('vm:entry-point')
Future<void> dictationMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('crisperweaver/dictation');
  channel.setMethodCallHandler(DictationService().handle);
  await channel.invokeMethod<void>('ready');
}

void main(List<String> args) async {
  _bootArgs = List<String>.unmodifiable(args);
  WidgetsFlutterBinding.ensureInitialized();

  // Install the global handlers before any plugin or filesystem bootstrap.
  // A failure during startup should become a usable recovery window, not a
  // process that silently disappears before the first Flutter frame.
  FlutterError.onError = (details) {
    Log.instance.e(
      'flutter',
      details.exceptionAsString(),
      error: details.exception,
      stack: details.stack,
    );
    FlutterError.presentError(details);
  };
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    // A Windows GUI process (subsystem:windows, double-clicked from
    // Explorer) has no console attached, so its stdio handle is invalid.
    // `IOSink.writeln` only queues the bytes — the write fails later in the
    // event loop, out of reach of any try/catch, and arrives here as
    // `FileSystemException: writeFrom failed, path = ''
    // (OS Error: The handle is invalid, errno = 6)` — issue #35. Logging
    // *that* would mirror another line to the same dead handle and fail
    // again, which is why the report shows it repeating at boot. Disarm the
    // console mirror once and swallow it; the ring buffer, the Logs screen,
    // and the session log file keep every line.
    if (Log.isConsoleWriteFailure(error)) {
      Log.instance.disableConsoleMirror(reason: '$error');
      return true;
    }
    Log.instance.e('uncaught', '$error', error: error, stack: stack);
    return true;
  };

  try {
    await _bootstrap();
  } catch (error, stack) {
    debugPrint('CrisperWeaver startup failed: $error\n$stack');
    try {
      Log.instance.e('startup', 'Application bootstrap failed',
          error: error, stack: stack);
    } catch (_) {
      // The log sink itself can be the component that failed. The recovery UI
      // below intentionally has no plugin or provider dependencies.
    }
    runApp(_StartupFailureApp(error: error, stack: stack));
  }
}

Future<void> _bootstrap() async {
  // Resolve the Windows layout before any service opens a data file. If
  // both the portable directory and Application Support are inaccessible,
  // use the startup recovery screen rather than partially starting the app.
  if (plat.isWindows) await AppStorage.root();

  // Pin kokoro's F0Ntrain + decoder-body compute graphs to CPU on
  // Apple Silicon Metal. Set BEFORE any libcrispasr session opens —
  // the C side reads these via env_bool() inside
  // kokoro_init_from_file. Workaround for an AdainResBlk1d Metal
  // kernel divergence localised by the upstream bisect on
  // 2026-05-17; remaining stages (text encoder, BERT, predictor
  // duration LSTM, iSTFTNet generator) still get Metal acceleration.
  // Drop this once upstream fixes AdainResBlk1d on Metal.
  applyKokoroMetalWorkaround();

  // Point libespeak-ng at the bundled espeak-ng-data/ so kokoro's
  // in-process phonemizer can initialise on platforms where the user
  // doesn't have espeak-ng installed system-wide (Windows + macOS .app
  // releases ship the data dir alongside the runtime). Must fire before
  // the first kokoro session opens — CrispASR reads
  // CRISPASR_ESPEAK_DATA_PATH once in phonemize_espeak_lib. Android is
  // handled separately: the assets bundle gets extracted to the docs
  // dir on first launch and the path is set via the explicitOverride.
  applyKokoroEspeakDataPath();

  // Android can't dlopen a directory of phoneme tables straight out
  // of the APK (it's a zip). EspeakDataService extracts the bundled
  // espeak-ng-data/ asset to the app's docs dir on first launch and
  // calls applyKokoroEspeakDataPath with the resulting path so
  // libespeak-ng's init points at writable files. No-op on every
  // other platform.
  await EspeakDataService.ensureExtractedAndSetEnv();

  // just_audio ships native code for iOS/Android/macOS/web only. On
  // Windows and Linux it has no platform implementation, which crashes
  // every player call with MissingPluginException(disposeAllPlayers).
  // Route those two platforms through libmpv via just_audio_media_kit.
  if (plat.isWindows || plat.isLinux) {
    JustAudioMediaKit.ensureInitialized();
  }

  // Persist the rolling session log from the very first line so bug reports
  // always have the startup trail on disk.
  await Log.instance.enableFileSink(true);
  await Log.instance.logBootBanner();
  Log.instance.i('main', 'CrisperWeaver starting',
      fields: {'level': Log.instance.minLevel.tag});

  // A native abort inside libcrispasr kills this process without unwinding
  // Dart, so the rolling log above never gets flushed and the user has
  // nothing to report (#33, #34, #21). The breadcrumb is a separate,
  // synchronously-written file that records what we were about to ask the
  // native side to do; if it is still here now, the previous run died doing
  // it. Read it before anything else can decide to overwrite it.
  await CrashBreadcrumb.initialize();
  CrashBreadcrumb.consumePendingAtStartup();
  final priorCrash = CrashBreadcrumb.pendingAtStartup;
  if (priorCrash != null) {
    Log.instance.w('main', 'previous run ended inside a native call',
        fields: priorCrash.toJson().map((k, v) => MapEntry(k, v ?? '')));
  }

  await _requestPermissions();
  await _initializeServices();
  await _configureAudioSession();
  await registerNativeLicenses();

  // §8.4 — load the baked model catalog from the JSON asset so the
  // model picker is fully populated at first launch without a network
  // probe. Must complete before ModelService is first read.
  await BakedCatalogLoader.load();

  final prefs = await SharedPreferences.getInstance();
  final settingsService = SettingsService(prefs);
  await _restoreModelsDirectoryAccess(settingsService);

  // Honour persisted user choice for log level. If unset, Log's default
  // (trace in debug, info in release) holds.
  Log.instance.setMinLevel(settingsService.logLevel);

  final presetService = PresetService(prefs);
  final hotkeyService = HotkeyService(settingsService);
  // §5.1.11 — register the persisted hotkey before the first
  // frame builds. Errors here are caught + logged inside the
  // service; we don't gate runApp on it because a hotkey
  // failure shouldn't prevent the app from launching.
  unawaited(hotkeyService.applyFromSettings());

  runApp(
    ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWithValue(settingsService),
        presetServiceProvider.overrideWithValue(presetService),
        hotkeyServiceProvider.overrideWithValue(hotkeyService),
      ],
      child: const CrisperWeaverApp(),
    ),
  );
}

class _StartupFailureApp extends StatefulWidget {
  const _StartupFailureApp({required this.error, required this.stack});

  final Object error;
  final StackTrace stack;

  @override
  State<_StartupFailureApp> createState() => _StartupFailureAppState();
}

class _StartupFailureAppState extends State<_StartupFailureApp> {
  late Object _error = widget.error;
  late StackTrace _stack = widget.stack;
  bool _retrying = false;

  String get _details => DiagnosticsService.sanitize('$_error\n\n$_stack');

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await _bootstrap();
    } catch (error, stack) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _stack = stack;
        _retrying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff6750a4)),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.health_and_safety_outlined, size: 52),
                    const SizedBox(height: 20),
                    Text('CrisperWeaver could not finish starting',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    const Text(
                      'Your recordings and models were not changed. You can '
                      'retry now or copy the technical details for support.',
                    ),
                    const SizedBox(height: 20),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 180),
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          DiagnosticsService.sanitize(_error.toString()),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: _retrying ? null : _retry,
                          icon: _retrying
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.refresh),
                          label: Text(_retrying ? 'Retrying…' : 'Try again'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                                ClipboardData(text: _details));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Technical details copied')),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined),
                          label: const Text('Copy details'),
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

Future<void> _restoreModelsDirectoryAccess(SettingsService settings) async {
  final bookmark = settings.modelsDirBookmark;
  if (!plat.isMacOS || bookmark == null || settings.customModelsDir.isEmpty) {
    return;
  }
  final bookmarks = SecurityScopedBookmarks();
  final resolved = await bookmarks.resolve(bookmark);
  if (resolved == null) {
    settings.modelsDirAccessLost = true;
    Log.instance.w('models',
        'saved models-directory bookmark no longer resolves; user must pick it again');
    return;
  }
  settings.modelsDirAccessLost = false;
  settings.customModelsDir = resolved.path;
  if (resolved.stale) {
    settings.modelsDirBookmark = await bookmarks.create(resolved.path);
  }
}

Future<void> _requestPermissions() async {
  // Only request mobile-only permissions on mobile platforms. On desktop the
  // permission_handler plugin simply returns granted or unknown, so asking
  // is cheap but unnecessary.
  if (!(plat.isIOS || plat.isAndroid)) return;

  final permissions = <Permission>[
    Permission.microphone,
  ];
  if (plat.isAndroid) {
    permissions.add(Permission.storage);
  }

  try {
    await permissions.request();
  } catch (e) {
    debugPrint('Permission request failed: $e');
  }
}

Future<void> _initializeServices() async {
  if (plat.isWeb) return;
  try {
    await AppStorage.root();
  } catch (e) {
    debugPrint('Failed to initialize services: $e');
  }
}

/// Configure AVAudioSession (iOS) / AudioFocus (Android) so playback
/// and recording cooperate with the rest of the OS — silent-mode
/// honours playback, mic recording doesn't permanently steal the
/// session from other apps, and the `UIBackgroundModes = audio`
/// declaration in Info.plist actually keeps streaming-mic alive when
/// the screen locks. `speech()` is just_audio's recommended preset
/// for transcription/dictation apps: `playAndRecord` category +
/// `speakerOverride` so speaker output works when no headphones are
/// connected. No-op on desktop.
Future<void> _configureAudioSession() async {
  if (!(plat.isIOS || plat.isAndroid)) return;
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
  } catch (e, st) {
    Log.instance
        .w('main', 'audio_session configure failed', error: e, stack: st);
  }
}

class CrisperWeaverApp extends ConsumerStatefulWidget {
  const CrisperWeaverApp({super.key});

  @override
  ConsumerState<CrisperWeaverApp> createState() => _CrisperWeaverAppState();
}

class _CrisperWeaverAppState extends ConsumerState<CrisperWeaverApp> {
  late final AppLifecycleListener _lifecycle;
  WatchFolderService? _watchFolderService;

  @override
  void initState() {
    super.initState();
    // Kick off OS-level share intake after the first frame so Riverpod's
    // provider graph is fully built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final intake = ref.read(shareIntakeServiceProvider);
      intake.start();
      // Desktop argv intake — Linux `.desktop` launches with
      // `Exec=crisper_weaver %F`, so the file paths arrive as
      // positional args. The intake service triages them the
      // same way Android / iOS shares are routed; command-line
      // flags are dropped by ShareIntakeService.filterDesktopArgs
      // (the GUI exe takes paths only — issue #35), and non-audio,
      // non-transcript paths drop silently after a debug line.
      // We only run this on desktop platforms — on
      // mobile the args list is always empty and forwarding
      // would be a no-op anyway.
      if (plat.isDesktop) {
        intake.acceptPaths(_bootArgs);
      }
      // macOS Open-With / drag-on-dock bridge — drains the
      // Swift-side buffer of cold-launch file paths and listens
      // for live opens after the app is up. No-op on other
      // platforms (the channel isn't registered there).
      unawaited(DesktopOpenWithBridge(sink: intake.acceptPaths).start());
      // Hydrate the batch queue from disk so jobs survive restarts
      // (§5.23 Q1). Running-when-killed jobs are demoted back to
      // queued so the next drain pass picks them up; a separate
      // Q3 path will look for matching .ckpt.jsonl files and stamp
      // resumeOffsetSec onto each before dispatch (commit 2 of the
      // batch slice).
      unawaited(ref.read(batchQueueProvider.notifier).load());

      // §5.25.11 — Pre-load known audio fingerprints from history so
      // the batch queue can detect already-transcribed files.
      unawaited(ref.read(historyServiceProvider).list().then((entries) {
        final fps = entries
            .where((e) => e.audioFingerprint != null)
            .map((e) => e.audioFingerprint!)
            .toList();
        ref.read(batchQueueProvider.notifier).loadKnownFingerprints(fps);
      }));

      // §5.25.8 — Start watch-folder service if enabled.
      if (plat.isDesktop) {
        final settings = ref.read(settingsServiceProvider);
        if (settings.watchFolderEnabled && settings.watchFolderPath != null) {
          _watchFolderService = WatchFolderService(
            onNewFile: (path) async {
              final q = ref.read(batchQueueProvider.notifier);
              // §5.25.11 — Auto-skip already-transcribed files in watch folder.
              final dup = await q.checkFingerprintDedup(path);
              if (dup != null) {
                Log.instance.i('watch-folder',
                    'skipping duplicate: $path (fingerprint: $dup)');
                return;
              }
              q.enqueue(path);
            },
          );
          unawaited(_startWatchFolder(settings));
        }
      }

      // EU AI Act Art. 52: first-use AI transparency notice.
      unawaited(_showFirstRunExperienceIfNeeded());
    });

    // On desktop, the user clicking the red close button fires
    // `applicationShouldTerminate:` → Flutter's onExitRequested. We need
    // to dispose the CrispASR engine here so ggml-metal's background
    // residency-set dispatch queue gets cancelled BEFORE the process
    // calls exit(). Otherwise `ggml_metal_rsets_free` asserts from
    // inside __cxa_finalize_ranges and macOS pops a "closed
    // unexpectedly" dialog.
    _lifecycle = AppLifecycleListener(
      onExitRequested: _onExitRequested,
    );
  }

  /// Resolve the persisted watch folder and start watching it.
  ///
  /// On macOS the stored path is only half the state: under the App Store
  /// sandbox the grant that came from the user picking the folder died with
  /// that session, so the path alone is unreadable on the next launch and —
  /// because a sandbox denial makes `stat` fail rather than throw — the
  /// watcher used to conclude "no such directory" and stop, silently, with
  /// the setting still displayed as enabled. Resolving the security-scoped
  /// bookmark first restores the grant; if it cannot be restored we clear
  /// [SettingsService.watchFolderEnabled] so the UI stops claiming a watch
  /// that is not running.
  Future<void> _startWatchFolder(SettingsService settings) async {
    final service = _watchFolderService;
    final stored = settings.watchFolderPath;
    if (service == null || stored == null) return;

    var path = stored;
    final bookmark = settings.watchFolderBookmark;
    final bookmarks = SecurityScopedBookmarks();

    if (bookmarks.isSupported && bookmark != null) {
      final resolved = await bookmarks.resolve(bookmark);
      if (resolved != null) {
        // Bookmarks follow a moved or renamed folder, so trust the resolved
        // path over the stored one and write it back for display.
        path = resolved.path;
        if (path != stored) settings.watchFolderPath = path;
        if (resolved.stale) {
          // Still resolvable today, not indefinitely. Re-mint it now, while
          // we hold live access and creation can succeed.
          final fresh = await bookmarks.create(path);
          if (fresh != null) settings.watchFolderBookmark = fresh;
        }
      } else {
        Log.instance.w(
            'watch-folder',
            'security-scoped bookmark no longer resolves — the folder must be '
                'picked again');
      }
    }

    final result = service.start(path);
    if (result == WatchFolderStartResult.inaccessible) {
      // Turn the toggle off rather than leave it reading "on" over a watch
      // that is not running, and flag *why* so Settings can tell the user to
      // pick the folder again. The path is kept so it can name which one.
      settings.watchFolderEnabled = false;
      settings.watchFolderAccessLost = true;
    } else {
      settings.watchFolderAccessLost = false;
    }
  }

  /// EU AI Act Art. 50(1): inform the user on first launch that this
  /// application uses AI systems — speech recognition, synthesis, speaker
  /// identification, document analysis, and LLM-backed text generation —
  /// and which of them can leave the device once enabled. (Art. 52 in the
  /// draft numbering; Art. 50 in Regulation (EU) 2024/1689 as adopted.)
  /// Dismissal is persisted so the dialog only shows once.
  Future<void> _showFirstRunExperienceIfNeeded() async {
    final settings = ref.read(settingsServiceProvider);
    // Show after a short delay so the app has fully rendered.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    if (!settings.aiTransparencyNoticeSeen) {
      // This State's context sits above MaterialApp.router, so it cannot see
      // the Localizations inserted by MaterialApp. Use the root Navigator's
      // context, which is below MaterialApp and remains valid across routes.
      final dialogContext = _rootNavigatorKey.currentContext;
      if (dialogContext == null || !dialogContext.mounted) return;
      await showDialog<void>(
        context: dialogContext,
        barrierDismissible: false,
        builder: (ctx) {
          // Resolve strings from the dialog builder context. It is guaranteed
          // to be below MaterialApp's Localizations; a Navigator context can
          // briefly exist before the localization delegate has completed.
          final l = AppLocalizations.of(ctx);
          return AlertDialog(
            icon: const Icon(Icons.smart_toy_outlined, size: 32),
            title: Text(l.aiTransparencyTitle),
            content: SingleChildScrollView(
              // Web runs local WASM engines by default. Its notice explains
              // model downloads and, in Full, explicitly selected cloud use.
              child: Text(BuildFlavor.isLite
                  ? (plat.isWeb
                      ? l.aiTransparencyLiteWebNote
                      : l.aiTransparencyLiteBody)
                  : plat.isWeb
                      ? '${l.aiTransparencyBody}\n\n${l.aiTransparencyWebNote}'
                      : l.aiTransparencyBody),
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  settings.aiTransparencyNoticeSeen = true;
                  Navigator.of(ctx).pop();
                },
                child: Text(l.aiTransparencyAcknowledge),
              ),
            ],
          );
        },
      );
    }
    if (!mounted || settings.onboardingCompleted) return;
    _router.go('/onboarding');
  }

  Future<AppExitResponse> _onExitRequested() async {
    try {
      Log.instance.i('main', 'exit requested — disposing engine');
      final t = ref.read(transcriptionServiceProvider);
      t.dispose(); // Returns void, do not await

      // Give it a moment to actually stop any native threads if needed
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await Log.instance.enableFileSink(false); // flush + close sink
    } catch (e, st) {
      Log.instance.w('main', 'dispose on exit failed', error: e, stack: st);
    }
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _watchFolderService?.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const TranscriptionScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          // Phone-form sub-screens — wide layouts still see the
          // dialogs in settings_screen.dart. The branch lives
          // on the calling ListTile's onTap (isPhoneWidth ?
          // context.push : showDialog), so these routes are
          // never reached on desktop unless somebody types the
          // URL by hand — which still works.
          GoRoute(
            path: 'cloud-llm',
            name: 'settings-cloud-llm',
            builder: (context, state) => const CloudLlmSettingsScreen(),
          ),
          GoRoute(
            path: 'local-llm',
            name: 'settings-local-llm',
            builder: (context, state) => const LocalLlmSettingsScreen(),
          ),
          GoRoute(
            path: 'hotkey',
            name: 'settings-hotkey',
            builder: (context, state) => const HotkeySettingsScreen(),
          ),
          GoRoute(
            path: 'speakers',
            name: 'settings-speakers',
            builder: (context, state) => const SpeakerManagementScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/models',
        name: 'models',
        builder: (context, state) {
          // Optional `?kind=<ModelKind.name>` deep-link: pre-selects
          // the filter chip on open. Used by Settings → Local LLM's
          // "Manage" link to drop the user into the chat-LLM filter.
          final raw = state.uri.queryParameters['kind'];
          ModelKind? kind;
          if (raw != null) {
            for (final k in ModelKind.values) {
              if (k.name == raw) {
                kind = k;
                break;
              }
            }
          }
          if (plat.isWeb) return const BrowserModelsScreen();
          return ModelManagementScreen(initialKindFilter: kind);
        },
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/transcript/:id',
        name: 'transcript-workspace',
        builder: (context, state) => TranscriptWorkspaceScreen(
          entryId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/logs',
        name: 'logs',
        builder: (context, state) => const LogsScreen(),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/storage',
        name: 'storage',
        builder: (context, state) => const StorageScreen(),
      ),
      GoRoute(
        path: '/synthesize',
        name: 'synthesize',
        builder: (context, state) {
          // §5.1.12 — the voice-clone wizard hands off via
          // GoRouter `extra` (in-memory) since the WAV path
          // may be arbitrarily long. Both keys are optional;
          // when present, the screen pre-populates its custom-
          // voice + ref-text fields.
          final extra = state.extra;
          String? voiceWavPath;
          String? refText;
          if (extra is Map) {
            final m = extra;
            final v = m['voiceWavPath'];
            if (v is String) voiceWavPath = v;
            final r = m['refText'];
            if (r is String) refText = r;
          }
          if (plat.isWeb) return const BrowserSynthesizeScreen();
          return SynthesizeScreen(
            initialVoiceWavPath: voiceWavPath,
            initialRefText: refText,
          );
        },
      ),
      GoRoute(
        path: '/music',
        name: 'music',
        builder: (context, state) => const MusicTranscriptionScreen(),
      ),
      GoRoute(
        path: '/voice-clone',
        name: 'voice-clone',
        builder: (context, state) => const VoiceCloneWizardScreen(),
      ),
      GoRoute(
        path: '/translate',
        name: 'translate',
        builder: (context, state) => TranslateScreen(
          initialText: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: '/voice-bake',
        name: 'voice-bake',
        builder: (context, state) => const VoiceBakeScreen(),
      ),
      GoRoute(
        path: '/live',
        name: 'live',
        builder: (context, state) => const LiveTranslateScreen(),
      ),
      GoRoute(
        path: '/subtitle-overlay',
        name: 'subtitle-overlay',
        builder: (context, state) => const SubtitleOverlayScreen(),
      ),
      GoRoute(
        path: '/compare',
        name: 'compare',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return TranscriptCompareScreen(
            leftEntryId: q['left'] ?? '',
            rightEntryId: q['right'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/edit-audio',
        name: 'edit-audio',
        builder: (context, state) {
          // Source path arrives as a query parameter rather than a
          // path segment so it survives URL-encoding cleanly on
          // platforms where the path may contain spaces/specials.
          final q = state.uri.queryParameters;
          final src = q['path'] ?? '';
          // §5.1.5 Phase D — optional `start` + `end` (seconds)
          // pre-populate a waveform selection on open; optional
          // `mark` pre-drops a single cut point. Used by the
          // transcript long-press menu's "edit / mark this segment
          // in audio editor" actions.
          double? parse(String? s) => s == null ? null : double.tryParse(s);
          return EditAudioScreen(
            sourcePath: src,
            initialSelectionStartSec: parse(q['start']),
            initialSelectionEndSec: parse(q['end']),
            initialCutMarkSec: parse(q['mark']),
          );
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    Log.instance.d(
        'locale',
        'MaterialApp.build locale=$locale '
            'supported=${AppLocalizations.supportedLocales}');

    return MaterialApp.router(
      title: BuildFlavor.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _router,
      locale: locale,
      // i18n: English (fallback) plus generated app locales.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Fall back to English when the system locale matches no generated locale.
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        for (final loc in supportedLocales) {
          if (loc.languageCode == deviceLocale?.languageCode) return loc;
        }
        return const Locale('en');
      },
      // Make the title locale-aware too.
      onGenerateTitle: (ctx) {
        final l = AppLocalizations.of(ctx);
        Log.instance.d(
            'locale',
            'onGenerateTitle resolved to locale=${Localizations.localeOf(ctx)} '
                'appName="${l.appName}"');
        return BuildFlavor.isLite ? BuildFlavor.appName : l.appName;
      },
    );
  }
}

// Global providers
// (audioServiceProvider moved into lib/services/audio_service.dart so
// downstream services can wire to it without round-tripping through
// main.dart.)

final historyServiceProvider =
    Provider<HistoryService>((ref) => HistoryService());

final modelServiceProvider = Provider<ModelService>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  return ModelService(settingsService);
});

/// §5.25.2 — Optional CrispEmbed instance for semantic transcript search.
/// Lazy-loads a CrispEmbed instance. On desktop: probes local model files.
/// On web: async-loads WASM module + fetches model from HuggingFace.
/// Returns null on any failure — callers fall back to TF-IDF.
final crispEmbedProvider = FutureProvider<CrispEmbed?>((ref) async {
  if (plat.isWeb) {
    return _tryLoadCrispEmbedWeb();
  }
  final modelService = ref.watch(modelServiceProvider);
  return _tryLoadCrispEmbedNative(modelService);
});

/// §12.3a — Optional cross-encoder reranker for search result re-scoring.
/// Same lazy-load pattern as [crispEmbedProvider]. Returns null when
/// no reranker GGUF is downloaded.
final rerankerProvider = FutureProvider<CrispEmbed?>((ref) async {
  if (plat.isWeb) return null; // No WASM reranker support yet.
  final modelService = ref.watch(modelServiceProvider);
  return _tryLoadRerankerNative(modelService);
});

CrispEmbed? _tryLoadRerankerNative(ModelService modelService) {
  try {
    final modelsDir = modelService.whisperCppDir();
    final allDefs = [
      ...ModelCatalog.crispasrBackendModels.values,
      ...ModelCatalog.whisperCppModels.values,
    ];
    for (final def in allDefs) {
      if (def.kind != ModelKind.reranker) continue;
      final modelPath = '$modelsDir/${def.fileName}';
      if (File(modelPath).existsSync()) {
        return CrispEmbed(modelPath);
      }
    }
    return null;
  } catch (_) {
    return null;
  }
}

/// Desktop/mobile: sync load from local disk.
CrispEmbed? _tryLoadCrispEmbedNative(ModelService modelService) {
  try {
    final modelsDir = modelService.whisperCppDir();
    // Search both catalog maps for embed models — the imatrix variants
    // (§12.4) live in crispasrBackendModels, legacy Q8_0 in whisperCppModels.
    final allDefs = [
      ...ModelCatalog.crispasrBackendModels.values,
      ...ModelCatalog.whisperCppModels.values,
    ];
    for (final def in allDefs) {
      if (def.kind != ModelKind.embed) continue;
      final modelPath = '$modelsDir/${def.fileName}';
      if (File(modelPath).existsSync()) {
        return CrispEmbed(modelPath);
      }
    }
    return null;
  } catch (_) {
    return null;
  }
}

/// Web: async load via WASM + model fetch.
/// Uses the CrispEmbed.load() static method which only exists in
/// crispembed_web.dart (conditionally imported on web). On native
/// this function is dead code but must compile — hence the dynamic
/// dispatch to avoid a static reference to the web-only method.
Future<CrispEmbed?> _tryLoadCrispEmbedWeb() async {
  // Dynamic call to CrispEmbed.load() — only exists in the web
  // conditional import. On native builds this function is never
  // called (guarded by plat.isWeb) but must still compile.
  try {
    // ignore: avoid_dynamic_calls
    final result = await (CrispEmbed as dynamic).load(
      nThreads: 1,
      onProgress: (double p) {
        Log.instance.d('crispembed-web',
            'load progress: ${(p * 100).toStringAsFixed(0)}%');
      },
    );
    return result as CrispEmbed?;
  } catch (e, st) {
    Log.instance.w(
        'crispembed-web', 'WASM load failed — semantic search unavailable',
        error: e, stack: st);
    return null;
  }
}

final transcriptionServiceProvider = Provider<TranscriptionService>((ref) {
  final audioService = ref.watch(audioServiceProvider);
  final modelService = ref.watch(modelServiceProvider);
  final speakerIdService = ref.watch(speakerIdServiceProvider);
  return TranscriptionService(
    audioService,
    modelService,
    speakerIdService: speakerIdService,
  );
});

/// Path to the audio file the user has selected or just recorded — used to
/// hand off a recording from the recorder widget to the transcription screen.
final selectedAudioPathProvider = StateProvider<String?>((ref) => null);

// App state using engine TranscriptionSegment
class AppState {
  final String? currentTranscription;
  final bool isTranscribing;
  final double progress;
  final String? errorMessage;
  final List<TranscriptionSegment> segments;
  final PerformanceStats? performance;

  /// Per-session map from diariser-emitted speaker labels (e.g.
  /// "Speaker 1", "Speaker 2") to user-chosen names (e.g. "Alice",
  /// "Host"). Applied at render time so future segments arriving
  /// after the rename also get the new label, and so the original
  /// label is recoverable. Persisted into HistoryEntry on save so
  /// renames survive across launches.
  final Map<String, String> speakerNames;

  /// History entry id of the most recent save. Set by the
  /// transcription screen / batch drain loop after a successful
  /// `historyService.save()`. Used by [editSegment] to propagate
  /// inline edits back to the on-disk JSON (§5.1.3). Null while
  /// transcription is mid-flight or when nothing has been saved
  /// yet (e.g. an aborted run).
  final String? historyEntryId;

  /// Live utterance streams: the committed prefix of [currentTranscription];
  /// the rest is the current partial. Empty when not streaming.
  final String liveCommittedText;

  const AppState({
    this.currentTranscription,
    this.isTranscribing = false,
    this.progress = 0.0,
    this.errorMessage,
    this.segments = const [],
    this.performance,
    this.speakerNames = const {},
    this.historyEntryId,
    this.liveCommittedText = '',
  });

  AppState copyWith({
    String? currentTranscription,
    bool? isTranscribing,
    double? progress,
    String? errorMessage,
    List<TranscriptionSegment>? segments,
    PerformanceStats? performance,
    Map<String, String>? speakerNames,
    String? historyEntryId,
    String? liveCommittedText,
  }) {
    return AppState(
      currentTranscription: currentTranscription ?? this.currentTranscription,
      isTranscribing: isTranscribing ?? this.isTranscribing,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      segments: segments ?? this.segments,
      performance: performance ?? this.performance,
      speakerNames: speakerNames ?? this.speakerNames,
      historyEntryId: historyEntryId ?? this.historyEntryId,
      liveCommittedText: liveCommittedText ?? this.liveCommittedText,
    );
  }
}

/// Performance snapshot for the most recent transcription run.
class PerformanceStats {
  final double audioSeconds;
  final double wallSeconds;
  final double rtf;
  final int wordCount;
  final double wordsPerSecond;
  final String? engineId;
  final String? modelId;

  const PerformanceStats({
    required this.audioSeconds,
    required this.wallSeconds,
    required this.rtf,
    required this.wordCount,
    required this.wordsPerSecond,
    this.engineId,
    this.modelId,
  });

  static PerformanceStats? fromMetadata(
    Map<String, dynamic>? md, {
    String? engineId,
    String? modelId,
  }) {
    if (md == null) return null;
    final a = (md['audioSeconds'] as num?)?.toDouble();
    final w = (md['wallSeconds'] as num?)?.toDouble();
    final r = (md['rtf'] as num?)?.toDouble();
    final wc = (md['wordCount'] as num?)?.toInt();
    final wps = (md['wordsPerSecond'] as num?)?.toDouble();
    if (a == null || w == null) return null;
    return PerformanceStats(
      audioSeconds: a,
      wallSeconds: w,
      rtf: r ?? 0.0,
      wordCount: wc ?? 0,
      wordsPerSecond: wps ?? 0.0,
      engineId: engineId ?? md['engine'] as String?,
      modelId: modelId ?? md['model'] as String?,
    );
  }
}

final appStateProvider =
    NotifierProvider<AppStateNotifier, AppState>(AppStateNotifier.new);

class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() => const AppState();

  void startTranscription() {
    // Direct AppState() construction (not copyWith) so a previous
    // run's `historyEntryId` is genuinely cleared rather than
    // carried forward by the `?? this.field` fallback in copyWith.
    // Without this, inline edits made on a fresh transcription
    // would overwrite the previously-saved entry on disk (§5.1.3).
    state = const AppState(
      isTranscribing: true,
      progress: 0.0,
    );
  }

  /// Rename a speaker (e.g. "Speaker 1" → "Alice"). The mapping is
  /// applied at render time so segments are not mutated; this keeps
  /// the original label recoverable and means future segments
  /// arriving with the original label automatically pick up the new
  /// name. Empty `newName` removes the override.
  void renameSpeaker(String original, String newName) {
    if (original.isEmpty) return;
    final next = Map<String, String>.from(state.speakerNames);
    if (newName.trim().isEmpty) {
      next.remove(original);
    } else {
      next[original] = newName.trim();
    }
    state = state.copyWith(speakerNames: next);
  }

  void updateProgress(double progress) {
    state = state.copyWith(progress: progress.clamp(0.0, 1.0));
  }

  void addSegment(TranscriptionSegment segment) {
    Log.instance.d('state', 'Adding segment: "${segment.text}"');
    final updatedSegments = [...state.segments, segment];
    final fullText = updatedSegments.map((s) => s.text).join(' ');
    state = state.copyWith(
        segments: updatedSegments, currentTranscription: fullText);
  }

  void completeTranscription(
    List<TranscriptionSegment> segments, {
    PerformanceStats? performance,
  }) {
    final fullText = segments.map((s) => s.text).join(' ');
    state = state.copyWith(
      isTranscribing: false,
      segments: segments,
      currentTranscription: fullText,
      progress: 1.0,
      errorMessage: null,
      performance: performance,
    );
  }

  void setError(String error) {
    state = state.copyWith(isTranscribing: false, errorMessage: error);
  }

  void clearTranscription() {
    state = const AppState();
  }

  /// Replace the live transcription text in-place. Used by mic-stream
  /// mode where the engine emits a rolling decode of the last 10 s
  /// window — each commit overwrites rather than appends, otherwise
  /// the text would visibly duplicate as the window slides.
  /// [committed]: the prefix of [text] a live utterance stream has committed
  /// ('' when the stream does not say).
  void replaceLiveStreamingText(String text, {String committed = ''}) {
    state = state.copyWith(
        currentTranscription: text, liveCommittedText: committed);
  }

  /// Replace a segment's text after the user manually edited it.
  /// Marks the segment as `edited: true` in metadata so the UI can
  /// flag it visually. Updates the joined `currentTranscription` so
  /// downstream consumers (export, copy-all) see the corrected text.
  void editSegment(int index, String newText) {
    if (index < 0 || index >= state.segments.length) return;
    final original = state.segments[index];
    final updated = TranscriptionSegment(
      text: newText,
      startTime: original.startTime,
      endTime: original.endTime,
      speaker: original.speaker,
      confidence: original.confidence,
      words: original.words,
      metadata: {
        ...original.metadata,
        'edited': true,
      },
    );
    final segments = [...state.segments];
    segments[index] = updated;
    state = state.copyWith(
      segments: segments,
      currentTranscription: segments.map((s) => s.text).join(' ').trim(),
    );
  }

  /// §5.25.10 — Replace the full segment list (e.g. after tagging).
  /// Updates currentTranscription from the new segments and persists
  /// tags to the history entry if one exists.
  void replaceSegments(List<TranscriptionSegment> segments) {
    state = state.copyWith(
      segments: segments,
      currentTranscription: segments.map((s) => s.text).join(' ').trim(),
    );
  }

  /// §5.1.3 — clear the saved history id, e.g. when starting a
  /// new transcription. Without this, post-restart edits on a
  /// fresh transcription would overwrite the previously-saved
  /// entry.
  void setHistoryEntryId(String? id) {
    state = AppState(
      currentTranscription: state.currentTranscription,
      isTranscribing: state.isTranscribing,
      progress: state.progress,
      errorMessage: state.errorMessage,
      segments: state.segments,
      performance: state.performance,
      speakerNames: state.speakerNames,
      historyEntryId: id,
    );
  }
}

/// Manages the app's locale based on user preference or system default.
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() {
    final settingsService = ref.watch(settingsServiceProvider);
    final localeCode = settingsService.appLocale;
    Log.instance.d('locale', 'Initial app locale from settings: $localeCode');
    if (localeCode != null && localeCode.isNotEmpty) {
      return Locale(localeCode);
    }
    return null;
  }

  Future<void> setLocale(String? languageCode) async {
    Log.instance.i('locale', 'Changing app locale to: $languageCode');
    final settingsService = ref.read(settingsServiceProvider);
    settingsService.appLocale = languageCode;
    if (languageCode == null || languageCode.isEmpty) {
      state = null;
    } else {
      state = Locale(languageCode);
    }
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);
