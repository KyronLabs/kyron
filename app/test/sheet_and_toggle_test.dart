import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_app/widgets/app_sheet.dart';
import 'package:kyron_app/widgets/kyron_toggle.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        home: Scaffold(body: child),
      );

  testWidgets('a sheet title is fontSize5 at w600 in onSurface',
      (tester) async {
    await tester.pumpWidget(host(const SheetTitle('Display currency')));

    final text = tester.widget<Text>(find.byType(Text));
    final style = text.style!;
    final scheme =
        Theme.of(tester.element(find.byType(SheetTitle))).colorScheme;
    expect(style.fontSize, TypographyTokens.fontSize5);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.color, scheme.onSurface);
  });

  testWidgets('a long sheet title wraps instead of shouting or shrinking', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 120,
          child: SheetTitle('A title that will not fit on one line'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a switch row toggles from anywhere on the row', (tester) async {
    var value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => KyronSwitchTile(
            value: value,
            onChanged: (next) => setState(() => value = next),
            title: 'Read receipts',
            semanticsLabel: 'Read receipts',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Read receipts'));
    await tester.pumpAndSettle();
    expect(value, isTrue);

    await tester.tap(find.byType(KyronToggle));
    await tester.pumpAndSettle();
    expect(value, isFalse);
  });

  testWidgets('a switch row without a change handler sits inert', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const KyronSwitchTile(
          value: true,
          onChanged: null,
          title: 'Read receipts',
          semanticsLabel: 'Read receipts',
        ),
      ),
    );

    final toggle = tester.widget<KyronToggle>(find.byType(KyronToggle));
    expect(toggle.enabled, isFalse);

    await tester.tap(find.byType(KyronToggle));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
