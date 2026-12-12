import 'package:flutter/material.dart';
import '../utils/text_direction.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../config/court_options.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';
import '../l10n/data_error_message.dart';
import '../data/locations.dart';
import '../utils/player_pager.dart';
import '../utils/past_time.dart';

class DoublesOrganiseScreen extends StatefulWidget {
  final bool isSingles;

  /// Player search; null = [DataService.fetchPlayers].
  @visibleForTesting
  final Future<PlayerPage> Function(String query)? fetchPlayers;

  const DoublesOrganiseScreen(
      {super.key, required this.isSingles, this.fetchPlayers});

  @override
  State<DoublesOrganiseScreen> createState() => _DoublesOrganiseScreenState();
}

class _DoublesOrganiseScreenState extends State<DoublesOrganiseScreen> {
  Player? _opponent;
  Player? _partner;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _court;
  // "Fark etmez" until the user says otherwise: no extra required tap, and
  // it is stored as 'any', telling it apart from rows that never asked.
  CourtType _courtType = CourtType.any;
  bool _loading = false;

  // Player pickers: first page of a debounced search.
  final _searchCtrl = TextEditingController();
  List<Player> _players = [];
  late final _search = PlayerSearch((players) {
    if (mounted) setState(() => _players = players);
  }, fetch: widget.fetchPlayers);

  @override
  void initState() {
    super.initState();
    _search.search('', immediate: true);
  }

  /// Search results plus [selected] when the search leaves it out.
  List<Player> _withSelected(Player? selected) => [
        if (selected != null && !_players.any((p) => p.id == selected.id))
          selected,
        ..._players,
      ];

  static const _courts = courtOptions;

  Future<void> _pickDate() async {
    final dt = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: RallyColors.accent),
        ),
        child: child!,
      ),
    );
    if (dt != null) setState(() => _selectedDate = dt);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: RallyColors.accent),
        ),
        child: child!,
      ),
    );
    if (t != null) setState(() => _selectedTime = t);
  }

  bool get _canSubmit =>
      _opponent != null &&
      _selectedDate != null &&
      _selectedTime != null &&
      _court != null;

  Future<void> _submit() async {
    if (_loading) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final dt = combineDateAndTime(_selectedDate!, _selectedTime!);
    if (isPastDateTime(dt)) {
      messenger.showSnackBar(SnackBar(
        content: Text(l.pastTimeNotAllowed),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() => _loading = true);
    try {
      final opponent = _opponent!;
      // Doubles is sent to the opponent as a doubles request. `matches` has no
      // partner column yet, so the chosen partner isn't stored (see bugs.md).
      await dataService.sendMatchRequest(
        opponentId: opponent.id,
        proposedDate: dt,
        court: _court!,
        format: widget.isSingles ? 'singles' : 'doubles',
        courtType: _courtType,
      );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.isSingles
              ? l.matchRequestSentToName(opponent.name)
              : l.doublesInviteSent),
          backgroundColor: RallyColors.accent,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      debugPrint('DOUBLES/SINGLES REQUEST ERROR: $e');
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l.actionFailed(dataErrorMessage(l, e))),
          backgroundColor: RallyColors.accent2,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = widget.isSingles ? l.singlesMatchTitle : l.doublesMatchTitle;
    return Scaffold(
      backgroundColor: RallyColors.bg,
      appBar: AppBar(
        title: Text(title,
            style:
                const TextStyle(fontFamily: 'InstrumentSerif', fontSize: 22)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Opponent
            _SectionLabel(l.pickOpponentLabel),
            const SizedBox(height: 8),
            PlayerPickerSection(
              players: _withSelected(_opponent),
              selected: _opponent,
              searchField: TextField(
                controller: _searchCtrl,
                onChanged: _search.search,
                decoration: InputDecoration(
                  hintText: l.searchNameOrLocation,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              onSelect: (p) {
                FocusScope.of(context).unfocus();
                // The partner list shares these results; don't leave it
                // filtered by the opponent's name.
                if (_searchCtrl.text.isNotEmpty) {
                  _searchCtrl.clear();
                  _search.search('', immediate: true);
                }
                setState(() {
                  _opponent = p;
                  if (_partner?.id == p.id) _partner = null;
                });
              },
              onClear: () {
                _searchCtrl.clear();
                _search.search('', immediate: true);
                setState(() => _opponent = null);
              },
            ),

            if (!widget.isSingles) ...[
              const SizedBox(height: 24),
              _SectionLabel(l.partnerLabel),
              const SizedBox(height: 8),
              PlayerPickerSection(
                players: _withSelected(_partner)
                    .where((p) => p.id != _opponent?.id)
                    .toList(),
                selected: _partner,
                onSelect: (p) {
                  FocusScope.of(context).unfocus();
                  setState(() => _partner = p);
                },
                onClear: () => setState(() => _partner = null),
              ),
            ],

            const SizedBox(height: 24),
            _SectionLabel(l.openLobbyDateTime),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.calendar_today_outlined,
                    label: _selectedDate == null
                        ? l.pickDate
                        : DateFormat('EEE, MMM d', context.localeName)
                            .format(_selectedDate!),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.access_time_outlined,
                    label: _selectedTime == null
                        ? l.pickTime
                        : _selectedTime!.format(context),
                    onTap: _pickTime,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 120.ms),

            const SizedBox(height: 24),
            _SectionLabel(l.openLobbyCourt),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _court,
              isExpanded: true,
              hint: Text(l.pickCourtHint, overflow: TextOverflow.ellipsis),
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: RallyColors.muted),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.place_outlined,
                    size: 18, color: RallyColors.muted),
              ),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: RallyColors.textPrimary),
              borderRadius: BorderRadius.circular(14),
              items: [
                for (final c in _courts)
                  DropdownMenuItem(
                    value: c,
                    child: Text(c, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (c) => setState(() => _court = c),
            ).animate().fadeIn(delay: 160.ms),

            const SizedBox(height: 24),
            _SectionLabel(l.courtTypeLabel),
            const SizedBox(height: 10),
            SegmentedButton<CourtType>(
              expandedInsets: EdgeInsets.zero,
              showSelectedIcon: false,
              segments: [
                for (final t in CourtType.values)
                  ButtonSegment(
                    value: t,
                    label:
                        Text(courtTypeLabel(l, t), textAlign: TextAlign.center),
                  ),
              ],
              selected: {_courtType},
              onSelectionChanged: (s) => setState(() => _courtType = s.first),
              style: SegmentedButton.styleFrom(
                backgroundColor: RallyColors.white,
                foregroundColor: RallyColors.textPrimary,
                selectedBackgroundColor: RallyColors.accent,
                selectedForegroundColor: Colors.white,
                side: const BorderSide(color: RallyColors.border2, width: 1.5),
                textStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ).animate().fadeIn(delay: 180.ms),

            const SizedBox(height: 32),
            RallyButton(
              label: widget.isSingles
                  ? l.sendMatchRequestButton
                  : l.sendInviteButton,
              onPressed: _canSubmit ? _submit : null,
              loading: _loading,
            ).animate().fadeIn(delay: 220.ms),
          ],
        ),
      ),
    );
  }
}

/// Player picker: [players] (with an optional [searchField] above) until one is
/// chosen, then only the chosen player's card with a "Değiştir" button.
@visibleForTesting
class PlayerPickerSection extends StatelessWidget {
  final List<Player> players;
  final Player? selected;
  final ValueChanged<Player> onSelect;
  final VoidCallback onClear;
  final Widget? searchField;

  const PlayerPickerSection({
    super.key,
    required this.players,
    required this.selected,
    required this.onSelect,
    required this.onClear,
    this.searchField,
  });

  @override
  Widget build(BuildContext context) {
    final sel = selected;
    return AnimatedSize(
      duration: 200.ms,
      curve: Curves.easeOut,
      alignment: AlignmentDirectional.topStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sel != null
            ? [_tile(context, sel, true, onClear)]
            : [
                if (searchField != null) searchField!,
                for (final p in players)
                  _tile(context, p, false, () => onSelect(p)),
              ],
      ),
    );
  }

  Widget _tile(
      BuildContext context, Player p, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 160.ms,
        margin: const EdgeInsetsDirectional.only(top: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? RallyColors.accentLight : RallyColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? RallyColors.accent : RallyColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            PlayerAvatar(
              initials: p.initials,
              gradientStart: p.avatarGradientStart,
              gradientEnd: p.avatarGradientEnd,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      textDirection: textDirectionOf(p.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(
                      '${skillLevelLabel(context.l10n, p.skillLabel)} · ${displayLocation(p.location, context.languageCode)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: RallyColors.muted)),
                ],
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check_circle,
                  color: RallyColors.accent, size: 22),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(48, 48),
                ),
                child: Text(context.l10n.change),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: RallyColors.muted,
            letterSpacing: 0.8),
      );
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: RallyColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: RallyColors.border2, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: RallyColors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
