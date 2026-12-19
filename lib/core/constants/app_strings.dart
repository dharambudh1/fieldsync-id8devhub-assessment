/// Centralized UI copy and labels for authentication, visits, and dialogs.
///
/// Keeping user-facing strings out of widgets simplifies localization,
/// prevents typos, and makes copy updates a single-file change.
class AppStrings {
  AppStrings._();

  // App identity
  static const String appName = 'FieldSync';
  static const String appTagline = 'Offline-first field visit logging';

  // Common actions & tooltips
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String logout = 'Logout';
  static const String stay = 'Stay';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String tomorrow = 'Tomorrow';
  static const String switchToLight = 'Switch to light';
  static const String switchToDark = 'Switch to dark';
  static const String copied = 'Copied';
  static const String viewFullScreen = 'View full screen';

  // Theme storage keys
  static const String themeLight = 'light';
  static const String themeDark = 'dark';

  // Network labels
  static const String networkAuto = 'Auto';
  static const String networkAutoDesc = 'Uses real device connectivity';
  static const String networkOnline = 'Online';
  static const String networkOnlineDesc = 'Simulated strong signal';
  static const String networkOffline = 'Offline';
  static const String networkOfflineDesc = 'Simulated no signal';
  static const String networkFlaky = 'Flaky';
  static const String networkFlakyDesc = 'Simulated 50% drop rate';
  static const String signalConnected = 'Signal connected';
  static const String signalOffline = 'Offline — saving locally';
  static const String signalFlaky = 'Flaky signal (50% drop)';

  // Login screen
  static const String loginBadge = 'Offline-first · Zero data loss on switch';
  static const String loginHeading = 'Select your agent profile';
  static const String loginSubtitle =
      'Log shop visits without signal. Unsynced entries stay isolated and '
      'persisted per agent even when you switch accounts.';
  static const String loginPersistenceNote =
      'Logging out clears only the active session pointer. Every agent\'s '
      'offline queue, photos, and pending deletes remain intact until synced.';

  /// Formats the pending queue badge shown on each agent card.
  static String pendingBadge(int count) => '$count pending';

  // Today's visits screen
  static const String visitsDefaultTitle = 'Visits';
  static const String firestoreLiveSubtitle = 'Firestore offline sync active';
  static const String localFallbackSubtitle = 'Local offline queue · Demo mode';
  static const String syncAllTooltip = 'Sync all pending visits';
  static const String logoutTooltip = 'Logout & switch agent';
  static const String previousDayTooltip = 'Previous day';
  static const String nextDayTooltip = 'Next day';
  static const String logVisitCta = 'Log visit';
  static const String emptyVisitsTitle = 'No visits logged for this date';
  static const String emptyVisitsBody =
      'Tap "Log visit" below to add one — even with zero signal, it saves '
      'safely on device.';
  static const String kpiTotal = 'Total';
  static const String kpiSynced = 'Synced';
  static const String kpiPending = 'Pending';
  static const String kpiFailed = 'Failed';

  /// Formats the inline sync progress counter in the network header.
  static String syncedRatio(int synced, int total) => '$synced/$total synced';

  // Dialogs
  static const String deleteDialogTitle = 'Delete visit?';
  static const String switchAgentDialogTitle = 'Switch agent?';
  static const String switchAgentNoPending =
      'Return to the agent selector? All visits remain safely persisted.';

  /// Formats the soft-delete confirmation prompt.
  static String deleteDialogBody(String shopName) =>
      'Remove "$shopName"? Even offline, this creates a syncable delete '
      'tombstone so it won\'t reappear later.';

  /// Formats the logout warning when unsynced items remain in the queue.
  static String switchAgentPendingBody(int count, String agentName) =>
      'You have $count unsynced ${count == 1 ? 'visit' : 'visits'}. Logging '
      'out will NOT lose them — they stay safely stored for $agentName.';
}
