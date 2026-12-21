// lib/routes.dart
import 'config/financial_features.dart';
import 'package:flutter/material.dart';

import 'models/onboarding_model.dart';
import 'models/profile_model.dart';
import 'repositories/feedback_repository.dart';
import 'screens/about_screen.dart';
import 'screens/account_status_screen.dart';
import 'screens/your_reports_screen.dart';
import 'screens/moderation_screens.dart';
import 'screens/verification_screen.dart';
import 'screens/ar_lens_screen.dart';
import 'screens/about_subscreens.dart';
import 'models/feed_post.dart';
import 'screens/coming_soon_screen.dart';
import 'screens/drafts_screen.dart';
import 'screens/hashtag_screen.dart';
import 'screens/community_chat_screen.dart';
import 'screens/community_screen.dart';
import 'screens/community_settings_screen.dart';
import 'screens/new_community_screen.dart';
import 'screens/thread_screen.dart';
import 'screens/topic_screen.dart';
import 'screens/feed_signals_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/muted_screens.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/profile_share_screen.dart';
import 'screens/help_screen.dart';
import 'screens/post_analytics_screen.dart';
import 'screens/post_collection_screen.dart';
import 'screens/post_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/wallet_transactions_screen.dart';
import 'screens/settings_subscreens.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/signup_verify_email.dart';
import 'screens/root_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/video_feed_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/composer_screen.dart';
import 'screens/delete_account_screen.dart';
import 'screens/messaging_settings_screen.dart';
import 'screens/new_message_screen.dart';
import 'services/share_inbox.dart' show SharedContent;
import 'screens/onboard_step1_screen.dart';
import 'screens/onboard_step2_screen.dart';
import 'screens/onboard_step3_screen.dart';
import 'screens/follow_list_screen.dart';
import 'screens/comment_screen.dart';
import 'widgets/kyron_app_bar.dart';

class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';
  static const signup = '/signup';
  static const signupVerifyEmail = '/verify-email';
  static const signupComplete = '/signup-complete';
  static const onboardStep1 = '/onboard/step1';
  static const onboardStep2 = '/onboard/step2';
  static const onboardStep3 = '/onboard/step3';
  static const forgot = '/forgot';
  static const home = '/home';
  static const composer = '/composer';
  static const createArLens = '/create/ar-lens';
  static const createVoicePost = '/create/voice';
  static const goLive = '/create/live';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const postDetail = '/post';

  /// One comment and the conversation under it.
  static const comment = '/comment';
  static const postAnalytics = '/post/analytics';
  static const insights = '/insights';
  static const hashtag = '/tag';
  static const topic = '/topic';
  static const thread = '/thread';
  static const newMessage = '/messages/new';
  static const messagingSettings = '/settings/messaging';
  static const deleteAccount = '/settings/delete-account';
  static const newCommunity = '/communities/new';
  static const communitySettings = '/settings/communities';
  static const community = '/community';

  /// One chat in a community, by its id: where a push about it opens.
  static const communityChat = '/community-chat';
  static const drafts = '/composer/drafts';
  static const mutedWords = '/settings/muted-words';
  static const feedSignals = '/settings/feed-signals';
  static const mutedAccounts = '/settings/muted-accounts';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const profileShare = '/profile/share';
  static const videoFeed = '/videos';
  static const followers = '/profile/followers';
  static const following = '/profile/following';
  static const search = '/search';
  static const savedPosts = '/saved';
  static const likedPosts = '/liked';
  static const help = '/help';
  static const about = '/about';
  static const aboutStatus = '/about/status';
  static const aboutSystemLog = '/about/system-log';
  static const aboutErrorReport = '/about/error-report';
  static const settingsChangeEmail = '/settings/change-email';
  static const settingsBlockedUsers = '/settings/blocked-users';
  static const settingsPasswordLogin = '/settings/password-login';
  static const settingsFontSize = '/settings/font-size';
  static const settingsLanguage = '/settings/language';
  static const settingsNotifications = '/settings/notifications';
  static const settingsContactSupport = '/settings/contact-support';
  static const settingsFeedback = '/settings/feedback';
  static const wallet = '/settings/wallet';

  /// The wallet's transaction history. Takes an optional
  /// [WalletTransactionFocus] naming the row to open first.
  static const walletTransactions = '/settings/wallet/transactions';
  static const accountStatus = '/settings/account-status';
  static const yourReports = '/settings/your-reports';
  static const verification = '/verification';

  /// The team's queues. Only offered to an account on the team; the server
  /// answers 404 to anybody else.
  static const moderation = '/moderation';

  /// One account's record, for the team. Takes the account id.
  static const moderationAccount = '/moderation/account';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (!financialFeaturesEnabled &&
        (settings.name == wallet || settings.name == walletTransactions)) {
      return _page(const SettingsScreen());
    }
    switch (settings.name) {
      case splash:
        return _page(const SplashScreen());

      case welcome:
        return _page(const WelcomeScreen());

      case login:
        return _page(const LoginScreen());

      case signup:
        return _page(const SignupScreen());

      case signupVerifyEmail:
        final args = settings.arguments as Map<String, String>?;
        return _page(SignupVerifyEmailScreen(email: args?['email'] ?? ''));

      case onboardStep1:
        final args = settings.arguments;
        return _page(
          OnboardStep1Screen(
            model: args is OnboardingModel ? args : OnboardingModel(),
          ),
        );

      case onboardStep2:
        return _page(
          OnboardStep2Screen(model: settings.arguments as OnboardingModel),
        );

      case onboardStep3:
        return _page(
          OnboardStep3Screen(model: settings.arguments as OnboardingModel),
        );

      case forgot:
        return _page(const ForgotPasswordScreen());

      // The gate, not the app shell. Every way into the app arrives here --
      // sign-in, sign-up, and the end of onboarding -- and RootScreen is the
      // single place that chooses between the welcome screen, onboarding and
      // MainContainer. Pointing this straight at MainContainer is what let
      // sign-up drop people into a half-configured app: the onboarding check
      // only ran on a cold start, so the launch right after signing up looked
      // fine and the next one demanded a profile.
      case home:
        return _page(const RootScreen());

      // A handle, or nothing at all for your own profile. The old route also
      // accepted a DID and a ProfileModel and, given neither, invented an
      // account called "@current" with the DID "did:plc:currentuser".
      case profile:
        return _page(
          ProfileScreen(username: usernameFromArguments(settings.arguments)),
        );

      case editProfile:
        return _page(const EditProfileScreen());

      case profileShare:
        return _page(const ProfileShareScreen());

      case search:
        // A query to start from: the words chosen in a post's text menu.
        final query = settings.arguments;
        return _page(
          SearchScreen(initialQuery: query is String ? query : null),
        );

      case savedPosts:
        return _page(const PostCollectionScreen.saved());

      case likedPosts:
        return _page(const PostCollectionScreen.liked());

      case Routes.settings:
        return _page(const SettingsScreen());

      case notifications:
        return _page(const NotificationsScreen());

      case comment:
        final id = settings.arguments;
        return _page(
          id is String && id.isNotEmpty
              ? CommentScreen(commentId: id)
              : const _UnknownRoute(name: comment),
        );

      case postDetail:
        final id = settings.arguments;
        return _page(
          id is String && id.isNotEmpty
              ? PostDetailScreen(postId: id)
              : const _UnknownRoute(name: postDetail),
        );

      case insights:
        return _page(const InsightsScreen());

      case postAnalytics:
        final id = settings.arguments;
        return _page(
          id is String && id.isNotEmpty
              ? PostAnalyticsScreen(postId: id)
              : const _UnknownRoute(name: postAnalytics),
        );

      case videoFeed:
        final args = settings.arguments;
        return _page(
          args is VideoFeedArgs
              ? VideoFeedScreen(args: args)
              : const _UnknownRoute(name: videoFeed),
        );

      case followers:
      case following:
        final args = settings.arguments;
        return _page(
          args is FollowListArgs
              ? FollowListScreen(args: args)
              : _UnknownRoute(name: settings.name ?? followers),
        );

      case help:
        return _page(const HelpScreen());

      case about:
        return _page(const AboutScreen());

      case aboutStatus:
        return _page(const ServiceStatusScreen());

      case aboutSystemLog:
        return _page(const SystemLogScreen());

      case aboutErrorReport:
        return _page(const ErrorReportScreen());

      case settingsChangeEmail:
        return _page(const SettingsChangeEmailScreen());

      case settingsPasswordLogin:
        return _page(const SettingsPasswordLoginScreen());

      case settingsFontSize:
        return _page(const SettingsFontSizeScreen());

      case settingsLanguage:
        return _page(const SettingsLanguageScreen());

      case settingsNotifications:
        return _page(const SettingsNotificationsScreen());

      case settingsContactSupport:
        return _page(const SettingsContactSupportScreen());

      case wallet:
        return _page(const WalletScreen());

      case walletTransactions:
        final focus = settings.arguments;
        return _page(WalletTransactionsScreen(
          focus: focus is WalletTransactionFocus ? focus : null,
        ));

      case accountStatus:
        return _page(const AccountStatusScreen());

      case yourReports:
        return _page(const YourReportsScreen());

      case verification:
        return _page(const VerificationScreen());

      case moderation:
        return _page(const ModerationQueueScreen());

      case moderationAccount:
        final id = settings.arguments;
        if (id is! String) return _page(const ModerationQueueScreen());
        return _page(ModerationAccountScreen(accountId: id));

      // A FeedbackKind starts the form on it: Contact support asks a question.
      case settingsFeedback:
        final kind = settings.arguments;
        return _page(
          kind is FeedbackKind
              ? SettingsFeedbackScreen(kind: kind)
              : const SettingsFeedbackScreen(),
        );

      // A QuotedPost argument opens the composer to quote it.
      case composer:
        final quoting = settings.arguments;
        // Something another app shared, to post.
        if (quoting is SharedContent) {
          return _page(ComposerScreen(shared: quoting));
        }
        return _page(
          ComposerScreen(
            quoting: switch (quoting) {
              QuotedPost q => q,
              FeedPost p => QuotedPost(
                  id: p.id,
                  content: p.content,
                  createdAt: p.createdAt,
                  author: p.author,
                  media: p.media,
                ),
              _ => null,
            },
          ),
        );

      case drafts:
        return _page(const DraftsScreen());

      case hashtag:
        final tag = settings.arguments;
        return _page(
          tag is String && tag.isNotEmpty
              ? HashtagScreen(tag: tag)
              : const _UnknownRoute(name: hashtag),
        );

      case topic:
        final topicArgs = settings.arguments;
        return _page(
          topicArgs is TopicArgs
              ? TopicScreen(args: topicArgs)
              : const _UnknownRoute(name: topic),
        );

      case community:
        final slug = settings.arguments;
        return _page(
          slug is String && slug.isNotEmpty
              ? CommunityScreen(slug: slug)
              : const _UnknownRoute(name: community),
        );

      case communityChat:
        final chatId = settings.arguments;
        return _page(
          chatId is String && chatId.isNotEmpty
              ? CommunityChatScreen(chatId: chatId)
              : const _UnknownRoute(name: communityChat),
        );

      case newMessage:
        return _page(const NewMessageScreen());

      case messagingSettings:
        return _page(const MessagingSettingsScreen());

      case deleteAccount:
        return _page(const DeleteAccountScreen());

      case newCommunity:
        return _page(const NewCommunityScreen());

      case communitySettings:
        return _page(const CommunitySettingsScreen());

      case thread:
        final threadArgs = settings.arguments;
        return _page(
          threadArgs is ThreadArgs
              ? ThreadScreen(args: threadArgs)
              : const _UnknownRoute(name: thread),
        );

      case mutedWords:
        return _page(const MutedWordsScreen());

      case feedSignals:
        return _page(const FeedSignalsScreen());

      case mutedAccounts:
        return _page(const MutedAccountsScreen());

      case createArLens:
        return _page(const ArLensScreen());

      // A voice post is a normal post that opens with the recorder up.
      case createVoicePost:
        return _page(const ComposerScreen(startWithVoice: true));

      case goLive:
        return _page(const ComingSoonScreen.live());

      // An unknown name is a bug in the caller, and sending it to the splash
      // screen hid that: the app appeared to hang on a logo. It now says which
      // route was asked for.
      default:
        return _page(_UnknownRoute(name: settings.name));
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child) =>
      MaterialPageRoute<dynamic>(builder: (_) => child);

  /// The handle a profile route was asked for, without its leading @.
  ///
  /// Null means the signed-in account, which is what the drawer's avatar and
  /// the app bar pass.
  static String? usernameFromArguments(Object? arguments) {
    String? raw;
    if (arguments is String) {
      raw = arguments;
    } else if (arguments is ProfileModel) {
      raw = arguments.username;
    } else if (arguments is Map) {
      final value = arguments['username'] ?? arguments['handle'];
      if (value is String) raw = value;
    }

    final handle = raw?.replaceFirst('@', '').trim();
    return (handle == null || handle.isEmpty) ? null : handle;
  }
}

/// Opens someone's profile: by handle when they have one, by account id when
/// they do not.
///
/// A handle is only set during onboarding, so plenty of accounts have none --
/// including, in testing, the signed-in one. Every list that offered to open a
/// profile required a handle and quietly did nothing without one, which is why
/// people found in search, in followers and in following could not be opened
/// at all.
void openProfile(BuildContext context, {String? username, String? userId}) {
  final handle = username?.replaceFirst('@', '').trim();
  final id = userId?.trim();
  final target = handle != null && handle.isNotEmpty ? handle : id;
  if (target == null || target.isEmpty) return;
  Navigator.pushNamed(context, Routes.profile, arguments: target);
}

class _UnknownRoute extends StatelessWidget {
  final String? name;

  const _UnknownRoute({required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KyronAppBar(title: Text('Page not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            name == null || name!.contains('?') || name!.contains('#')
                ? 'That screen does not exist.'
                : 'No screen is registered for "$name".',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
