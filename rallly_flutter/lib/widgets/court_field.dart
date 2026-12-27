import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/court_options.dart';
import '../data/tr_locations.dart' show foldTr;
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';

/// Longest court name the field accepts.
const kCourtNameMaxLength = 60;

/// Suggestions shown for an empty field.
const _emptyQueryOptions = 8;

/// City key whose users also get the [courtOptions] seed list.
const _istanbulKey = 'İstanbul, TR';

final _spaces = RegExp(r'\s+');

/// Comparison key for court names: case, Turkish diacritics and spacing
/// ignored.
String _courtKey(String s) => foldTr(s.replaceAll(_spaces, ' '));

/// [raw] trimmed with inner whitespace collapsed; when it matches one of
/// [suggestions] (see [_courtKey]) that suggestion's spelling is used. At
/// most [kCourtNameMaxLength] characters, like typed input (a prefill such
/// as an opponent's preferred court isn't limited by the field).
String normaliseCourtName(String raw,
    [Iterable<String> suggestions = const []]) {
  final text = raw.trim().replaceAll(_spaces, ' ');
  if (text.isEmpty) return '';
  final key = _courtKey(text);
  final match = suggestions.where((s) => _courtKey(s) == key).firstOrNull;
  final name = match ?? text;
  return name.characters.take(kCourtNameMaxLength).toString().trimRight();
}

final _digitRuns = RegExp(r'\d+');

/// Edit distance between [a] and [b], or `max + 1` once it must exceed
/// [max].
int _levenshtein(String a, String b, int max) {
  if ((a.length - b.length).abs() > max) return max + 1;
  var prev = List<int>.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    var rowMin = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final v = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost]
          .reduce((x, y) => x < y ? x : y);
      cur[j] = v;
      if (v < rowMin) rowMin = v;
    }
    if (rowMin > max) return max + 1;
    prev = cur;
  }
  return prev[b.length];
}

/// The suggestion [typed] is probably a misspelling of ("club sporyum" ->
/// "Club Sporium"), or null. Compared on folded keys: both at least 4
/// characters, at most 1 edit (2 when both are longer than 8), the same
/// digit runs ("Kort 1" never suggests "Kort 2"), and no exact match.
/// Smallest distance wins; ties go to the earlier suggestion.
String? closeCourtSuggestion(String typed, Iterable<String> suggestions) {
  final key = _courtKey(typed);
  if (key.length < 4) return null;
  final keys = [for (final s in suggestions) (s, _courtKey(s))];
  if (keys.any((k) => k.$2 == key)) return null;
  final digits = _digitRuns.allMatches(key).map((m) => m[0]).join(' ');
  String? best;
  var bestDistance = 3;
  for (final (s, k) in keys) {
    if (k.length < 4) continue;
    if (_digitRuns.allMatches(k).map((m) => m[0]).join(' ') != digits) {
      continue;
    }
    final allowed = (key.length <= 8 || k.length <= 8) ? 1 : 2;
    final d = _levenshtein(key, k, allowed);
    if (d <= allowed && d < bestDistance) {
      best = s;
      bestDistance = d;
    }
  }
  return best;
}

/// The suggestion list for [s]: the server's courts, plus [courtOptions]
/// when the city is İstanbul, without case/space-insensitive duplicates.
List<String> courtSuggestionList(CourtSuggestions s) {
  final seen = <String>{};
  return [
    for (final c in [
      ...s.courts,
      if (s.city == _istanbulKey) ...courtOptions,
    ])
      if (seen.add(_courtKey(c))) c.trim().replaceAll(_spaces, ' '),
  ];
}

/// Free-text court name with suggestions from the user's city
/// ([DataService.courtSuggestions]). [onChanged] gets the normalised name
/// (see [normaliseCourtName]); empty means no court.
class CourtField extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  /// Defaults to a hint and a place icon.
  final InputDecoration? decoration;
  final TextStyle? style;
  final bool enabled;

  /// Suggestion source; null = [DataService.courtSuggestions].
  @visibleForTesting
  final Future<CourtSuggestions> Function()? loadSuggestions;

  const CourtField({
    super.key,
    this.initialValue = '',
    required this.onChanged,
    this.decoration,
    this.style,
    this.enabled = true,
    this.loadSuggestions,
  });

  @override
  State<CourtField> createState() => _CourtFieldState();
}

class _CourtFieldState extends State<CourtField> {
  List<String> _suggestions = const [];
  String _text = '';

  /// "Did you mean" target for [_text]; see [_updateDidYouMean].
  String? _didYouMean;

  // The Autocomplete's own field, for adopting a "did you mean" name.
  TextEditingController? _controller;
  FocusNode? _focusNode;

  @override
  void initState() {
    super.initState();
    _text = widget.initialValue;
    _load();
  }

  Future<void> _load() async {
    final s = await (widget.loadSuggestions ?? dataService.courtSuggestions)();
    if (!mounted) return;
    setState(() => _suggestions = courtSuggestionList(s));
    // A name typed before the list arrived may now match a suggestion.
    if (_text.trim().isNotEmpty) _emit(_text);
  }

  void _emit(String text) {
    _text = text;
    _updateDidYouMean();
    widget.onChanged(normaliseCourtName(text, _suggestions));
  }

  /// Only when the options list has nothing to pick, so the prompt never
  /// competes with it.
  void _updateDidYouMean() {
    final next = _options(TextEditingValue(text: _text)).isEmpty
        ? closeCourtSuggestion(_text, _suggestions)
        : null;
    if (next != _didYouMean) setState(() => _didYouMean = next);
  }

  void _adopt(String name) {
    _controller?.value = TextEditingValue(
        text: name, selection: TextSelection.collapsed(offset: name.length));
    _focusNode?.unfocus();
    _emit(name);
  }

  Iterable<String> _options(TextEditingValue value) {
    final q = _courtKey(value.text);
    if (q.isEmpty) return _suggestions.take(_emptyQueryOptions);
    return _suggestions.where((s) => _courtKey(s).contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final didYouMean = _didYouMean;
    final field = Autocomplete<String>(
      initialValue: TextEditingValue(text: widget.initialValue),
      optionsBuilder: _options,
      optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
      onSelected: _emit,
      fieldViewBuilder: (context, controller, focusNode, _) {
        _controller = controller;
        _focusNode = focusNode;
        return TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          style: widget.style,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(kCourtNameMaxLength),
          ],
          decoration: widget.decoration ??
              InputDecoration(
                hintText: l.courtFieldHint,
                prefixIcon: const Icon(Icons.place_outlined,
                    size: 18, color: RallyColors.muted),
              ),
          onChanged: _emit,
          // Enter only closes the keyboard: it must not swap a typed name for
          // the first suggestion.
          onSubmitted: (_) => focusNode.unfocus(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) => _CourtOptions(
        options: options.toList(),
        onSelected: onSelected,
      ),
    );
    // Always a Column: swapping the tree would reset the field's state.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        if (didYouMean != null)
          _DidYouMean(
            name: didYouMean,
            enabled: widget.enabled,
            onTap: () => _adopt(didYouMean),
          ),
      ],
    );
  }
}

/// "Did you mean <name>?" under the field, the name in bold; tapping adopts
/// it.
class _DidYouMean extends StatelessWidget {
  final String name;
  final bool enabled;
  final VoidCallback onTap;
  const _DidYouMean(
      {required this.name, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Isolated, so a Latin name keeps its order inside RTL text.
    final isolated = '\u2068$name\u2069';
    final text = context.l10n.courtDidYouMean(isolated);
    final at = text.indexOf(isolated);
    const base = TextStyle(fontSize: 13, color: RallyColors.textSecondary);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: enabled ? onTap : null,
        style: TextButton.styleFrom(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: AlignmentDirectional.centerStart,
        ),
        child: Text.rich(
          at < 0
              ? TextSpan(text: text)
              : TextSpan(children: [
                  TextSpan(text: text.substring(0, at)),
                  TextSpan(
                      text: isolated,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: RallyColors.accent)),
                  TextSpan(text: text.substring(at + isolated.length)),
                ]),
          style: base,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// The suggestion list under (or above) the field: as wide as the field,
/// long names ellipsized.
class _CourtOptions extends StatelessWidget {
  final List<String> options;
  final ValueChanged<String> onSelected;
  const _CourtOptions({required this.options, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, i) {
              final option = options[i];
              return InkWell(
                onTap: () => onSelected(option),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.place_outlined,
                        size: 16, color: RallyColors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(option,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
