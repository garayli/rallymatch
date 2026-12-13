import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/rally_primitives.dart';
import '../widgets/language_sheet.dart';
import '../widgets/terms_consent.dart';
import '../l10n/l10n.dart';

export '../widgets/terms_consent.dart' show UrlLauncher;

class LandingScreen extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  /// Opens the Terms / Privacy URLs; injectable for tests.
  final UrlLauncher launcher;

  const LandingScreen({
    super.key,
    required this.onGetStarted,
    required this.onSignIn,
    this.launcher = launchExternal,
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

/// "By continuing you accept our <Terms of Use> and confirm you've read our
/// <Privacy Policy>." Both links are TextSpans so they wrap with the line.
class _ConsentLine extends StatelessWidget {
  final UrlLauncher launcher;
  const _ConsentLine({required this.launcher});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child: LegalLinksText(
          sentence: l.landingConsent,
          termsLabel: l.landingTermsLink,
          privacyLabel: l.landingPrivacyPolicyLink,
          launcher: launcher,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: RallyColors.textSecondary,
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
