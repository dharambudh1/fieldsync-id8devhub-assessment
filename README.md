# FieldSync — Works Without Signal

An **offline-first Flutter field visit logging app** built with **Clean Architecture**, **GetX**, **Cloud Firestore offline persistence**, **two-way Last-Write-Wins (LWW) conflict resolution**, and **exponential backoff retry**.

---

## 1. Videos

<p align="center">
  <a href="assets/demo/fieldsync_demo.mp4">
    <img src="assets/demo/fieldsync_demo.gif" width="760" alt="FieldSync live end-to-end demo — click to open full HD MP4" />
  </a>
  <br />
  <sub><strong>Click preview to open full HD MP4:</strong> <a href="assets/demo/fieldsync_demo.mp4">fieldsync_demo.mp4</a> (2m 46s, 2.9 MB — <code>1920×1248</code>, H.264)</sub>
</p>

> Covers: empty Cloud Firestore → Agent 1 login (`1111`) → offline 2-photo visit → **Failed** with backoff retry → **Online** → **Synced** → Firestore document & JPEG `Blob` subcollection (`photo_0`, `photo_1`) → **Edit** (`20 cases` → `30 cases`) → **Delete** (`isDeleted: true` tombstone).

---

## 2. Phone Screenshots

### Android (`emulator-5554`)

| 1. Agent Selection | 2. Dashboard (Top) | 3. Dashboard (Bottom) | 4. New Visit | 5. Edit Visit | 6. Image Preview |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/android/01_agent_selection.png" width="128" alt="Android Agent Selection" /> | <img src="assets/screenshots/android/02_dashboard_top.png" width="128" alt="Android Dashboard Top" /> | <img src="assets/screenshots/android/03_dashboard_bottom.png" width="128" alt="Android Dashboard Bottom" /> | <img src="assets/screenshots/android/04_new_visit.png" width="128" alt="Android New Visit" /> | <img src="assets/screenshots/android/05_edit_visit.png" width="128" alt="Android Edit Visit" /> | <img src="assets/screenshots/android/06_image_preview.png" width="128" alt="Android Image Preview" /> |

### iOS (`iPhone 18 Pro`)

| 1. Agent Selection | 2. Dashboard (Top) | 3. Dashboard (Bottom) | 4. New Visit | 5. Edit Visit | 6. Image Preview |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/ios/01_agent_selection.png" width="128" alt="iOS Agent Selection" /> | <img src="assets/screenshots/ios/02_dashboard_top.png" width="128" alt="iOS Dashboard Top" /> | <img src="assets/screenshots/ios/03_dashboard_bottom.png" width="128" alt="iOS Dashboard Bottom" /> | <img src="assets/screenshots/ios/04_new_visit.png" width="128" alt="iOS New Visit" /> | <img src="assets/screenshots/ios/05_edit_visit.png" width="128" alt="iOS Edit Visit" /> | <img src="assets/screenshots/ios/06_image_preview.png" width="128" alt="iOS Image Preview" /> |

> **Note:** Android screenshot shows live Cloud Firestore connected (`Firestore offline sync active`); iOS screenshot shows graceful fallback (`Local offline queue · Demo mode`) because `GoogleService-Info.plist` is gitignored for public-repo security. Both platforms connect to live Cloud Firestore when their local Firebase config file is present.

---

## 3. Live Cloud Firestore Sync Proof

Offline-logged visits automatically sync to Cloud Firestore (`agents/{agentId}/visits/{visitId}`) in `asia-south1` the moment connectivity returns, including soft-delete tombstones (`isDeleted`), client timestamps (`createdAt` / `updatedAt`), photo references (`remotePhotoUrls`), and Firestore's authoritative `serverUpdatedAt`.

Attached shop-front photos are compressed on device (`1024px`, JPEG quality `65`) and persisted directly as native Firestore **`Blob` documents** in a subcollection — working **100% on the free Spark plan** without requiring Firebase Storage:

```text
agents/{agentId}/visits/{visitId}/photos/photo_{index}
```

<p align="center">
  <img src="assets/screenshots/firebase/firestore_live_sync.png" width="760" alt="Live Cloud Firestore visit document synced from Android emulator showing photos subcollection, two remotePhotoUrls entries, edited note, and isDeleted tombstone" />
  <br />
  <sub>Showing live <code>agents/agent_1/visits/4bf0db1d-397c-494e-94cb-65f88b7f3476</code> with the <code>photos</code> subcollection, <code>photoSyncStatus: "synced"</code>, both <code>remotePhotoUrls</code> entries, edited note (<code>"Updated order to 30 cases"</code>), and soft-delete tombstone (<code>isDeleted: true</code>) on the free Spark plan.</sub>
</p>

---

## 4. APK Download Links

| Build | Download | Architectures | Notes |
| --- | --- | --- | --- |
| **Universal Release APK** | [fieldsync-universal.apk](assets/releases/fieldsync-universal.apk) | `armeabi-v7a`, `arm64-v8a`, `x86_64` | Works on every Android processor & emulator (`~54 MB`) |

---

## Requirements & Quick Start

### Required Tooling
| Requirement | Version |
| --- | --- |
| **Flutter SDK** | **`>= 3.50.0`** (verified on `3.50.0 stable`) |
| **Dart SDK** | **`^3.14.0`** |
| **Android** | Android Studio / SDK (API 21+), Java 17 |
| **iOS** *(optional)* | macOS, Xcode, CocoaPods (`platform :ios, '15.0'`) |

### Run with One Command

```bash
flutter pub get && flutter run
```

> **Firebase config files (`google-services.json`, `GoogleService-Info.plist`, `lib/firebase_options.dart`) are intentionally gitignored** so no project secrets are committed to this public repo. Fresh clones run cleanly out of the box using the persistent **local offline queue (`Demo mode`)**. To test **live Cloud Firestore** immediately on Android, install [fieldsync-universal.apk](assets/releases/fieldsync-universal.apk) — or connect your own Firebase project with `flutterfire configure` below.

### Verify Code Quality & Tests

```bash
flutter analyze   # 0 errors, 0 warnings, 0 infos
flutter test      # 21/21 tests passing (19 unit + 2 widget)
```

### Demo Agent PINs (Salted SHA-256)
| Agent | Territory | Demo PIN |
| --- | --- | :---: |
| **Agent 1** | Sector A · Downtown | `1111` |
| **Agent 2** | Sector B · Market Hub | `2222` |
| **Agent 3** | Sector C · Industrial Park | `3333` |

*(Demo hints are displayed subtly inside the unlock modal for reviewer convenience.)*

### Optional: Connect Your Own Firebase Project
No secrets or Firebase config files are committed. Fresh clones run cleanly with a **persistent local offline queue**. To enable live Cloud Firestore & Firebase Storage:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Firestore offline disk persistence is configured via `FirestoreVisitDataSource.configureOfflinePersistence`:

```dart
firestore.settings = const Settings(
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

Deployment-ready rules enforcing strict per-agent tenant isolation are included in [`firestore.rules`](firestore.rules) and [`storage.rules`](storage.rules).

---

## How It Works — Flow Charts

### 1. Offline-First Write, Sync & Exponential Backoff Flow

```mermaid
flowchart TD
    A["Agent logs / edits / deletes visit"] --> B["Persist locally FIRST (per-agent outbox)"]
    B --> C["Emit live stream update to UI"]
    C --> D{"In-flight lock acquired?"}
    D -- "No (deduped)" --> E["Skip duplicate upload"]
    D -- "Yes" --> F{"Network available? (Auto / Online / Flaky / Offline)"}
    F -- "No / Dropped" --> G["Mark FAILED, increment retryCount"]
    G --> H["Compute delay: min(max, base * 2^attempt) + jitter"]
    H --> I["Save nextRetryAt & show 'Retry in Ns' banner"]
    I --> J{"attempts < maxAttempts?"}
    J -- "Yes" --> K["Schedule automatic retry timer"]
    K --> D
    J -- "No" --> L["Await manual 'Retry upload' or connectivity recovery"]
    F -- "Yes" --> M["Upload photos incrementally (checkpoint each URL)"]
    M --> N["Upsert visit document to Firestore"]
    N --> O{"Newer local edit/delete during upload?"}
    O -- "Yes" --> P["Discard stale result & preserve newer mutation"]
    O -- "No" --> Q["Mark SYNCED ('Up to date') & clear retry metadata"]
```

### 2. Multi-Agent Switching & Zero-Data-Loss Isolation

```mermaid
sequenceDiagram
    actor A1 as Agent 1
    actor A2 as Agent 2
    participant UI as Login / Visits UI
    participant Auth as AuthController
    participant Outbox as LocalOutboxDataSource

    A1->>UI: Tap Agent 1 + enter PIN (1111)
    UI->>Auth: Verify salted SHA-256 hash
    Auth-->>UI: Set active_agent_id = agent_1
    A1->>Outbox: Log 2 visits offline (visits_outbox_agent_1)
    A1->>Auth: Logout (clears ONLY active_agent_id)
    Note over Outbox: Agent 1 queue, photos & tombstones remain intact
    UI-->>A2: Show Agent 1 badges (pending / failed counts)
    A2->>UI: Tap Agent 2 + enter PIN (2222)
    A2->>Outbox: Log 1 visit offline (visits_outbox_agent_2)
    Note over A2,Outbox: Agent 2 sees ONLY Agent 2's visits
    A2->>Auth: Logout -> Agent 1 signs back in
    Outbox-->>A1: Both unsynced visits + photos restored identically
```

### 3. Two-Way Conflict Resolution (LWW + Tombstone Tie-Break)

```mermaid
flowchart LR
    L["Local Visit"] --> C{"local.needsSync?"}
    R["Remote Visit"] --> C
    C -- "No" --> N{"remote.updatedAt > local.updatedAt?"}
    N -- "Yes" --> AR["Accept Remote (keep localPhotoPaths)"]
    N -- "No" --> KL["Keep Local"]
    C -- "Yes" --> T{"Compare UTC updatedAt"}
    T -- "remote newer" --> AR
    T -- "local newer" --> KL
    T -- "exact tie" --> D{"remote.isDeleted && !local.isDeleted?"}
    D -- "Yes" --> AR
    D -- "No" --> KL
```

---

## Architecture & Patterns

The project strictly follows **Clean Architecture** with **GetX** for state management, dependency injection, and routing. Every Dart file under `lib/` is **strictly under 200 lines** (74 modular files) and passes `flutter analyze` with **0 issues**.

```text
lib/
├── core/
│   ├── constants/    # AppConstants, AppStrings, VisitStrings
│   ├── l10n/         # GetX Translations: en_US, hi_IN, gu_IN
│   ├── network/      # ConnectivityService, NetworkMode, RetryPolicy
│   ├── security/     # AgentPinVerifier (salted SHA-256)
│   ├── sync/         # BackgroundSyncCoordinator (AppLifecycleService hook)
│   ├── theme/        # ionio.ai-inspired Light & Dark tokens and ThemeData
│   └── utils/        # AppDateUtils (localized calendar labels)
├── domain/           # Pure Dart — zero Flutter/Firebase imports
│   ├── entities/     # Agent, Visit, VisitOutcome, SyncStatus, PhotoSyncStatus
│   ├── repositories/ # AuthRepository, VisitRepository contracts
│   ├── services/     # VisitConflictResolver (LWW + tombstone resolver)
│   └── usecases/     # Single-responsibility auth & visit use cases
├── data/
│   ├── datasources/  # Firestore, LocalOutbox, LocalSession, LocalPhoto
│   ├── models/       # VisitModel (JSON & Firestore mapping, legacy-compatible)
│   └── repositories/ # Repository impls, VisitStreamHub, VisitQueueHelper,
│                     # VisitMergeService, VisitSyncScheduler, VisitSyncStateHelper
└── presentation/
    ├── bindings/     # GetX DI bindings (AppDependencies, VisitsBinding, LogVisitBinding)
    ├── controllers/  # Auth, Theme, Locale, Visits, LogVisit + helpers
    ├── routes/       # AppRoutes & VisitsNavigator
    ├── screens/      # Login, TodayVisits, LogVisit, ImageViewer
    └── widgets/      # Modular UI components & AlertInfo wrapper
```

### Key Patterns Used
- **Repository Pattern** — decouples domain logic from Firestore, Storage, and `SharedPreferences` (enabling fast, mock-free unit tests).
- **Use Case Pattern** — explicit, single-purpose actions (`SaveVisitUseCase`, `SyncPendingVisitsUseCase`, `PullAndMergeRemoteUseCase`, etc.).
- **Observer / Reactive Stream** — per-agent broadcast streams (`VisitStreamHub`) + GetX `.obs` / `Obx`.
- **Policy / Strategy Pattern** — injectable `RetryPolicy` (exponential backoff with bounded jitter and max-attempt cap).
- **Soft-Delete Tombstone Pattern** — offline deletions mark `isDeleted: true` and sync reliably without ghost resurrection.
- **Incremental Checkpointing** — each uploaded photo URL is persisted immediately so partial failures never re-upload completed photos.
- **Stale-Sync Race Guard** — verifies `updatedAt` and `isDeleted` before committing an in-flight sync result.

---

## Features

### Core
- **Agent Login & Session Persistence:** 3 preset field agents (`Agent 1`, `Agent 2`, `Agent 3`), persisted active session, logout clears *only* the session pointer.
- **Zero Data Loss Across Restarts & Account Switches:** Isolated per-agent offline queues survive restarts, offline sessions, and rapid agent switching.
- **Today's Visits Dashboard:** Date switcher (any day + quick `Today` jump), `LinearProgressIndicator` right below the `AppBar`, KPI strip (`Total / Synced / Pending / Failed`), search bar with clear button, outcome filter chips, and full CRUD.
- **Log / Edit Visit Form:** Floating `Save Visit` / `Update Visit` CTA, `Delete` button in AppBar when editing, unsaved-changes `PopScope` guard, outcome chips (`Order Placed`, `Follow Up`, `Shop Closed`, `No Order`, `Demo Done`), date picker, and notes.
- **Full Field Visibility on Both Screens:** Copyable `ID`, `Shop name`, `Outcome`, `Note`, `Photos` + count, `Created at`, `Updated at`, `Sync status`, and contextual `Retry upload` (hidden as **`Up to date`** once synced).

### Stretches, Security & Polish
- **Multiple Shop-Front Photos:** Camera capture + gallery multi-select, persisted into app documents storage, count badges (`2 photos`, `+1`), incremental upload checkpointing, and swipeable full-screen pinch-to-zoom viewer with Previous / Next controls.
- **Exponential Backoff Retry + Live Countdown:** Automatic retry scheduling with jitter, in-flight deduplication, and live `Retry in Ns` banner.
- **Two-Way Sync & Conflict Resolution:** LWW + tombstone tie-break merge on pull/refresh.
- **Salted SHA-256 PIN Gate:** Prevents accidental cross-agent access offline (with demo hints for reviewers) + production-ready `firestore.rules` & `storage.rules`.
- **Network Simulator Bar:** `Auto / Online / Offline / Flaky` chips for instant offline/retry demos without toggling airplane mode.
- **Multi-Language Support:** Live switching between **English**, **हिन्दी (Hindi)**, and **ગુજરાતી (Gujarati)** (persisted across restarts).
- **Platform-Friendly UX:** Native Android/iOS back navigation, `Transition.cupertino` on iOS, global tap-outside keyboard dismissal, **`alert_info`** animated notifications, **`hugeicons`** throughout, and Light/Dark themes inspired by [ionio.ai](https://www.ionio.ai).
- **Lifecycle Background Sync Coordinator:** Automatically flushes queued retries when the app returns to the foreground (`AppLifecycleState.resumed`).

---

## Test Suite (`19/19 Passing`)
| File | Coverage |
| --- | --- |
| [`test/retry_policy_test.dart`](test/retry_policy_test.dart) | Exponential doubling, max-delay cap, bounded jitter, max attempts |
| [`test/sync_and_retry_test.dart`](test/sync_and_retry_test.dart) | Failure → backoff → retry, multi-photo URLs, concurrent dedup, soft-delete tombstones |
| [`test/sync_edge_cases_test.dart`](test/sync_edge_cases_test.dart) | Checkpointed photo URL preservation & stale in-flight sync race guard |
| [`test/multi_agent_persistence_test.dart`](test/multi_agent_persistence_test.dart) | Agent 1 offline → Logout → Agent 2 → Restart → Agent 1 zero-data-loss |
| [`test/conflict_resolver_test.dart`](test/conflict_resolver_test.dart) | LWW merge, local-wins, tombstone tie-break, local photo preservation, `getQueueSummary` |
| [`test/agent_pin_verifier_test.dart`](test/agent_pin_verifier_test.dart) | Salted SHA-256 PIN verification, wrong/cross-agent rejection, demo hints |
| [`test/visit_card_widget_test.dart`](test/visit_card_widget_test.dart) | `Retry upload` vs `Up to date`, photo count badge, no duplicate full-screen button |
