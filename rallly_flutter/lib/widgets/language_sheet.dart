import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../l10n/l10n.dart';
import '../main.dart' show CourtThemeProvider, localeNotifier;

/// Bottom sheet: every supported locale by its own name (`languageName` ARB
/// entry), the current one checked. Adding a language only needs its ARB
/// file. Styled like the court-theme picker.
void showLanguageSheet(BuildContext context) {
  final cp = CourtThemeProvider.of(context);
  final l = context.l10n;
  // The resolved locale, so the device language is checked while nothing
  // is saved yet.
  final current = Localizations.localeOf(context).languageCode;
  // Sorted by name: Latin-script languages alphabetically, then the others.
  final languages = [
    for (final locale in AppLocalizations.supportedLocales)
      (locale: locale, name: lookupAppLocalizations(locale).languageName),
  ]..sort((a, b) => a.name.compareTo(b.name));
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85),
    builder: (sheetContext) => Container(
      decoration: BoxDecoration(color: cp.bg, borderRadius: RR.sheetTop),
      padding: EdgeInsets.fromLTRB(
          24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: cp.muted2, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(l.languageTitle,
              style: RallyType.displaySM.copyWith(color: cp.text)),
          const SizedBox(height: 4),
          Text(l.languageSubtitle,
              style: RallyType.bodySM.copyWith(color: cp.text2)),
          const SizedBox(height: 20),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final (:locale, :name) in languages)
                    Builder(builder: (_) {
                      final isActive = current == locale.languageCode;
                      return GestureDetector(
                        onTap: () {
                          localeNotifier.value = locale;
                          Navigator.pop(sheetContext);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: Spacing.sm),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: cp.surface,
                            borderRadius:
                                BorderRadius.circular(RallyRadius.lg),
                            border: Border.all(
                              color: isActive ? cp.accent : cp.border,
                              width: isActive ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                // Own locale: picks the right CJK glyphs.
                                child: Text(name,
                                    locale: locale,
                                    style: RallyType.titleMD
                                        .copyWith(color: cp.text)),
                              ),
                              if (isActive)
                                Icon(Icons.check_circle,
                                    color: cp.accent, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
