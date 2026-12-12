import '../models/models.dart';

/// Merges a fetched page of chat messages into what's already loaded for a
/// thread: union by id (the fetched copy wins, so an updated `is_read`
/// shows), ordered oldest → newest by (timestamp, id). Nothing loaded is ever
/// dropped, so a refresh of the latest page keeps older pages in place.
List<ChatMessage> mergeThread(
    List<ChatMessage> loaded, Iterable<ChatMessage> fetched) {
  final byId = {for (final m in loaded) m.id: m};
  for (final m in fetched) {
    byId[m.id] = m;
  }
  return byId.values.toList()..sort(compareMessages);
}

/// Applies a fetch of the latest [pageSize] messages to the loaded thread.
/// Normally a [mergeThread]. But a full page sharing no id with a non-empty
/// thread means more than a page arrived since the thread was loaded: merging
/// would leave a hole between the two that the older-page cursor (which
/// starts at the oldest loaded message) never fills, so the page replaces it.
List<ChatMessage> applyLatestPage(
    List<ChatMessage> loaded, List<ChatMessage> latestPage,
    {required int pageSize}) {
  final loadedIds = {for (final m in loaded) m.id};
  final gap = loaded.isNotEmpty &&
      latestPage.length >= pageSize &&
      !latestPage.any((m) => loadedIds.contains(m.id));
  return gap ? mergeThread(const [], latestPage) : mergeThread(loaded, latestPage);
}

/// Oldest first; id breaks a timestamp tie the same way the server query does.
int compareMessages(ChatMessage a, ChatMessage b) {
  final t = a.timestamp.compareTo(b.timestamp);
  return t != 0 ? t : a.id.compareTo(b.id);
}

/// What a merge can change that the UI shows: which messages, and whether
/// they're read. Equal signatures mean no rebuild is needed.
String threadSignature(List<ChatMessage> thread) =>
    [for (final m in thread) '${m.id}:${m.isRead}'].join('|');
