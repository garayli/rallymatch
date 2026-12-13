import 'package:flutter/material.dart';
import '../l10n/data_error_message.dart';
import '../l10n/l10n.dart';
import '../main.dart' show CourtThemeProvider;
import '../models/models.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../utils/text_direction.dart';
import '../utils/uuid.dart';
import 'report_user.dart';
import 'shared_widgets.dart';

/// Block / unblock UI (Play UGC policy, ADR-019). Every entry point is
/// hidden while [kBlocksTable] is false. The service calls default to
/// [dataService]; tests pass their own.

typedef UserAction = Future<void> Function(String userId);

/// Whether [player] can be blocked: a registered player who isn't me.
bool canBlockPlayer(Player player, {bool enabled = kBlocksTable}) =>
    enabled && isUuid(player.id) && player.id != dataService.currentUserId;

/// "Block {name}?" (or [title]) with what a block does. True when confirmed.
Future<bool> confirmBlockUser(BuildContext context, String name,
    {String? title}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title ?? l.blockConfirmTitle(name)),
      content: Text(l.blockConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l.blockUser,
              style: const TextStyle(color: RallyColors.accent2)),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// ⋮ menu with "Report" (opens the report sheet, ADR-020) and "Block"
/// (after a confirm dialog) or "Unblock". [enabled] gates the block entry,
/// [reportsEnabled] the report entry; renders nothing for my own profile,
/// guests, or while both are false.
class BlockMenuButton extends StatefulWidget {
  final Player player;
  final Color? iconColor;
  final bool enabled;
  final bool reportsEnabled;
  final bool Function(String userId)? isBlocked;
  final UserAction? block;
  final UserAction? unblock;
  final ReportAction? report;

  const BlockMenuButton({
    super.key,
    required this.player,
    this.iconColor,
    this.enabled = kBlocksTable,
    this.reportsEnabled = kReportsTable,
    this.isBlocked,
    this.block,
    this.unblock,
    this.report,
  });

  @override
  State<BlockMenuButton> createState() => _BlockMenuButtonState();
}

enum _BlockAction { report, block, unblock }

class _BlockMenuButtonState extends State<BlockMenuButton> {
  bool get _blocked =>
      (widget.isBlocked ?? dataService.isBlockedByMe)(widget.player.id);

  Future<void> _onSelected(_BlockAction action) async {
    if (action == _BlockAction.report) {
      await showReportSheet(
        context,
        widget.player,
        report: widget.report,
        blocksEnabled: widget.enabled,
        isBlocked: widget.isBlocked,
        block: widget.block,
      );
      if (mounted) setState(() {});
      return;
    }
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = widget.player.name;
    if (action == _BlockAction.block &&
        !await confirmBlockUser(context, name)) {
      return;
    }
    try {
      if (action == _BlockAction.block) {
        await (widget.block ?? dataService.blockUser)(widget.player.id);
      } else {
        await (widget.unblock ?? dataService.unblockUser)(widget.player.id);
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(l.actionFailed(dataErrorMessage(l, e))),
        backgroundColor: RallyColors.accent2,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: Text(action == _BlockAction.block
          ? l.blockedToast(name)
          : l.unblockedToast(name)),
      behavior: SnackBarBehavior.floating,
    ));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final canBlock = canBlockPlayer(widget.player, enabled: widget.enabled);
    final canReport =
        canReportPlayer(widget.player, enabled: widget.reportsEnabled);
    if (!canBlock && !canReport) return const SizedBox.shrink();
    final l = context.l10n;
    final blocked = canBlock && _blocked;
    return PopupMenuButton<_BlockAction>(
      icon: Icon(Icons.more_vert, color: widget.iconColor),
      onSelected: _onSelected,
      itemBuilder: (_) => [
        if (canReport)
          PopupMenuItem(
            value: _BlockAction.report,
            child: Row(
              children: [
                const Icon(Icons.flag_outlined, size: 20),
                const SizedBox(width: Spacing.md),
                Flexible(child: Text(l.reportUser)),
              ],
            ),
          ),
        if (canBlock)
          PopupMenuItem(
            value: blocked ? _BlockAction.unblock : _BlockAction.block,
            child: Row(
              children: [
                Icon(blocked ? Icons.lock_open_outlined : Icons.block,
                    size: 20,
                    color: blocked ? null : RallyColors.accent2),
                const SizedBox(width: Spacing.md),
                Flexible(
                  child: Text(blocked ? l.unblockUser : l.blockUser,
                      style: TextStyle(
                          color: blocked ? null : RallyColors.accent2)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Replaces the chat input once I blocked [name]: "You blocked X · Unblock".
class BlockedChatBar extends StatefulWidget {
  final String name;
  final Future<void> Function() onUnblock;

  const BlockedChatBar({super.key, required this.name, required this.onUnblock});

  @override
  State<BlockedChatBar> createState() => _BlockedChatBarState();
}

class _BlockedChatBarState extends State<BlockedChatBar> {
  bool _busy = false;

  Future<void> _unblock() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await widget.onUnblock();
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(l.actionFailed(dataErrorMessage(l, e))),
        backgroundColor: RallyColors.accent2,
        behavior: SnackBarBehavior.floating,
      ));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    final l = context.l10n;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        Spacing.lg, Spacing.sm, Spacing.sm,
        MediaQuery.of(context).padding.bottom + Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: cp.surface,
        border: Border(top: BorderSide(color: cp.border)),
      ),
      child: Row(
        children: [
          Icon(Icons.block, size: 18, color: cp.muted),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(l.blockedChatBar(widget.name),
                style: RallyType.bodySM.copyWith(color: cp.text2)),
          ),
          TextButton(
            onPressed: _busy ? null : _unblock,
            child: Text(l.unblockUser),
          ),
        ],
      ),
    );
  }
}

/// Profile → Privacy → "Blocked users": a bottom sheet styled like the
/// language picker.
void showBlockedUsersSheet(BuildContext context) {
  final cp = CourtThemeProvider.of(context);
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85),
    builder: (sheetContext) => Container(
      decoration: BoxDecoration(color: cp.bg, borderRadius: RR.sheetTop),
      padding: EdgeInsets.fromLTRB(
          24, 12, 24, MediaQuery.of(sheetContext).padding.bottom + 24),
      child: const BlockedUsersList(),
    ),
  );
}

/// Content of the blocked-users sheet: loading, error with retry, empty
/// state, or one row per blocked player with an Unblock button.
class BlockedUsersList extends StatefulWidget {
  final Future<List<Player>> Function()? load;
  final UserAction? unblock;

  const BlockedUsersList({super.key, this.load, this.unblock});

  @override
  State<BlockedUsersList> createState() => _BlockedUsersListState();
}

class _BlockedUsersListState extends State<BlockedUsersList> {
  List<Player>? _players;
  bool _loadFailed = false;
  String? _actionError;
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadFailed = false;
      _players = null;
    });
    try {
      final players = await (widget.load ?? dataService.getBlockedUsers)();
      if (mounted) setState(() => _players = players);
    } catch (e) {
      debugPrint('BLOCKED USERS LOAD ERROR: $e');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _unblock(Player p) async {
    final l = context.l10n;
    setState(() {
      _busy.add(p.id);
      _actionError = null;
    });
    try {
      await (widget.unblock ?? dataService.unblockUser)(p.id);
      if (!mounted) return;
      setState(() => _players = [...?_players]..removeWhere((x) => x.id == p.id));
    } catch (e) {
      if (mounted) setState(() => _actionError = dataErrorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy.remove(p.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    final l = context.l10n;
    final players = _players;
    final Widget content;
    if (_loadFailed) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        child: Column(
          children: [
            Text(l.errorUnknown,
                textAlign: TextAlign.center,
                style: RallyType.bodySM.copyWith(color: cp.text2)),
            const SizedBox(height: Spacing.sm),
            TextButton(onPressed: _load, child: Text(l.tryAgain)),
          ],
        ),
      );
    } else if (players == null) {
      content = const Padding(
        padding: EdgeInsets.symmetric(vertical: Spacing.xl),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    } else if (players.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
        child: Center(
          child: Text(l.blockedUsersEmpty,
              textAlign: TextAlign.center,
              style: RallyType.body.copyWith(color: cp.muted)),
        ),
      );
    } else {
      content = Flexible(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final p in players)
                Container(
                  margin: const EdgeInsets.only(bottom: Spacing.sm),
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 8),
                  decoration: BoxDecoration(
                    color: cp.surface,
                    borderRadius: BorderRadius.circular(RallyRadius.lg),
                    border: Border.all(color: cp.border),
                  ),
                  child: Row(
                    children: [
                      PlayerAvatar(
                        initials: p.initials,
                        gradientStart: p.avatarGradientStart,
                        gradientEnd: p.avatarGradientEnd,
                        size: 36,
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Text(p.name,
                            textDirection: textDirectionOf(p.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RallyType.titleMD.copyWith(color: cp.text)),
                      ),
                      TextButton(
                        onPressed:
                            _busy.contains(p.id) ? null : () => _unblock(p),
                        child: Text(l.unblockUser),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Column(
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
        Text(l.blockedUsersTitle,
            style: RallyType.displaySM.copyWith(color: cp.text)),
        const SizedBox(height: 4),
        Text(l.blockedUsersSub,
            style: RallyType.bodySM.copyWith(color: cp.text2)),
        const SizedBox(height: 20),
        if (_actionError != null) ...[
          Text(_actionError!,
              style: RallyType.bodySM.copyWith(color: RallyColors.accent2)),
          const SizedBox(height: Spacing.sm),
        ],
        content,
      ],
    );
  }
}
