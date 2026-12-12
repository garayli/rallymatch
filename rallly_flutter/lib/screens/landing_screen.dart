import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_links.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/rally_primitives.dart';
import '../widgets/language_sheet.dart';
import '../l10n/l10n.dart';

typedef UrlLauncher = Future<bool> Function(Uri url);

Future<bool> _launchExternal(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

class LandingScreen extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  /// Opens the privacy policy URL; injectable for tests.
  final UrlLauncher launcher;

  const LandingScreen({
    super.key,
    required this.onGetStarted,
    required this.onSignIn,
    this.launcher = _launchExternal,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Hero gradient background ──────────────────────────────────────
          Container(
            width: double.infinity,
            height: size.height * 0.65,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A1628),
                  Color(0xFF1E3A5F),
                  Color(0xFF0A1628),
                ],
              ),
            ),
          ),

          // ── Court texture overlay ─────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.65,
            child: CustomPaint(painter: _CourtPainter()),
          ),

          // ── Content ───────────────────────────────────────────────────────
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // Logo bar
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                          child: Row(
                            children: [
                              const RallyWordmark(
                                  size: 28,
                                  accent: RallyColors.accent3,
                                  ink: Colors.white),
                              // Pick the language before signing up.
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton.icon(
                                    onPressed: () => showLanguageSheet(context),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white70,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                    ),
                                    icon: const Icon(Icons.language, size: 18),
                                    label: Text(
                                      context.l10n.languageName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 100.ms),

                        // Hero text
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 48, 28, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.landingHeadline,
                                style: const TextStyle(
                                  fontFamily: 'InstrumentSerif',
                                  fontSize: 46,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                  height: 1.05,
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideY(
                                    begin: 0.2,
                                    end: 0,
                                    delay: 200.ms,
                                    curve: Curves.easeOut,
                                  ),
                              const SizedBox(height: 18),
                              Text(
                                context.l10n.landingSubtitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.88),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                              ).animate().fadeIn(delay: 350.ms),
                            ],
                          ),
                        ),

                        const Spacer(),

                        const SizedBox(height: 28),

                        // ── CTA card ──────────────────────────────────────────────────
                        Container(
                          margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: RallyColors.bg,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 40,
                                offset: const Offset(0, -10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              RallyButton(
                                label: context.l10n.landingGetStarted,
                                onPressed: onGetStarted,
                                icon: Icons.sports_tennis,
                              ),
                              const SizedBox(height: 12),
                              RallyButton(
                                label: context.l10n.landingHaveAccount,
                                onPressed: onSignIn,
                                outlined: true,
                              ),
                              const SizedBox(height: 16),
                              _ConsentLine(launcher: launcher),
                            ],
                          ),
                        ).animate().fadeIn(delay: 500.ms).slideY(
                              begin: 0.1,
                              end: 0,
                              delay: 500.ms,
                              curve: Curves.easeOut,
                            ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "By continuing you confirm you've read our <Privacy Policy>." The localized
/// sentence is split around the placeholder so each language keeps its own
/// word order; the link is a TextSpan so it wraps with the rest of the line.
class _ConsentLine extends StatefulWidget {
  final UrlLauncher launcher;
  const _ConsentLine({required this.launcher});

  @override
  State<_ConsentLine> createState() => _ConsentLineState();
}

class _ConsentLineState extends State<_ConsentLine> {
  static const _marker = '\u0000';
  late final TapGestureRecognizer _tap;

  @override
  void initState() {
    super.initState();
    _tap = TapGestureRecognizer()..onTap = _open;
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.errorUnknown;
    var ok = false;
    try {
      ok = await widget.launcher(Uri.parse('$appOrigin/privacy'));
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final parts = l.landingConsent(_marker).split(_marker);
    final before = parts.first;
    final after = parts.length > 1 ? parts.sublist(1).join() : '';
    const base = TextStyle(
      fontSize: 13,
      height: 1.4,
      color: RallyColors.textSecondary,
    );

    // The whole 48dp line opens the policy, not just the ~18dp link text; the
    // link span's own recognizer keeps the link semantics for screen readers.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _open,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Text.rich(
            TextSpan(
              style: base,
              children: [
                if (before.isNotEmpty) TextSpan(text: before),
                TextSpan(
                  text: l.landingPrivacyPolicyLink,
                  recognizer: _tap,
                  style: base.copyWith(
                    color: RallyColors.accent,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: RallyColors.accent,
                  ),
                ),
                if (after.isNotEmpty) TextSpan(text: after),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// ─── Court line painter ───────────────────────────────────────────────────────
class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Baseline
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      paint,
    );
    // Service line
    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width, size.height * 0.45),
      paint,
    );
    // Center line
    canvas.drawLine(
      Offset(size.width / 2, size.height * 0.45),
      Offset(size.width / 2, size.height * 0.75),
      paint,
    );
    // Sidelines
    canvas.drawLine(
      Offset(size.width * 0.1, 0),
      Offset(size.width * 0.1, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.9, 0),
      Offset(size.width * 0.9, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
