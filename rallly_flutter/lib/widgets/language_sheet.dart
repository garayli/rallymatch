import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../l10n/l10n.dart';
import '../main.dart' show CourtThemeProvider, localeNotifier;

/// Label for a language choice: "System language" for null, else the
/// language's own name (its `languageName` ARB entry).
String languageLabel(AppLocalizations l, Locale? locale) =>
    locale == null ? l.languageSystem : lookupAppLocalizations(locale).languageName;

/// Bottom sheet: System language + every supported locale. Adding a language
/// only needs its ARB file. Styled like the court-theme picker.
void showLanguageSheet(BuildContext context) {
  final cp = CourtThemeProvider.of(context);
  final l = context.l10n;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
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
          for (final locale in <Locale?>[null, ...AppLocalizations.supportedLocales])
            Builder(builder: (_) {
              final isActive =
                  localeNotifier.value?.languageCode == locale?.languageCode;
              return GestureDetector(
                onTap: () {
                  localeNotifier.value = locale;
                  Navigator.pop(sheetContext);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: Spacing.sm),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cp.surface,
                    borderRadius: BorderRadius.circular(RallyRadius.lg),
                    border: Border.all(
                      color: isActive ? cp.accent : cp.border,
                      width: isActive ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(locale == null ? Icons.phone_iphone : Icons.translate,
                          color: cp.muted, size: 20),
                      const SizedBox(width: 12),
                      Text(languageLabel(l, locale),
                          style: RallyType.titleMD.copyWith(color: cp.text)),
                      const Spacer(),
                      if (isActive)
                        Icon(Icons.check_circle, color: cp.accent, size: 20),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    ),
  );
}
