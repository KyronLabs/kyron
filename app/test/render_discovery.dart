import 'package:kyron_app/screens/onboard_step3_screen.dart';
import 'package:kyron_app/models/onboarding_model.dart';
import 'package:kyron_app/services/profile_service.dart';
import 'package:kyron_app/widgets/atomic_card.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:kyron_design_system/kyron_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/community.dart';
import 'package:kyron_app/models/current_user.dart';
import 'package:kyron_app/models/explore_entry.dart';
import 'package:kyron_app/models/feed_post.dart';
import 'package:kyron_app/models/post_media.dart';
import 'package:kyron_app/models/profile_summary.dart';
import 'package:kyron_app/providers/communities_provider.dart';
import 'package:kyron_app/providers/current_user_provider.dart';
import 'package:kyron_app/providers/explore_provider.dart';
import 'package:kyron_app/providers/feed_provider.dart';
import 'package:kyron_app/providers/profile_provider.dart';
import 'package:kyron_app/repositories/communities_repository.dart';
import 'package:kyron_app/repositories/current_user_repository.dart';
import 'package:kyron_app/repositories/feed_repository.dart';
import 'package:kyron_app/repositories/profile_repository.dart';
import 'package:kyron_app/routes.dart';
import 'package:kyron_app/screens/explore_screen.dart';
import 'package:kyron_app/services/api_client.dart';
import 'package:kyron_app/widgets/app_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Explore, on one page: a search box, people and communities to find, the
/// tags actually in use, and a grid of what people post.
///
/// It was three tabs, and all three were thin: a topic catalogue nobody had
/// filled, a "trending" list of tags used once each, and the people a tab
/// away -- while two posts in three carry a picture and Explore showed none.

/// Thrown by a fake to stand in for the network being down.
class _Down implements Exception {}

FeedPost _photo(String id, {int pictures = 1}) => FeedPost(
      id: id,
      content: 'post $id',
      createdAt: DateTime(2026, 10, 14),
      author: const FeedAuthor(id: 'someone', name: 'Someone'),
      media: [
        for (var i = 0; i < pictures; i++)
          PostMedia(
            id: '$id-$i',
            kind: MediaKind.image,
            url: 'https://cdn.invalid/$id-$i.jpg',
            width: 1000,
            height: 800,
          ),
      ],
    );

class _FakeFeed extends FeedRepository {
  _FakeFeed({this.tags = const [], this.posts = const [], this.fails = false})
      : super(ApiClient());

  final List<TrendingTag> tags;
  final List<FeedPost> posts;
  final bool fails;

  @override
  Future<List<TrendingTag>> trendingTags({int limit = 25}) async => tags;

  @override
  Future<FeedPage> explore({String? cursor, int limit = 30}) async {
    if (fails) throw _Down();
    return FeedPage(items: posts);
  }
}

class _FakeProfile extends ProfileRepository {
  _FakeProfile({
    this.topicList = const [],
    this.people = const [],
    this.toggleFails = false,
  }) : super(ApiClient());

  final List<Topic> topicList;
  final List<ProfileSummary> people;
  final bool toggleFails;

  final List<String> followed = [];

  @override
  Future<List<Topic>> topics() async => topicList;

  @override
  Future<int> setTopic(String slug, bool following) async {
    if (toggleFails) throw _Down();
    return following ? 101 : 99;
  }

  @override
  Future<SuggestionPage> suggested({int? cursor, int limit = 20}) async =>
      SuggestionPage(items: people);

  @override
  Future<void> follow(String userId) async => followed.add(userId);
}

class _FakeCommunities extends CommunitiesRepository {
  _FakeCommunities(this.discoverable) : super(ApiClient());

  final List<Community> discoverable;
  final List<String> joined = [];

  @override
  Future<CommunityPage> discover({String? query, int limit = 30}) async =>
      CommunityPage(items: discoverable);

  @override
  Future<CommunityPage> mine({
    String? cursor,
    int limit = 20,
    CommunityFilter filter = CommunityFilter.all,
  }) async =>
      const CommunityPage();

  @override
  Future<Community> setMembership(String slug, bool join) async {
    joined.add(slug);
    final c = discoverable.firstWhere((c) => c.slug == slug);
    return Community(
      id: c.id,
      slug: c.slug,
      name: c.name,
      members: c.members + 1,
      posts: c.posts,
      joined: true,
      role: CommunityRole.member,
    );
  }
}

/// The app-bar avatar reads the signed-in account, which is a request.
class _FakeUser implements CurrentUserRepository {
  @override
  Future<CurrentUser> fetchMe({bool force = false}) async =>
      CurrentUser.fromJson(const {'id': 'me', 'username': 'me'});
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The route the screen last pushed, and what it carried.
RouteSettings? lastPush;

Future<void> _pump(
  WidgetTester tester, {
  _FakeFeed? feed,
  _FakeProfile? profile,
  _FakeCommunities? communities,
  void Function(double)? onScrollProgress,
}) async {
  lastPush = null;
  final feedRepo = feed ?? _FakeFeed();
  final profileRepo = profile ?? _FakeProfile();

  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserRepositoryProvider.overrideWithValue(_FakeUser()),
        feedRepositoryProvider.overrideWithValue(feedRepo),
        profileRepositoryProvider.overrideWithValue(profileRepo),
        trendingProvider.overrideWith((ref) => TrendingNotifier(feedRepo)),
        topicsProvider.overrideWith((ref) => TopicsNotifier(profileRepo)),
        suggestedPeopleProvider.overrideWith(
          (ref) => SuggestedPeopleNotifier(profileRepo),
        ),
        communitiesRepositoryProvider.overrideWithValue(
          communities ?? _FakeCommunities(const []),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: (settings) {
          lastPush = settings;
          return MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('pushed')),
          );
        },
        home: Scaffold(
          body: ExploreScreen(
            drawerKey: GlobalKey<AppDrawerState>(),
            onScrollProgress: onScrollProgress ?? (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

const _ada = ProfileSummary(id: 'a', name: 'Ada Bello', username: 'ada');
const _chess = Community(
  id: 'c1',
  slug: 'chess',
  name: 'Lagos Chess',
  members: 48,
  posts: 3,
);

class _Suggestions extends ProfileService {
  @override
  Future<List<ProfileSummary>> getSuggestedUsers() async => people;
}
const people=[
ProfileSummary(id:'1',name:'Nana Ama',username:'nana',bio:'Street photos'),
ProfileSummary(id:'2',name:'Kojo Mensah',username:'kojo',bio:'Live music'),
ProfileSummary(id:'3',name:'Maya Lee',username:'maya',bio:'Art & film'),
ProfileSummary(id:'4',name:'Eli Boateng',username:'eli',bio:'Tech in Accra'),
ProfileSummary(id:'5',name:'Afi Owusu',username:'afi',bio:'Poetry'),
ProfileSummary(id:'6',name:'Kofi Danso',username:'kofi',bio:'Food & travel'),
];
const out = String.fromEnvironment('shots', defaultValue: '/tmp/kyron-shots');

void main() {
  testWidgets('render', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Directory(out).createSync(recursive: true);
    await tester.runAsync(() async {
      final manifest = await rootBundle.loadString('FontManifest.json');
      for (final entry in jsonDecode(manifest) as List) {
        final loader = FontLoader(entry['family'] as String);
        for (final font in entry['fonts']) {
          loader.addFont(rootBundle.load(font['asset'] as String));
        }
        await loader.load();
        // Flutter tests replace unknown platform faces with square glyphs.
        // Preview the bundled fallback on runners without Times New Roman.
        if (entry['family'] == 'LiberationSerif') {
          final fallback = FontLoader('Times New Roman');
          for (final font in entry['fonts']) {
            fallback.addFont(rootBundle.load(font['asset'] as String));
          }
          await fallback.load();
        }
      }
    });
    const root = ValueKey('composer-preview');
    debugDisableShadows = false;
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.padding = const FakeViewPadding(top: 94, bottom: 68);

    Future<void> shoot(String name) async {
      await tester.pump(const Duration(milliseconds: 400));
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(root),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      File('$out/$name.png').writeAsBytesSync(bytes!);
    }

    for(final dark in [false,true]){
      final theme=dark?KyronTheme.darkTheme:KyronTheme.lightTheme;
      final suffix=dark?'dark':'light';
      final feedRepo=_FakeFeed(tags:const [TrendingTag(tag:'photography',posts:84),TrendingTag(tag:'music',posts:52)]);
      final profileRepo=_FakeProfile(people:people);
      final model=OnboardingModel();
      await tester.pumpWidget(RepaintBoundary(key:root, child:ProviderScope(
        key:ValueKey('explore-$suffix'),
        overrides:[
        currentUserRepositoryProvider.overrideWithValue(_FakeUser()),
        feedRepositoryProvider.overrideWithValue(feedRepo),
        profileRepositoryProvider.overrideWithValue(profileRepo),
        trendingProvider.overrideWith((ref) => TrendingNotifier(feedRepo)),
        topicsProvider.overrideWith((ref) => TopicsNotifier(profileRepo)),
        suggestedPeopleProvider.overrideWith((ref)=>SuggestedPeopleNotifier(profileRepo)),
        communitiesRepositoryProvider.overrideWithValue(_FakeCommunities(const [
          Community(id:'art',slug:'art',name:'Art & Illustration',description:'Share sketches and get feedback on your work.',members:3250,posts:142),
          Community(id:'film',slug:'film',name:'Accra Film Club',description:'Film nights in Accra.',members:986,posts:63),
          _chess,
          Community(id:'books',slug:'books',name:'Book Club',members:141,posts:20),
        ])),
        ],child:MaterialApp(theme:theme,debugShowCheckedModeBanner:false,home:Scaffold(body:ExploreScreen(drawerKey:GlobalKey<AppDrawerState>(),onScrollProgress:(_){}))))));
      await tester.pumpAndSettle();
      await shoot('explore-$suffix');
      await tester.pumpWidget(RepaintBoundary(key:root,child:ProviderScope(key:ValueKey('grid-$suffix'),overrides:[onboardingProfilesProvider.overrideWithValue(_Suggestions())],child:MaterialApp(theme:theme,debugShowCheckedModeBanner:false,home:OnboardStep3Screen(model:model)))));
      await tester.pumpAndSettle();
      await shoot('people-$suffix');
      expect(find.byType(AtomicCard),findsWidgets);
      await tester.tap(find.text('Follow').first);
      await tester.pumpAndSettle();
      expect(model.followedAccounts,['1']);
      await shoot('picked-$suffix');
      expect(tester.renderObject<RenderParagraph>(find.text("Following")).didExceedMaxLines, isFalse);
      await tester.tap(find.text('Following'));
      await tester.pumpAndSettle();
      expect(model.followedAccounts,isEmpty);
    }
    debugDisableShadows=true;
  });
}
