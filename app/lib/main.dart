import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart'; // Add this import
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'services/secure_session_storage.dart';
import 'services/app_log.dart';
import 'services/draft_service.dart';
import 'services/platform_support.dart';

import 'package:kyron_design_system/kyron_design_system.dart';

import 'l10n/app_localizations.dart';
import 'models/app_theme.dart';
import 'models/language.dart';
import 'routes.dart';
// `hide AuthState`: this app and the Supabase SDK both define that name,
// and only the SDK's is used here -- for the password-recovery event.
import 'providers/auth_provider.dart' hide AuthState;
import 'providers/composer_provider.dart';
import 'providers/preferences_provider.dart';
import 'providers/realtime_provider.dart';
import 'screens/root_screen.dart';

import 'package:url_strategy/url_strategy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'config/supabase_config.dart';
import 'services/api_routes.dart';
import 'utils/flutter_fallback_localizations.dart';
import 'utils/route_watch.dart';
import 'services/firebase_push.dart';
import 'services/push_tap.dart';
import 'services/share_inbox.dart';
import 'models/account_standing.dart';
import 'providers/enforcement_provider.dart';
import 'screens/account_status_screen.dart';
import 'services/api_client.dart';
import 'widgets/toast.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setPathUrlStrategy(); // Removes # from URLs on web

  // A screen that fails to build renders a bare grey rectangle in a release
  // build -- which is what a blank page in this app has meant, with nothing
  // on screen or in the log to say which screen or why. This says both, and
  // records it so About > System log still has it after the screen is closed.
  ErrorWidget.builder = _describeBuildFailure;

  // How often a clip is told where it is. The default is half a second, which
  // is long enough that scrolling past two clips hands the second one the
  // stage after the reader has already gone by it. Short enough to keep up,
  // long enough not to be per-frame work on every clip on screen.
  VisibilityDetectorController.instance.updateInterval = const Duration(
    milliseconds: 180,
  );

  // Inter's licence goes wherever the font does, and Settings' open-source
  // licences page is where this app lists what it ships.
  LicenseRegistry.addLicense(_interLicence);

  // Fails here, with the name of the missing value, rather than as an opaque
  // authorization error on the first request.
  SupabaseConfig.assertConfigured();

  // Supabase is the identity provider. Initialising here means the SDK has
  // restored any persisted session before the first widget builds, so the app
  // does not flash the login screen for an already-signed-in user.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    authOptions: FlutterAuthClientOptions(
      // The session, refresh token included, in the keystore rather than
      // plain preferences. The key is the SDK's own, so a session it stored
      // there before is moved across on first launch.
      localStorage: SecureSessionStorage(
        persistSessionKey:
            'sb-${Uri.parse(SupabaseConfig.url).host.split('.').first}-auth-token',
      ),
    ),
  );

  await ApiRoutes.live.start();
  runApp(const ProviderScope(child: KyronApp()));
}

/// The SIL Open Font License for Inter, read from the asset bundled with it.
Stream<LicenseEntry> _interLicence() async* {
  final text = await rootBundle.loadString('assets/fonts/Inter-OFL.txt');
  yield LicenseEntryWithLineBreaks(const ['Inter'], text);
}

/// The theme, with the status bar told which way round to draw itself.
///
/// Not part of the design system's themes because it is a platform detail
/// rather than a colour: the bar belongs to the system, and what has to be
/// said about it is which brightness its icons should be.
ThemeData _withStatusBar(ThemeData theme) => theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        systemOverlayStyle: _statusBarFor(theme),
      ),
    );

/// Icons that can be seen against a surface of this brightness.
///
/// Dark icons on a light theme, light on a dark one -- the opposite of the
/// brightness, which is the part that reads backwards until you say it out
/// loud. The bars themselves are transparent: the app draws under them.
SystemUiOverlayStyle _statusBarFor(ThemeData theme) {
  final light = theme.brightness == Brightness.light;
  final icons = light ? Brightness.dark : Brightness.light;

  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    // iOS words the same idea the other way round: it asks for the brightness
    // of what is behind the bar, not of the icons on it.
    statusBarBrightness: theme.brightness,
    systemNavigationBarColor: theme.colorScheme.surface,
    systemNavigationBarIconBrightness: icons,
  );
}

/// What to draw in place of a widget whose build threw.
Widget _describeBuildFailure(FlutterErrorDetails details) {
  AppLog.instance.error(
    'ui',
    '${details.exceptionAsString()} (${details.context ?? 'while building'})',
  );

  return Builder(
    builder: (context) {
      // Read defensively: this can be reached above MaterialApp, where there
      // is no theme to ask.
      final scheme =
          context.findAncestorWidgetOfExactType<MaterialApp>() == null
              ? null
              : Theme.of(context).colorScheme;
      return Material(
        color: scheme?.surface ?? const Color(0xFF141414),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Iconsax.warning_2_copy,
                size: 40,
                color: scheme?.error ?? const Color(0xFFE5484D),
              ),
              const SizedBox(height: 12),
              Text(
                'This screen could not be drawn.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: TypographyTokens.fontSize3,
                  fontWeight: FontWeight.w600,
                  color: scheme?.onSurface ?? const Color(0xFFE5EBF5),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                details.exceptionAsString(),
                textAlign: TextAlign.center,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: TypographyTokens.fontSize1,
                  color: (scheme?.onSurface ?? const Color(0xFFE5EBF5))
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'It is in About \u203a System log.',
                style: TextStyle(
                  fontSize: TypographyTokens.fontSize1,
                  color: (scheme?.onSurface ?? const Color(0xFFE5EBF5))
                      .withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class KyronApp extends ConsumerStatefulWidget {
  const KyronApp({super.key, this.enableLocalDatabase = true});

  /// Allows tests and unsupported platforms to skip native database startup.
  final bool enableLocalDatabase;

  @override
  ConsumerState<KyronApp> createState() => _KyronAppState();
}

/// The navigator, reachable from outside the tree.
///
/// Needed because a password-reset link arrives as an auth event rather than
/// as a tap on something: there is no BuildContext at hand when it lands.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class _KyronAppState extends ConsumerState<KyronApp> {
  bool _isInitialized = false;

  StreamSubscription<AuthState>? _authEvents;
  StreamSubscription<SharedContent>? _shares;
  StreamSubscription<Map<String, dynamic>>? _pushTaps;

  @override
  void initState() {
    super.initState();
    _initializeApp();
    _watchForExternalSessions();
    _watchForShares();
    _watchForPushTaps();
    ApiClient.onRestricted = _restricted;
  }

  /// Whether the send queue has been given back what the last process left
  /// in it. Once: a session restored later must not resume it twice.
  bool _queueResumed = false;

  /// Sends the outbox was holding when the process died go out now -- but
  /// only for a signed-in account, because a send made while signed out is
  /// refused, and a queue emptied into refusals is a queue emptied wrongly.
  /// Signing in later picks it up from here.
  void _resumeSendQueue() {
    if (_queueResumed || !widget.enableLocalDatabase) return;
    if (!ref.read(isAuthenticatedProvider)) return;
    _queueResumed = true;
    try {
      ref.read(sendOutboxProvider).resume();
    } on Object catch (error) {
      AppLog.instance
          .error('outbox', 'The send queue would not resume: $error');
    }
  }

  /// Whether the banned screen is up, so a burst of refusals -- every tab
  /// asking for its first page at once -- opens it once.
  bool _showingBan = false;

  /// When a suspended account was last reminded, so a screen that retries
  /// does not repeat it every second.
  DateTime? _remindedAt;

  /// The API refused something because this account is suspended or banned.
  ///
  /// Heard here, from wherever in the app the request was made, because the
  /// answer is the same everywhere: a ban replaces the app with the screen
  /// that explains it, and a suspension says so once with the way to why.
  void _restricted(AccountRestriction restriction) {
    ref.read(restrictionProvider.notifier).state = restriction;
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;

    if (restriction.banned) {
      if (_showingBan) return;
      _showingBan = true;
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/restricted'),
          builder: (_) => const RestrictedScreen(),
        ),
        (_) => false,
      );
      return;
    }

    final now = DateTime.now();
    if (_remindedAt != null &&
        now.difference(_remindedAt!) < const Duration(minutes: 1)) {
      return;
    }
    _remindedAt = now;
    final until = restriction.until;
    // The navigator sits under the app's Localizations, so its context reads
    // the reader's language.
    final l10n = AppLocalizations.of(navigator.context);
    Toast.showOn(
      navigator.overlay,
      until == null
          ? l10n.ui(
              'ui_standing_suspended_toast',
              'Your account is suspended: you can read, but not post.',
            )
          : l10n
              .ui(
                'ui_standing_suspended_until_toast',
                r'Your account is suspended until $date: you can read, but '
                    'not post.',
              )
              .replaceAll(
                r'$date',
                standingMoment(until, locale: readerLocale(navigator.context)),
              ),
      action: ToastAction(
        l10n.ui('ui_standing_why', 'Why?'),
        () => navigator.pushNamed(Routes.accountStatus),
      ),
    );
  }

  /// Holds a tapped notification until the signed-in app is there to open
  /// it; MainContainer does the opening. Listened for here, from launch, and
  /// not on that screen: a tap that starts the app arrives behind the splash
  /// and the onboarding check, before the screen that would have heard it.
  void _watchForPushTaps() {
    _pushTaps = FirebasePushTokens.taps().listen(
      (data) => ref.read(pendingPushTapProvider.notifier).state = data,
    );
  }

  /// Holds whatever another app shares to Kyron until the signed-in app is
  /// there to offer it; MainContainer opens the sheet.
  void _watchForShares() {
    final inbox = ref.read(shareInboxProvider);
    _shares = inbox.incoming.listen(
      (content) => ref.read(pendingShareProvider.notifier).state = content,
    );
    unawaited(
      inbox.take().then((content) {
        if (content != null && mounted) {
          ref.read(pendingShareProvider.notifier).state = content;
        }
      }),
    );
  }

  /// Acts on the sessions that arrive from outside the app.
  ///
  /// Two of them do. A password-reset link opens the app with a recovery
  /// session already established -- the SDK handles the deep link itself --
  /// and nothing used to be listening, so it landed on the feed, which reads
  /// as the link having failed. A Google sign-in is the same shape: the
  /// browser has the consent screen, this process may have been killed behind
  /// it, and the session comes back over `so.kyron.app://auth-callback` with
  /// no screen left that asked for it.
  ///
  /// So it is handled here rather than on the screen that started it.
  void _watchForExternalSessions() {
    _authEvents = Supabase.instance.client.auth.onAuthStateChange.listen(
      (state) {
        switch (state.event) {
          case AuthChangeEvent.passwordRecovery:
            AppLog.instance.info('auth', 'Opened from a password reset link.');
            appNavigatorKey.currentState?.pushNamed(
              Routes.settingsPasswordLogin,
            );
          case AuthChangeEvent.signedIn:
            unawaited(_adoptSignIn());
          default:
            break;
        }
      },
      onError: (Object error) =>
          AppLog.instance.error('auth', 'Auth event stream failed: $error'),
    );
  }

  /// Signs the app in behind a session the SDK acquired on its own.
  ///
  /// `signedIn` also fires for the password sign-in the login screen just
  /// made, and for the restore at launch, so the already-authenticated case
  /// returns without touching anything -- routing on it would throw the
  /// reader back to the top of the app every time a session was restored.
  Future<void> _adoptSignIn() async {
    if (!mounted) return;
    if (ref.read(authNotifierProvider).status == AuthStatus.authenticated) {
      return;
    }

    final signedIn =
        await ref.read(authNotifierProvider.notifier).adoptExternalSession();
    if (!signedIn || !mounted) return;

    AppLog.instance.info('auth', 'Signed in from a redirect.');
    // RootScreen, not the feed: a brand-new Google account has no profile
    // behind it and belongs in onboarding.
    appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
      Routes.home,
      (_) => false,
    );
  }

  @override
  void dispose() {
    _authEvents?.cancel();
    _shares?.cancel();
    _pushTaps?.cancel();
    if (ApiClient.onRestricted == _restricted) ApiClient.onRestricted = null;
    super.dispose();
  }

  /// Warms up what can be warmed up, and then shows a screen whatever happened.
  ///
  /// Every step here is preparation. None of it is the app, so none of it is
  /// allowed to stop the app appearing -- which is exactly what the draft
  /// store used to do: it was awaited bare behind a `!kIsWeb` guard, and on
  /// Windows, where sqflite has no implementation at all, the throw escaped
  /// this method, `_isInitialized` was never set, and Kyron sat on its own
  /// loading spinner for ever. The finally is the fix; the guards below only
  /// stop it happening in the first place.
  Future<void> _initializeApp() async {
    try {
      // Wait a bit for everything to initialize
      await Future.delayed(const Duration(milliseconds: 100));

      // Whatever the last run recorded, so a crash report opened now still has
      // the events that led to it.
      await AppLog.instance.load();

      // Run bootstrap
      ref.read(authNotifierProvider.notifier).bootstrap();

      // Anything the send queue was holding when the last run ended goes out
      // now, before anybody is watching for the post. If the session has not
      // finished restoring yet, the watch below catches it.
      _resumeSendQueue();

      // Opening the store now rather than when the composer first asks, so the
      // first draft does not wait on a file being created. Only where there is
      // a store to open.
      if (widget.enableLocalDatabase && PlatformSupport.current.localDatabase) {
        try {
          await DraftService().database;
        } on Object catch (error) {
          // A composer without drafts, said out loud, rather than a launch
          // that fails over a warm-up.
          AppLog.instance.error(
            'drafts',
            'The draft store would not open: $error',
          );
        }
      }
    } on Object catch (error, stack) {
      AppLog.instance.error('startup', 'Start-up step failed: $error\n$stack');
    } finally {
      if (mounted) setState(() => _isInitialized = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: KyronTheme.darkBackground,
          body: Center(
            child: CircularProgressIndicator(color: KyronTheme.accent),
          ),
        ),
      );
    }

    // The chosen scale is applied here so it reaches every screen, rather
    // than only the one that sets it. Clamped to exactly the chosen value:
    // compounding it with the platform's own accessibility scale would take
    // the largest setting somewhere no layout has been checked against.
    final preferences = ref.watch(preferencesProvider);
    final textScale = preferences.textScale;
    final theme = preferences.theme;
    final language = preferences.language;

    // Cleared on sign-out, and when an accepted appeal lets the account back
    // in: the next ban, on whatever account, opens the screen again.
    ref.listen<AccountRestriction?>(restrictionProvider, (_, next) {
      if (next == null) _showingBan = false;
    });

    // The send queue waits for a signed-in account; this is how it catches
    // one that arrived after start-up finished looking.
    ref.listen<bool>(isAuthenticatedProvider, (previous, next) {
      if (next && previous != true) _resumeSendQueue();
    });

    // Opens the socket and folds whatever arrives into the state it affects.
    // Watched here rather than on a screen: a message has to move the thread,
    // the conversation list and the badge, and at most one of those is ever on
    // screen.
    ref.watch(realtimeBridgeProvider);

    return MaterialApp(
      title: 'Kyron',
      navigatorKey: appNavigatorKey,
      // The App language setting, reaching something at last. It used to be
      // a stored code and nothing else: no delegates, no supportedLocales,
      // no locale, and not one .arb file in the tree -- so the picker moved
      // and the app stayed in English whatever it said.
      //
      // Kyron's own words still need translating. What this gives today is
      // real and checkable: Flutter's own strings in every locale it ships,
      // dates and numbers formatted for the choice, and -- the one nobody
      // can miss -- the entire layout mirrored for Arabic, Hebrew, Persian
      // and Urdu, because Directionality comes from the locale.
      locale: language.locale,
      supportedLocales: [for (final l in Languages.all) l.locale],
      // Flutter's own strings fall back to English for the languages it has
      // none for, rather than to none at all.
      localizationsDelegates: appLocalizationsDelegates,
      // Flutter ships translations for most of this list but not all of it.
      // Without this, asking for one it does not have drops the app to the
      // first supported locale -- which is whatever happens to be first in
      // the list, not English. Fall back deliberately instead.
      localeResolutionCallback: (wanted, supported) {
        if (wanted == null) return Languages.fallback.locale;
        for (final locale in supported) {
          if (locale.languageCode == wanted.languageCode) return locale;
        }
        return Languages.fallback.locale;
      },
      debugShowCheckedModeBanner: false,
      theme: _withStatusBar(KyronTheme.lightTheme),
      // Which dark palette, and whether it is used at all, both come from the
      // reader's choice.
      darkTheme: _withStatusBar(theme.darkPalette),
      themeMode: theme.mode,
      home: const RootScreen(),
      onGenerateRoute: Routes.onGenerateRoute,
      // Lets a screen know when another one covers it. A pushed route
      // leaves the screen underneath alive and running, and a clip left
      // playing under a profile page is heard but not seen.
      navigatorObservers: [routeObserver],
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // The fallback for every screen that has no app bar of its own.
        // Android keeps whatever the last screen asked for, so without this a
        // screen opened after one that wanted white icons -- a profile over
        // its cover photo, say -- kept them, and on a white background that is
        // a status bar you cannot read.
        value: _statusBarFor(Theme.of(context)),
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
