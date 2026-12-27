import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/text_direction.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/court_field.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';
import '../l10n/data_error_message.dart';
import '../data/locations.dart';
import '../main.dart' show CourtThemeProvider;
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
  String _court = '';
  // "Fark etmez" until the user says otherwise: no extra required tap, and
  // it is stored as 'any', telling it apart from rows that never asked.
  CourtType _courtType = CourtType.any;
  bool _loading = false;

  Future<Player?> _openPlayerSheet(String title, {String? excludeId}) {
    return showModalBottomSheet<Player>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PlayerPickerSheet(
        title: title,
        excludeId: excludeId,
        fetchPlayers: widget.fetchPlayers,
      ),
    );
  }

  Future<void> _pickOpponent() async {
    final p = await _openPlayerSheet(context.l10n.pickOpponentLabel,
        excludeId: _partner?.id);
    if (p == null || !mounted) return;
    setState(() {
      _opponent = p;
      if (_partner?.id == p.id) _partner = null;
    });
  }

  Future<void> _pickPartner() async {
    final p = await _openPlayerSheet(context.l10n.partnerLabel,
        excludeId: _opponent?.id);
    if (p == null || !mounted) return;
    setState(() => _partner = p);
  }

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
      _court.isNotEmpty;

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
        court: _court,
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
            _PlayerSlot(
              label: l.pickOpponentLabel,
              player: _opponent,
              onTap: _pickOpponent,
            ),

            if (!widget.isSingles) ...[
              const SizedBox(height: 24),
              _SectionLabel(l.partnerLabel),
              const SizedBox(height: 8),
              _PlayerSlot(
                label: l.partnerLabel,
                player: _partner,
                onTap: _pickPartner,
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
            CourtField(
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

/// A player slot in the form: a hint row until a player is chosen, then the
/// player's tile. Tapping either opens the picker sheet; [onClear] (optional
/// slots) shows a clear button next to "Değiştir".
class _PlayerSlot extends StatelessWidget {
  final String label;
  final Player? player;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _PlayerSlot(
      {required this.label,
      required this.player,
      required this.onTap,
      this.onClear});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = player;
    if (p == null) {
      return Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 10, 0),
              decoration: BoxDecoration(
                color: RallyColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RallyColors.border2, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 18, color: RallyColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.searchNameOrLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, color: RallyColors.muted),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down,
                      size: 22, color: RallyColors.muted),
                ],
              ),
            ),
          ));
    }
    return Semantics(
      label: label,
      child: _PlayerTile(
        player: p,
        selected: true,
        onTap: onTap,
        trailing: [
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(48, 48),
            ),
            child: Text(l.change),
          ),
          if (onClear != null)
            IconButton(
              onPressed: onClear,
              tooltip: l.clear,
              icon: const Icon(Icons.close, size: 20),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
        ],
      ),
    );
  }
}

/// Avatar, name, level and location. [selected] only changes the styling.
class _PlayerTile extends StatelessWidget {
  final Player player;
  final bool selected;
  final VoidCallback onTap;
  final List<Widget> trailing;

  const _PlayerTile({
    required this.player,
    required this.onTap,
    this.selected = false,
    this.trailing = const [],
  });

  @override
  Widget build(BuildContext context) {
    final p = player;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? RallyColors.accentLight : RallyColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? RallyColors.accent : RallyColors.border,
            width: selected ? 1.5 : 1,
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
            ...trailing,
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet body: debounced search + result list. Owns its search state,
/// so each opening starts fresh. Pops the tapped player.
class _PlayerPickerSheet extends StatefulWidget {
  final String title;
  final String? excludeId;
  final Future<PlayerPage> Function(String query)? fetchPlayers;

  const _PlayerPickerSheet(
      {required this.title, this.excludeId, this.fetchPlayers});

  @override
  State<_PlayerPickerSheet> createState() => _PlayerPickerSheetState();
}

class _PlayerPickerSheetState extends State<_PlayerPickerSheet> {
  final _ctrl = TextEditingController();
  List<Player> _players = [];
  bool _loaded = false;
  late final _search = PlayerSearch((players) {
    if (mounted) {
      setState(() {
        _players = players;
        _loaded = true;
      });
    }
  }, fetch: widget.fetchPlayers);

  @override
  void initState() {
    super.initState();
    _search.search('', immediate: true);
  }

  @override
  void dispose() {
    _search.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cp = CourtThemeProvider.of(context);
    final mq = MediaQuery.of(context);
    final keyboard = mq.viewInsets.bottom;
    final visible = _players.where((p) => p.id != widget.excludeId).toList();
    return LayoutBuilder(builder: (context, box) {
      // box.maxHeight is the screen below the status bar (useSafeArea).
      // Clamped at 0: a very short window (split screen) with a tall
      // keyboard must not give the Container a negative height.
      final height = math.max(
          0.0, math.min(box.maxHeight * 0.85, box.maxHeight - keyboard));
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: cp.bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: RallyColors.border2,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _SectionLabel(widget.title),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _ctrl,
                  onChanged: _search.search,
                  decoration: InputDecoration(
                    hintText: l.searchNameOrLocation,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? (_loaded
                        ? Center(
                            child: Text(l.noResults,
                                style: const TextStyle(
                                    fontSize: 14, color: RallyColors.muted)))
                        : const SizedBox.shrink())
                    : ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24,
                            16 + (keyboard > 0 ? 0 : mq.padding.bottom)),
                        children: [
                          for (final p in visible)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(top: 8),
                              child: _PlayerTile(
                                player: p,
                                onTap: () => Navigator.pop(context, p),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      );
    });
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
