# Field Log — decisions

## Product UI

- Premium field-tool layout: KPI tiles, search, outcome filters, date switcher, local photos.
- No agent PIN flow; dashboard stays on the two core screens plus edit.

## UI stack

- **`material_ui` / `cupertino_ui`** instead of SDK `flutter/material.dart` and `flutter/cupertino.dart`.
- **`adaptive_platform_ui`** for `AdaptiveApp`, native toolbar on iOS 26+, adaptive FAB/scaffold.
- **`hugeicons`** with YAML-driven codegen (`app_icons.yaml` → `app_icons.gen.dart`).
- **Manrope** via `google_fonts` (local TTF bundling deferred). Mono captions use tabular figures; optional `DejaVuSansMono` when bundled.

## Persistence

- **Drift** for visits; JSON files for stub server acks and demo endpoint mode.
- **No `get_storage` / SharedPreferences** — not required for current scope.

## Sync

- Single-flight engine, persisted `nextAttemptAt`, launch recovery, idempotent stub `accept(visitId)`.
- Default backend is the **local stub** so a public clone runs with no secrets.
- Optional **Supabase** upload (`public.visits`) behind the same `VisitSyncApi`. Config is `--dart-define` only; RLS + anonymous auth; session stored in app-support files (not SharedPreferences).
- Drift remains the source of truth. No pull/merge in v1.
- **No Dio** — stub stays in-process; live path uses `supabase_flutter`.

## Splash

- Launcher and pre-Android 12 / iOS splash use `assets/app_icon.jpeg`.
- Android 12+ splash uses `assets/splash_android12.png`: the same mark scaled into the system’s 768px safe circle on a 1152×1152 canvas, so the circular arrows are not clipped by the splash mask.

## Deviations from generic Flutter SOP

- No flavors; run = `flutter pub get` + `flutter run`.
- Automated tests are not in this repo; [`test_spec.md`](test_spec.md) lists the cases to write.
- README says the app was built with Codex.