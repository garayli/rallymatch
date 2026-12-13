import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_links.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Opens a URL; injectable so widget tests can record taps instead.
typedef UrlLauncher = Future<bool> Function(Uri url);

Future<bool> launchExternal(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Opens [url] with [launcher]; a failed launch shows a floating snackbar.
Future<void> openLegalLink(
    BuildContext context, String url, UrlLauncher launcher) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.errorUnknown;
  var ok = false;
  try {
    ok = await launcher(Uri.parse(url));
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger.showSnackBar(SnackBar(
      content: Text(failed),
      behavior: SnackBarBehavior.floating,
    ));
  }
}

/// A localized sentence with tappable Terms of Use and Privacy Policy links.
/// [sentence] gets the two placeholder markers and returns the translated
/// text, so each language keeps its own word order; the links are TextSpans
/// so they wrap with the rest of the line.
class LegalLinksText extends StatefulWidget {
  final String Function(String terms, String privacyPolicy) sentence;
  final String termsLabel;
  final String privacyLabel;
  final TextStyle style;
  final TextAlign textAlign;
  final UrlLauncher launcher;

  const LegalLinksText({
    super.key,
    required this.sentence,
    required this.termsLabel,
    required this.privacyLabel,
    required this.style,
    this.textAlign = TextAlign.start,
    this.launcher = launchExternal,
  });

  @override
  State<LegalLinksText> createState() => _LegalLinksTextState();
}

class _LegalLinksTextState extends State<LegalLinksText> {
  static const _termsMarker = '\u0001';
  static const _privacyMarker = '\u0002';
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => openLegalLink(context, termsUrl, widget.launcher);
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => openLegalLink(context, privacyUrl, widget.launcher);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style;
    final link = base.copyWith(
      color: RallyColors.accent,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: RallyColors.accent,
    );
    final text = widget.sentence(_termsMarker, _privacyMarker);
    final spans = <InlineSpan>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) spans.add(TextSpan(text: buf.toString()));
      buf.clear();
    }

    for (final ch in text.split('')) {
      if (ch == _termsMarker) {
        flush();
        spans.add(TextSpan(
            text: widget.termsLabel, recognizer: _termsTap, style: link));
      } else if (ch == _privacyMarker) {
        flush();
        spans.add(TextSpan(
            text: widget.privacyLabel, recognizer: _privacyTap, style: link));
      } else {
        buf.write(ch);
      }
    }
    flush();

    return Text.rich(
      TextSpan(style: base, children: spans),
      textAlign: widget.textAlign,
    );
  }
}

/// "I have read and accept the <Terms of Use> and the <Privacy Policy>"
/// checkbox. Holds no state: the caller owns [value] and persists acceptance.
/// Tapping the sentence outside the links toggles the box too.
class TermsConsent extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final UrlLauncher launcher;

  const TermsConsent({
    super.key,
    required this.value,
    required this.onChanged,
    this.launcher = launchExternal,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: RallyColors.accent,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LegalLinksText(
                sentence: l.termsConsentLabel,
                termsLabel: l.termsConsentTermsLink,
                privacyLabel: l.termsConsentPrivacyLink,
                launcher: launcher,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: RallyColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
