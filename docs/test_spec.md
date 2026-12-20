# Field Log — test spec (author implements)

## M1 — RetryPolicy

- `delayForAttempt` grows with attempts and caps at max delay.
- Jitter stays within configured fraction.

## M2 — VisitSyncEngine (fake_async + in-memory DB)

- Pending visit uploads when online; marks synced on ack.
- Failed upload schedules `nextAttemptAt`; `force` retry respects backoff unless forced.
- Mid-pass offline stops drain without corrupting state.
- `recoverSyncingToPending` on initialize.

## M3 — Stub idempotency

- Second `accept` for same `visitId` returns same `acceptedAt`.

## M4 — VisitRepository

- `addVisit` inserts pending row and triggers sync.
- `watchVisitsForDay` filters by local day boundary.

## M5 — Backend selection

- Empty dart-defines → stub API; app still saves visits.
- HTTPS URL + anon key → live API; demo endpoint sheet hidden.

## M6 — Live upsert idempotency

- Re-upload the same visit UUID does not create a second `public.visits` row.
- Ack `accepted_at` is reused.

## M7 — RLS / errors

- Insert as another user is rejected → `SyncFailureKind.rejected`.
- Network drop maps to `network`; timeout maps to `timeout`.

## M8 — Offline then reconnect

- Save while offline stays pending on device.
- When connectivity returns, engine drains and marks synced.

## Widget (optional)

- Log visit: empty submit shows validation errors.
- Today: empty state copy visible when no visits.
- Keyboard: tapping a text field keeps focus; tapping elsewhere on the screen, including a button or list row, dismisses the keyboard.