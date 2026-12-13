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
import 'block_user.dart';
import 'shared_widgets.dart';

/// Report UI (Play UGC policy, ADR-020). Every entry point is hidden while
/// [kReportsTable] is false. The service calls default to [dataService];
/// tests pass their own.

typedef ReportAction = Future<void> Function(
  String userId,
  String reason, {
  String? details,
  String? messageId,
  String? messageText,
  String? lobbyId,
});

/// Whether [player] can be reported: a registered player who isn't me.
bool canReportPlayer(Player player, {bool enabled = kReportsTable}) =>
    enabled && isUuid(player.id) && player.id != dataService.currentUserId;

/// Localized label of a [kReportReasons] value.
String reportReasonLabel(AppLocalizations l, String reason) => switch (reason) {
      'harassment' => l.reportReasonHarassment,
      'hate' => l.reportReasonHate,
      'sexual' => l.reportReasonSexual,
      'spam' => l.reportReasonSpam,
      'fake_profile' => l.reportReasonFakeProfile,
      _ => l.reportReasonOther,
    };

/// Opens the report sheet for [player]. [messageId] / [messageText] report a
/// chat message they sent me, [lobbyId] a lobby they created. After a sent
/// report: a floating "Thanks" and, when blocks are on and I haven't blocked
/// them yet, "Also block {name}?".
Future<void> showReportSheet(
  BuildContext context,
  Player player, {
  String? messageId,
  String? messageText,
  String? lobbyId,
  ReportAction? report,
  bool blocksEnabled = kBlocksTable,
  bool Function(String userId)? isBlocked,
  UserAction? block,
}) async {
  final cp = CourtThemeProvider.of(context);
  final sent = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints:
        BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
    builder: (sheetContext) => Container(
      decoration: BoxDecoration(color: cp.bg, borderRadius: RR.sheetTop),
      padding: EdgeInsetsDirectional.fromSTEB(
        Spacing.xl,
        Spacing.md,
        Spacing.xl,
        MediaQuery.of(sheetContext).viewInsets.bottom +
            MediaQuery.of(sheetContext).padding.bottom +
            Spacing.xl,
      ),
      child: ReportSheet(
        player: player,
        messageId: messageId,
        messageText: messageText,
        lobbyId: lobbyId,
        report: report,
      ),
    ),
  );
  if (sent != true || !context.mounted) return;
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(
    content: Text(l.reportSentToast),
    behavior: SnackBarBehavior.floating,
  ));

  if (!canBlockPlayer(player, enabled: blocksEnabled) ||
      (isBlocked ?? dataService.isBlockedByMe)(player.id)) {
    return;
  }
  final name = player.name;
  if (!await confirmBlockUser(context, name,
      title: l.reportAlsoBlockTitle(name))) {
    return;
  }
  try {
    await (block ?? dataService.blockUser)(player.id);
  } catch (e) {
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l.actionFailed(dataErrorMessage(l, e))),
      backgroundColor: RallyColors.accent2,
      behavior: SnackBarBehavior.floating,
    ));
    return;
  }
  // Replaces the "Thanks" still on screen instead of queueing behind it.
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(l.blockedToast(name)),
    behavior: SnackBarBehavior.floating,
  ));
}

/// Content of the report sheet: reason chips, optional details, Send.
/// Pops `true` once the report went through.
class ReportSheet extends StatefulWidget {
  final Player player;
  final String? messageId;
  final String? messageText;
  final String? lobbyId;
  final ReportAction? report;

  const ReportSheet({
    super.key,
    required this.player,
    this.messageId,
    this.messageText,
    this.lobbyId,
    this.report,
  });

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _details = TextEditingController();
  String? _reason;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null) return;
    final l = context.l10n;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await (widget.report ?? dataService.reportUser)(
        widget.player.id,
        reason,
        details: _details.text,
        messageId: widget.messageId,
        messageText: widget.messageText,
        lobbyId: widget.lobbyId,
      );
    } catch (e) {
      debugPrint('REPORT ERROR: $e');
      if (mounted) {
        setState(() {
          _sending = false;
          _error = dataErrorMessage(l, e);
        });
      }
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    final l = context.l10n;
    final quoted = widget.messageText?.trim() ?? '';
    // No dismissing mid-send: the report would still go through, but the
    // thanks toast and the "Also block" offer would be lost.
    return PopScope(
      canPop: !_sending,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: cp.muted2, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.messageId != null
                  ? l.reportMessage
                  : l.reportSheetTitle(widget.player.name),
              style: RallyType.displaySM.copyWith(color: cp.text),
            ),
            const SizedBox(height: 4),
            Text(l.reportSheetSub,
                style: RallyType.bodySM.copyWith(color: cp.text2)),
            if (quoted.isNotEmpty) ...[
              const SizedBox(height: Spacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Spacing.md),
                decoration: BoxDecoration(
                  color: cp.surface,
                  borderRadius: BorderRadius.circular(RallyRadius.md),
                  border: Border.all(color: cp.border),
                ),
                child: Text(quoted,
                    textDirection: textDirectionOf(quoted),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: RallyType.bodySM.copyWith(color: cp.text)),
              ),
            ],
            const SizedBox(height: Spacing.lg),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                for (final r in kReportReasons)
                  ChoiceChip(
                    label: Text(reportReasonLabel(l, r)),
                    selected: _reason == r,
                    onSelected: _sending
                        ? null
                        : (on) => setState(() => _reason = on ? r : null),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            TextField(
              controller: _details,
              enabled: !_sending,
              maxLength: kReportDetailsMaxLength,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: RallyType.body.copyWith(color: cp.text),
              decoration: InputDecoration(
                hintText: l.reportDetailsHint,
                hintStyle: RallyType.body.copyWith(color: cp.muted),
                filled: true,
                fillColor: cp.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RallyRadius.md),
                  borderSide: BorderSide(color: cp.border2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RallyRadius.md),
                  borderSide: BorderSide(color: cp.border2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RallyRadius.md),
                  borderSide: BorderSide(color: cp.accent),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: Spacing.sm),
              Text(_error!,
                  style: RallyType.bodySM.copyWith(color: RallyColors.accent2)),
            ],
            const SizedBox(height: Spacing.md),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: RallyButton(
                label: l.reportSend,
                loading: _sending,
                onPressed: _reason == null || _sending ? null : _send,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Report" text button (lobby invite screen). Renders nothing for my own
/// lobby/profile, guests, or while [enabled] is false.
class ReportUserButton extends StatelessWidget {
  final Player player;
  final String? lobbyId;
  final bool enabled;
  final ReportAction? report;

  const ReportUserButton({
    super.key,
    required this.player,
    this.lobbyId,
    this.enabled = kReportsTable,
    this.report,
  });

  @override
  Widget build(BuildContext context) {
    if (!canReportPlayer(player, enabled: enabled)) {
      return const SizedBox.shrink();
    }
    final cp = CourtThemeProvider.of(context);
    return TextButton.icon(
      onPressed: () =>
          showReportSheet(context, player, lobbyId: lobbyId, report: report),
      icon: const Icon(Icons.flag_outlined, size: 18),
      label: Text(context.l10n.reportUser),
      style: TextButton.styleFrom(
        foregroundColor: cp.muted,
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }
}
