# Field Log

Offline-first shop visit logging for field agents. Log a visit with no signal, see the day on the phone, and let sync catch up when the network returns.

Built with **Codex**. The app is Flutter, with BLoC, Drift SQLite, and either a local stub or optional Supabase.

Bundle ID: `com.fieldlog.app` on Android and iOS.

## Screenshots

Android shots are from a Pixel 7a. iOS shots are from an iPhone simulator and show the native toolbar, Cupertino date picker, and photo action sheet.

### Android light

| Today, empty | Log visit | Saved on this phone |
| :---: | :---: | :---: |
| <img src="docs/screenshots/today-empty-light.jpeg" alt="Today screen with no visits yet, light theme" width="220" /> | <img src="docs/screenshots/log-visit-light.jpeg" alt="Log visit form, light theme" width="220" /> | <img src="docs/screenshots/today-saved-light.jpeg" alt="Today list after saving a visit, light theme" width="220" /> |

| Visit details | Shop-front photo | Edit visit |
| :---: | :---: | :---: |
| <img src="docs/screenshots/visit-details-light.jpeg" alt="Visit details sheet, light theme" width="220" /> | <img src="docs/screenshots/photo-viewer-light.jpeg" alt="Full-screen shop-front photo viewer" width="220" /> | <img src="docs/screenshots/edit-visit-light.jpeg" alt="Edit visit form with two photos, light theme" width="220" /> |

| Today's list |
| :---: |
| <img src="docs/screenshots/today-list-light.jpeg" alt="Today list with outcome, note, photo thumbnail, and sync mark" width="220" /> |

### Android dark

| Today, empty | Log visit | Today's list |
| :---: | :---: | :---: |
| <img src="docs/screenshots/today-empty-dark.jpeg" alt="Today screen with no visits yet, dark theme" width="220" /> | <img src="docs/screenshots/log-visit-dark.jpeg" alt="Log visit form, dark theme" width="220" /> | <img src="docs/screenshots/today-list-dark.jpeg" alt="Today list, dark theme" width="220" /> |

| Visit details | Shop-front photo | Edit visit |
| :---: | :---: | :---: |
| <img src="docs/screenshots/visit-details-dark.jpeg" alt="Visit details sheet, dark theme" width="220" /> | <img src="docs/screenshots/photo-viewer-dark.jpeg" alt="Full-screen shop-front photo viewer, dark theme" width="220" /> | <img src="docs/screenshots/edit-visit-dark.jpeg" alt="Edit visit form with two photos, dark theme" width="220" /> |

### iOS

| Today, native toolbar | Log visit | Visit details |
| :---: | :---: | :---: |
| <img src="docs/screenshots/ios-today.png" alt="iOS Today screen with native toolbar and date switcher" width="220" /> | <img src="docs/screenshots/ios-log-visit.png" alt="iOS Log visit form" width="220" /> | <img src="docs/screenshots/ios-visit-details.png" alt="iOS visit details sheet" width="220" /> |

| Cupertino date picker | Cupertino photo action sheet |
| :---: | :---: |
| <img src="docs/screenshots/ios-date-picker.png" alt="Cupertino date picker on Log visit" width="220" /> | <img src="docs/screenshots/ios-photo-sheet.png" alt="Cupertino action sheet for Take Photo or Choose from Library" width="220" /> |

## Run

A public clone needs no secrets. Build with Flutter 3.50.1 and Dart 3.14. Android uses the Flutter default min SDK. iOS deployment target is 15.0.

```bash
flutter pub get
flutter run
```

That path uses the **local stub**. Visits still save on the phone, and each row still shows sync state. Stub acknowledgements live in app-support `stub_visit_acceptances.json`.

Regenerate generated files only after changing Drift tables, icons, or branding assets:

```bash
dart run build_runner build
dart run tool/generate_app_icons.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Try the offline path

These controls stay off the agent-facing Today screen. They exist so a reviewer can drop the signal without airplane mode.

1. Run the app with no dart-defines.
2. Long-press the **Field Log** title.
3. Choose **Offline**, then log a visit. The visit stays on the phone and shows as waiting to sync.
4. Long-press the title again and choose **Online** or **Auto**. The queue drains, and the row moves to synced.

From the sync sheet you can also set the stub endpoint to **Healthy**, **Flaky (50% fail)**, or **Server down**.

## Optional live sync (Supabase)

Live upload turns on only when both dart-defines are set and the URL is HTTPS. Never put a service role key in the app or this repo.

1. Create a project at [supabase.com](https://supabase.com).
2. Run [`docs/supabase/schema.sql`](docs/supabase/schema.sql) in the SQL editor.
3. Authentication → Providers → **Anonymous** → Enable.
4. Copy [`dart_defines.example.json`](dart_defines.example.json) to `dart_defines.json` and fill in the URL and anon key. Git ignores `dart_defines.json`.
5. Run:

```bash
flutter run --dart-define-from-file=dart_defines.json
```

Or pass the values directly:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Logged visits upsert into `public.visits`. Each device signs in anonymously. Row Level Security allows only that session's rows. With a live backend configured, the demo network controls stay hidden.

## Live Supabase proof

These two rows landed in `public.visits` after the phone synced. Same visit ids as the local log. `accepted_at` is the server time. Photos stay on the device, so they are not in this table.

<img src="docs/screenshots/supabase-visits.png" alt="Supabase Table Editor showing two synced Field Log visits in public.visits" width="960" />

| Shop | Outcome | Note |
| --- | --- | --- |
| Sharma New Shop | followUp | empty |
| Sharma Shop Corner | orderPlaced | empty |

## How sync works

The phone is the source of truth. A save writes Drift first, then the engine uploads.

### Offline write, retry, and backoff

```mermaid
flowchart TD
  save[Save or edit a visit] --> local[Write Drift first as pending]
  local --> ui[Today list updates from the local stream]
  ui --> lock{Sync pass already running?}
  lock -- Yes --> again[Queue one more pass]
  lock -- No --> online{Network available?}
  online -- No --> wait[Leave the visit pending]
  wait --> online
  online -- Yes --> upload[Mark syncing and upload one visit]
  upload --> ok{Accepted?}
  ok -- Yes --> synced[Mark synced and store accepted time]
  ok -- No --> kind{Failure kind}
  kind -- Rejected --> failed[Mark failed, no automatic retry]
  kind -- Offline --> pending[Mark pending and pause the queue]
  kind -- Timeout or server --> backoff[Schedule retry]
  backoff --> delay[Delay: 2s doubling, cap 5 min, 20 percent jitter]
  delay --> online
```

### Offline log, then live upload

```mermaid
sequenceDiagram
  actor Agent
  participant UI as Today / Log visit
  participant DB as Drift
  participant Engine as VisitSyncEngine
  participant API as VisitSyncApi
  participant Remote as Stub or public.visits

  Agent->>UI: Save visit with no signal
  UI->>DB: Insert pending row
  DB-->>UI: Show the visit on Today
  UI->>Engine: Request sync
  Engine-->>Engine: Pause while offline
  Note over DB: Visit stays on the phone after a restart
  Agent->>UI: Signal returns
  UI->>Engine: Request sync
  Engine->>DB: Mark syncing
  Engine->>API: Upload visit id, shop, outcome, note
  API->>Remote: Accept once per visit id
  Remote-->>API: acceptedAt
  API-->>Engine: Ack
  Engine->>DB: Mark synced
  DB-->>UI: Row shows the synced mark
```

### Which backend runs

```mermaid
flowchart TD
  start[App launch] --> defines{HTTPS SUPABASE_URL and SUPABASE_ANON_KEY set?}
  defines -- No --> stub[FakeVisitSyncApi and local stub]
  defines -- Yes --> init[Initialize Supabase and anonymous session]
  init --> ok{Init succeeded?}
  ok -- Yes --> live[SupabaseVisitSyncApi to public.visits]
  ok -- No --> stub
  stub --> engine[Same VisitSyncEngine]
  live --> engine
```

If the app is killed mid-upload, launch recovery moves `syncing` rows back to `pending`. Returning to the foreground asks the engine to drain again. A second upload of the same visit id reuses the first acknowledgement, so a retry does not create a second server record.

Photos stay on the phone. Sync uploads the visit record, not the image files.

## What the app does

- **Today.** Date switcher, search, and outcome filters. Visit rows show 12-hour time with AM/PM underneath. A small mark on the card shows pending, syncing, synced, or failed. The uploading card pulses, then shows a short uploaded check. The app bar stays quiet unless something needs attention.
- **Log and edit.** Shop name, visit date, outcome, optional note, and up to four shop-front photos. Outcomes are Order placed, Follow-up, No order, and Shop closed. Add photo uses the iOS action sheet or the Android sheet. Camera permission is asked only when taking a picture. Gallery uses the system picker.
- **Details.** Tap a visit to see time, outcome, note, sync state, and Edit or Delete. Tap a thumbnail to open the photo viewer.
- **Restart.** Visits, notes, photos, and unfinished sync state are still there after the app is killed.
- **No agent login.** One local log is enough for this assessment.

## Architecture

```
UI (AdaptiveApp + BLoC)
  → VisitRepository
      → Drift DAO
      → VisitSyncEngine → VisitSyncApi
            ├─ FakeVisitSyncApi → StubServerStore     default
            └─ SupabaseVisitSyncApi → public.visits    optional
```

```
lib/
├── app/                 theme, navigation, resume hook
├── core/                config, connectivity, generated icons
├── features/visits/
│   ├── domain/          entities, repository contract, retry policy
│   ├── data/            Drift, photos, stub and Supabase APIs, sync engine
│   └── presentation/    Today, log visit, sync sheets
└── shared/widgets/
```

UI uses `material_ui`, `cupertino_ui`, and `adaptive_platform_ui`. In-app icons come from [`lib/core/constants/app_icons.yaml`](lib/core/constants/app_icons.yaml) and are generated into `app_icons.gen.dart`.

Decisions and SOP deviations are in [`docs/DECISIONS.md`](docs/DECISIONS.md). The brief is [`docs/requirement.md`](docs/requirement.md).

## Tests

This repo does not ship automated tests. [`docs/test_spec.md`](docs/test_spec.md) lists the cases to implement, starting with retry delay, the sync engine, stub idempotency, and offline then reconnect.

## What I'd do next

- Keep sync running after the app is killed, with WorkManager on Android and BGTaskScheduler on iOS.
- Upload shop-front photos with the visit, instead of leaving them only on the phone.
- Pull remote visits only if the same agent needs to edit from more than one device.
