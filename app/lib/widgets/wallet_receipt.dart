import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import 'toast.dart';

/// A single ticket for both ledger entries and withdrawal requests.
class WalletReceipt extends StatelessWidget {
  const WalletReceipt({
    super.key,
    required this.amount,
    required this.caption,
    required this.reference,
    required this.fields,
    this.referenceLabel,
  });

  final String amount;
  final String caption;
  final String reference;
  final String? referenceLabel;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppLocalizations.of(context);
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.radius20),
        side: BorderSide(color: scheme.onSurface.withValues(alpha: .1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(SpacingTokens.space20),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Image.asset('assets/gifts/coin.png',
                    width: 32, height: 32, excludeFromSemantics: true),
                const SizedBox(width: SpacingTokens.space8),
                Flexible(
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(amount,
                            style: TextStyle(
                                fontSize: TypographyTokens.fontSize9,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface)))),
              ]),
              const SizedBox(height: SpacingTokens.space4),
              Text(caption,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface.withValues(alpha: .7))),
              if (fields.isNotEmpty) ...[
                const SizedBox(height: SpacingTokens.space20),
                const Divider(height: 1),
                const SizedBox(height: SpacingTokens.space8),
                ...fields,
              ],
            ]),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  KyronTheme.darkBackground,
                  KyronTheme.darkBackground,
                  Color(0xFFFF0000)
                ],
                stops: [0, .58, 1],
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 4, 2),
              child: Row(children: [
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        referenceLabel ??
                            strings.ui(
                                'ui_wallet_withdrawal_reference', 'Reference'),
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: Colors.white70)),
                    SelectableText(reference,
                        style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                )),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                  icon: const Icon(Iconsax.copy_copy,
                      color: Colors.white, size: 20),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: reference));
                    if (context.mounted)
                      Toast.show(
                          context, strings.ui('ui_cchat_copied', 'Copied'));
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class ReceiptField extends StatelessWidget {
  const ReceiptField({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = Text(label,
        style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: .7)));
    final detail = SelectableText(value,
        textAlign: TextAlign.end,
        style:
            theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpacingTokens.space8),
      child: LayoutBuilder(builder: (context, constraints) {
        final stack = value.length > 21 ||
            MediaQuery.textScalerOf(context).scale(TypographyTokens.fontSize3) *
                    18 >
                constraints.maxWidth;
        if (stack) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                const SizedBox(height: SpacingTokens.space4),
                detail,
              ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: title),
          const SizedBox(width: SpacingTokens.space12),
          Flexible(
              child: Align(
                  alignment: AlignmentDirectional.centerEnd, child: detail)),
        ]);
      }),
    );
  }
}
