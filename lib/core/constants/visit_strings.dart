/// Centralized labels for visit cards, forms, photo viewers, and sync feedback.
class VisitStrings {
  VisitStrings._();

  // Outcomes
  static const String outcomeOrderPlaced = 'Order Placed';
  static const String outcomeFollowUp = 'Follow Up';
  static const String outcomeShopClosed = 'Shop Closed';
  static const String outcomeNoOrder = 'No Order';
  static const String outcomeDemoDone = 'Demo Done';

  // Sync statuses
  static const String syncPending = 'Pending';
  static const String syncSyncing = 'Syncing';
  static const String syncSynced = 'Synced';
  static const String syncFailed = 'Failed';

  // Photo sync statuses
  static const String photoNone = 'No photo';
  static const String photoPending = 'Photo pending';
  static const String photoUploading = 'Uploading';
  static const String photoSynced = 'Photo synced';
  static const String photoFailed = 'Upload failed';

  // Visit card labels & actions
  static const String idPrefix = 'ID: ';
  static const String noteEmpty = 'No note added.';
  static const String createdLabel = 'Created';
  static const String updatedLabel = 'Updated';
  static const String retryUpload = 'Retry upload';
  static const String reSync = 'Re-sync';
  static const String retrying = 'Retrying...';
  static const String fullScreenImageTooltip = 'Full screen image';
  static const String editVisitTooltip = 'Edit visit';
  static const String deleteVisitTooltip = 'Delete visit';

  /// Formats the failed badge label with retry attempt count.
  static String failedWithCount(int count) =>
      count > 0 ? '$syncFailed ($count)' : syncFailed;

  /// Formats the clipboard feedback message.
  static String copiedId(String id) => 'Copied ID: $id';

  /// Formats the timestamp metadata line.
  static String metaTimestamp(String label, String value) => '$label: $value';

  // Log / edit visit screen
  static const String createVisitTitle = 'Log New Visit';
  static const String editVisitTitle = 'Edit Visit';
  static const String shopNameLabel = 'Shop Name *';
  static const String shopNameHint = 'e.g. Sharma General Store';
  static const String shopNameRequired = 'Shop name is required';
  static const String visitDateLabel = 'Visit Date';
  static const String visitOutcomeLabel = 'Visit Outcome';
  static const String noteLabel = 'Note';
  static const String noteHint =
      'Order details, follow-up reminder, shop contact...';
  static const String photoSectionLabel = 'Shop Front Photo (optional)';
  static const String cameraLabel = 'Camera';
  static const String retakeLabel = 'Retake';
  static const String galleryLabel = 'Gallery';
  static const String removePhotoTooltip = 'Remove photo';
  static const String savingLabel = 'Saving...';
  static const String saveOfflineCta = 'Save Visit Offline';
  static const String updateVisitCta = 'Update Visit';
  static const String visitIdCopied = 'Visit ID copied to clipboard.';
  static const String defaultPhotoTitle = 'Shop Front Photo';
  static const String unavailablePhoto = 'Photo is unavailable on this device';

  /// Formats the last sync error line on the edit screen.
  static String lastErrorLine(String error) => 'Last error: $error';

  // Sync & CRUD feedback messages
  static const String syncCompleteTitle = 'Sync complete';
  static const String uploadedTitle = 'Uploaded';
  static const String queuedForRetryTitle = 'Queued for retry';
  static const String visitRemovedTitle = 'Visit removed';
  static const String visitSavedTitle = 'Visit saved offline';
  static const String visitUpdatedTitle = 'Visit updated';
  static const String syncedTitle = 'Synced';
  static const String retryScheduledTitle = 'Retry scheduled';
  static const String photoUnavailableTitle = 'Photo unavailable';
  static const String cameraUnavailableBody =
      'Camera is not available on this device. Try picking from gallery.';
  static const String galleryUnavailableBody =
      'Could not load image from gallery.';
  static const String syncedAndUpToDate = 'Visit and photo are now up to date.';
  static const String backoffFallback =
      'Will retry automatically with backoff.';
  static const String backoffQueued = 'Queued for exponential backoff retry.';
  static const String flakyError = 'Flaky signal: packet dropped during upload';
  static const String offlineError = 'No network signal — queued offline';
  static const String firebaseFallbackLog =
      '[FieldSync] Firebase not configured yet — running with local persistent '
      'offline queue. Run `flutterfire configure` to enable live Firestore.';

  static String syncedCountMessage(int count) =>
      '$count ${count == 1 ? 'visit' : 'visits'} synced successfully.';
  static String visitSyncedMessage(String shopName) =>
      '$shopName is now synced.';
  static String visitDeletedMessage(String shopName) =>
      '$shopName marked deleted offline and queued to sync.';
  static String visitSavedMessage(String shopName) =>
      '$shopName stored safely on device. Syncing in background.';
}
