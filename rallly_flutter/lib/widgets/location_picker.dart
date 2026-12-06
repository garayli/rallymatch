import 'package:flutter/material.dart';
import '../data/locations.dart';
import '../data/tr_locations.dart';
import '../data/world_countries.dart';
import '../l10n/l10n.dart';
import '../main.dart' show CourtThemeProvider;

/// Country, then for Türkiye province (il) + district (ilçe), for any other
/// country (or KKTC) a city. Each field opens a searchable bottom-sheet list.
/// Reports the stored string ("<İlçe>, <İl>" / "<City>, <ISO2>" /
/// "<Şehir>, KKTC") via [onChanged], or null while no district/city is
/// chosen. An unparsable [initialValue] (legacy free text) starts on Türkiye,
/// [defaultProvince], no district.
class LocationPicker extends StatefulWidget {
  final String? initialValue;
  final ValueChanged<String?> onChanged;

  const LocationPicker({super.key, this.initialValue, required this.onChanged});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  String _country = turkeyCode;
  String _il = defaultProvince;
  String? _ilce;
  String? _city;
  bool _loadingCities = false;

  @override
  void initState() {
    super.initState();
    switch (parseLocation(widget.initialValue)) {
      case TrLocation(:final il, :final ilce):
        _il = il;
        _ilce = ilce;
      case AbroadLocation(:final country, :final city):
        _country = country;
        _city = city;
        _prefetchCities();
      case null:
        break;
    }
  }

  // Warms the city list so the City sheet opens without a wait. A failure is
  // retried (and surfaces) when the sheet is opened.
  void _prefetchCities() => loadWorldCities().ignore();

  // Search matches the country's name in every UI language and its code.
  static String _countrySearchText(String code) => [
        for (final names in countryNames.values) names[code] ?? '',
        code,
        if (code == kktcCode) 'Kuzey Kıbrıs',
      ].join(' ');

  Future<void> _pickCountry() async {
    final lang = context.languageCode;
    final ordered = countryNames[lang] ?? countryNames['en'] ?? const {};
    // Türkiye first, the rest alphabetical in the UI language.
    final byLabel = {
      for (final code in [turkeyCode, ...ordered.keys.where((c) => c != turkeyCode)])
        countryName(code, lang): code,
    };
    final picked = await _showSearchSheet(context, context.l10n.locationCountry,
        byLabel.keys.toList(), countryName(_country, lang),
        searchText: (label) => _countrySearchText(byLabel[label] ?? label));
    if (!mounted) return;
    final code = byLabel[picked];
    if (code == null || code == _country) return;
    setState(() {
      _country = code;
      _il = defaultProvince;
      _ilce = null;
      _city = null;
    });
    if (code != turkeyCode) _prefetchCities();
    widget.onChanged(null);
  }

  Future<void> _pickIl() async {
    final picked = await _showSearchSheet(
        context, context.l10n.locationProvince, trLocations.keys.toList(), _il);
    if (!mounted) return;
    if (picked == null || picked == _il) return;
    setState(() {
      _il = picked;
      _ilce = null;
    });
    widget.onChanged(null);
  }

  Future<void> _pickIlce() async {
    final picked = await _showSearchSheet(context, context.l10n.locationDistrict,
        trLocations[_il] ?? const [], _ilce,
        emptyHint: context.l10n.locationNoResultsHint);
    if (!mounted) return;
    if (picked == null || picked == _ilce) return;
    setState(() => _ilce = picked);
    widget.onChanged(formatTrLocation(_il, picked));
  }

  Future<void> _pickCity() async {
    if (_loadingCities) return; // a second tap while the list loads
    final country = _country;
    final List<WorldCity> cities;
    _loadingCities = true;
    try {
      cities = await citiesOf(country);
    } catch (e) {
      debugPrint('City list failed to load: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.errorUnknown),
          behavior: SnackBarBehavior.floating,
        ));
      }
      return;
    } finally {
      _loadingCities = false;
    }
    if (!mounted || country != _country) return;
    final byName = {for (final c in cities) c.name: c};
    final picked = await _showSearchSheet(context, context.l10n.locationCity,
        byName.keys.toList(), _city,
        emptyHint: context.l10n.locationCityNoResultsHint,
        searchText: (name) => switch (byName[name]) {
              final c? => [c.name, c.asciiName, ...c.aliases].join(' '),
              null => name,
            },
        // "München" finds Munich: show which spelling matched.
        subtitle: (name, query) {
          final c = byName[name];
          if (c == null ||
              foldTr(c.name).contains(query) ||
              foldTr(c.asciiName).contains(query)) {
            return null;
          }
          // Prefer a spelling that starts with the query.
          return c.aliases.where((a) => foldTr(a).startsWith(query)).firstOrNull ??
              c.aliases.where((a) => foldTr(a).contains(query)).firstOrNull;
        });
    if (!mounted || country != _country) return;
    if (picked == null || picked == _city) return;
    setState(() => _city = picked);
    widget.onChanged(formatAbroadLocation(country, picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        _PickerField(
          label: l.locationCountry,
          value: countryName(_country, context.languageCode),
          icon: Icons.public,
          onTap: _pickCountry,
        ),
        const SizedBox(height: 12),
        if (_country == turkeyCode) ...[
          _PickerField(
            label: l.locationProvince,
            value: _il,
            icon: Icons.location_city_outlined,
            onTap: _pickIl,
          ),
          const SizedBox(height: 12),
          _PickerField(
            label: l.locationDistrict,
            value: _ilce,
            icon: Icons.location_on_outlined,
            onTap: _pickIlce,
          ),
        ] else
          _PickerField(
            label: l.locationCity,
            value: _city,
            icon: Icons.location_on_outlined,
            onTap: _pickCity,
          ),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          hintText: context.l10n.locationSelect,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          prefixIcon: Icon(icon, size: 18),
          suffixIcon: Icon(Icons.expand_more, color: cp.muted),
        ),
        child: Text(value ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}

/// [searchText] gives the text a query is matched against (default: the
/// option itself), case- and Turkish-diacritic-insensitive.
Future<String?> _showSearchSheet(BuildContext context, String title,
    List<String> options, String? current,
    {String? emptyHint,
    String Function(String option)? searchText,
    String? Function(String option, String foldedQuery)? subtitle}) {
  final cp = CourtThemeProvider.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: cp.bg,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) =>
        _SearchSheet(
            title: title,
            options: options,
            current: current,
            emptyHint: emptyHint,
            searchText: searchText,
            subtitle: subtitle),
  );
}

class _SearchSheet extends StatefulWidget {
  final String title;
  final List<String> options;
  final String? current;
  final String? emptyHint;
  final String Function(String option)? searchText;
  // Optional second line for an option, given the folded query (non-empty).
  final String? Function(String option, String foldedQuery)? subtitle;

  const _SearchSheet({
    required this.title,
    required this.options,
    required this.current,
    this.emptyHint,
    this.searchText,
    this.subtitle,
  });

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  String _query = '';
  // Folded search text per option, computed once (city lists are long).
  late final List<String> _keys = [
    for (final o in widget.options) foldTr(widget.searchText?.call(o) ?? o),
  ];

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    final q = foldTr(_query);
    final items = q.isEmpty
        ? widget.options
        : [
            for (var i = 0; i < widget.options.length; i++)
              if (_keys[i].contains(q)) widget.options[i],
          ];
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Text(widget.title,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: cp.text)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.l10n.locationSearchHint,
                    prefixIcon: const Icon(Icons.search, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(context.l10n.noResults,
                                  style: TextStyle(color: cp.muted)),
                              if (widget.emptyHint case final hint?) ...[
                                const SizedBox(height: 6),
                                Text(hint,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: cp.muted, fontSize: 13)),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final o = items[i];
                          final sub =
                              q.isEmpty ? null : widget.subtitle?.call(o, q);
                          return ListTile(
                            title: Text(o, style: TextStyle(color: cp.text)),
                            subtitle: sub == null
                                ? null
                                : Text(sub,
                                    style: TextStyle(
                                        color: cp.muted, fontSize: 12)),
                            trailing: o == widget.current
                                ? Icon(Icons.check, color: cp.accent)
                                : null,
                            onTap: () => Navigator.pop(context, o),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
