import 'package:flutter/material.dart';
import 'package:kyron_app/widgets/kyron_progress_bar.dart';
import 'package:flutter/services.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../l10n/app_localizations.dart';
import '../services/api_client.dart';
import '../widgets/app_sheet.dart';

class TranslationSheet {
  const TranslationSheet._();

  static Future<void> show(
    BuildContext context,
    String content,
    String postId,
  ) {
    return showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _Sheet(content: content, postId: postId),
    );
  }
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.content, required this.postId});

  final String content;
  final String postId;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  static const channel = MethodChannel('so.kyron.app/translation');
  bool busy = false;
  bool tried = false;
  bool cloud = false;
  bool original = false;
  String? result;

  Future<void> run({bool online = false}) async {
    if (busy) return;
    final target = Localizations.localeOf(context).languageCode;
    setState(() {
      busy = true;
      cloud = online;
    });
    String? value;
    try {
      if (online) {
        final response = await ApiClient().dio.post<Map<String, dynamic>>(
          '/feed/posts/${widget.postId}/translation',
          queryParameters: {'to': target},
        );
        value = response.data?['text'] as String?;
      } else {
        value = await channel.invokeMethod<String>('translate', {
          'text': widget.content,
          'target': target,
        });
      }
    } catch (_) {
      // Keep the original available even offline or at the cloud quota.
    }
    if (!mounted) return;
    setState(() {
      tried = true;
      busy = false;
      result = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final translated = result?.isNotEmpty ?? false;
    final showResult = translated && !original;
    final displayed = showResult ? result! : widget.content;
    final credit = cloud ? 'Translated by Microsoft' : 'Translated by Google';
    final showOriginal = MaterialLocalizations.of(context).backButtonTooltip;
    final language = Localizations.localeOf(context).toLanguageTag();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SpacingTokens.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.translate, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: SpacingTokens.space8),
            if (busy)
              const KyronProgressBar()
            else if (translated) ...[
              if (showResult) Text(credit),
              TextButton(
                onPressed: () => setState(() => original = !original),
                child: Text(original ? l.translate : showOriginal),
              ),
            ] else if (result == '')
              Text('${l.post} · $language ✓')
            else ...[
              if (!tried) Text('${l.languages} · ↓ Wi-Fi'),
              TextButton(
                onPressed: () => run(),
                child: Text(tried ? l.retry : l.translate),
              ),
              if (tried && !cloud) ...[
                TextButton(
                  onPressed: () => run(online: true),
                  child: Text('${l.send} · ${l.post} → Microsoft Translator'),
                ),
              ],
            ],
            const SizedBox(height: SpacingTokens.space8),
            SelectableText(displayed),
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: displayed));
              },
              child: Text(l.copy),
            ),
          ],
        ),
      ),
    );
  }
}
