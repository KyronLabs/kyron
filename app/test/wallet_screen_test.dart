import 'dart:async';
import 'package:kyron_app/models/country.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/models/gift.dart';
import 'package:kyron_app/models/user.dart';
import 'package:kyron_app/providers/auth_provider.dart';
import 'package:kyron_app/providers/gifts_provider.dart';
import 'package:kyron_app/repositories/gifts_repository.dart';
import 'package:kyron_app/screens/wallet_screen.dart';
import 'package:kyron_app/screens/wallet_settings_screen.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

class _Gifts extends Fake implements GiftsRepository {
  final reads = <Completer<GiftWallet>>[];

  @override
  Future<GiftWallet> wallet() {
    final read = Completer<GiftWallet>();
    reads.add(read);
    return read.future;
  }
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('wallet states (dark $dark)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final preview = Platform.environment['WALLET_PREVIEW'] == '1';
      if (preview) {
        await tester.runAsync(() async {
          final fonts =
              jsonDecode(await rootBundle.loadString('FontManifest.json'))
                  as List;
          for (final entry in fonts) {
            final loader = FontLoader(entry['family'] as String);
            for (final font in entry['fonts']) {
              loader.addFont(rootBundle.load(font['asset'] as String));
            }
            await loader.load();
          }
        });
      }
      final names = await tester.runAsync(
        () async =>
            (jsonDecode(await rootBundle.loadString('assets/countries/en.json'))
                    as Map)
                .cast<String, String>(),
      );
      final gifts = _Gifts();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            countryNamesProvider('en').overrideWith((ref) async => names!),
            walletCurrencyProvider.overrideWith((ref) async => 'AUTO'),
            walletPriceProvider.overrideWith(
              (ref) async => (currency: 'GHS', perCoin: 0.05),
            ),
            currentAuthUserProvider.overrideWith(
              (ref) => User(id: 'creator', email: 'creator@example.test'),
            ),
            giftsRepositoryProvider.overrideWithValue(gifts),
          ],
          child: MaterialApp(
            builder: (context, child) => RepaintBoundary(
              key: const ValueKey('wallet-preview-root'),
              child: child,
            ),
            debugShowCheckedModeBanner: false,
            theme: dark ? KyronTheme.darkTheme : KyronTheme.lightTheme,
            home: const WalletScreen(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gifts.reads.single.completeError(const FormatException());
      await tester.pumpAndSettle();

      expect(find.text('Could not load this list'), findsOneWidget);

      // The refresh button is gone: a pull is the whole refresh.
      await tester.fling(
        find.byType(ListView),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(gifts.reads, hasLength(2));
      gifts.reads.last.complete(
        const GiftWallet(
          coins: 1234,
          earned: 16,
          withdrawableEarned: 9,
          purchased: 900,
          promotional: 300,
          legacyComplimentary: 34,
        ),
      );
      await tester.pumpAndSettle();

      if (preview) {
        for (final art in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((art.widget as Image).image, art),
          );
        }
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('wallet-preview-root')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            'wallet-${dark ? 'dark' : 'light'}.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.byTooltip('Wallet settings'));
      await tester.pumpAndSettle();
      expect(find.text('Display currency'), findsOneWidget);
      expect(find.text('Coins FAQ'), findsOneWidget);
      if (preview) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('wallet-preview-root')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            'wallet-settings-${dark ? 'dark' : 'light'}.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.text('Display currency'));
      await tester.pumpAndSettle();
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      if (preview) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('wallet-preview-root')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            'wallet-currency-${dark ? 'dark' : 'light'}.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.enterText(find.byType(TextField), 'ghana');
      await tester.pumpAndSettle();
      expect(find.text('Ghana'), findsOneWidget);
      expect(find.text('France'), findsNothing);
      await tester.tap(find.text('Ghana'));
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Google Play currency (GHS)'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1,234 coins'), findsOneWidget);
      expect(find.text('16 coins'), findsOneWidget);
      expect(find.text('9 coins'), findsOneWidget);
      expect(find.text('Purchased coins'), findsOneWidget);
      expect(find.text('900 coins'), findsOneWidget);
      expect(find.text('Reward coins'), findsOneWidget);
      expect(find.text('300 coins'), findsOneWidget);
      expect(find.text('Legacy complimentary coins'), findsOneWidget);
      expect(find.text('34 coins'), findsOneWidget);
      await tester.tap(find.text('Recharge'));
      await tester.pumpAndSettle();
      expect(find.text('Buy coins'), findsOneWidget);
      final shop = find.ancestor(
        of: find.text('Buy coins'),
        matching: find.byType(BottomSheet),
      );
      await tester.tap(
        find.descendant(of: shop, matching: find.byTooltip('Coin help')),
      );
      await tester.pumpAndSettle();
      expect(find.text('How do I buy coins?'), findsOneWidget);
      await tester.tap(find.text('How do I buy coins?'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Choose a coin pack and tap Recharge'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Buy coins'))).pop();
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Coins are not automatically replenished. '
          'New coins are awarded through Kyron reward programmes.',
        ),
        findsOneWidget,
      );

      await tester.fling(
        find.byType(ListView),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('1,234 coins'), findsNothing);

      gifts.reads.last.complete(
        const GiftWallet(
          coins: 0,
          earned: 0,
          recoveryNotices: [
            WalletRecoveryNotice(
              id: 'test-adjustment',
              correction: false,
              coins: 25,
              verifiedRefundCoins: 40,
              orderReference: 'test-order',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 coins'), findsNWidgets(3));
      expect(find.text('Purchased coins'), findsNothing);
      expect(gifts.reads, hasLength(3));
      // Adjustments no longer live on the wallet screen: they are rows of
      // the transactions history, with their own detail screen.
      expect(find.text('Recent adjustments'), findsNothing);
      expect(find.text('Adjustment reference: test-adjustment'), findsNothing);
      expect(find.text('Verified refund: 40 coins'), findsNothing);
    });
  }

  testWidgets('signed out wallet does not request balances', (tester) async {
    final gifts = _Gifts();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentAuthUserProvider.overrideWith((ref) => null),
          giftsRepositoryProvider.overrideWithValue(gifts),
        ],
        child: const MaterialApp(home: WalletScreen()),
      ),
    );

    expect(find.text('Sign in to Kyron'), findsOneWidget);
    expect(gifts.reads, isEmpty);
  });
}
