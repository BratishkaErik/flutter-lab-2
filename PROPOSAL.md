# Lechu Travel — Project Proposal

## Problem
Travelers planning tours, cruises, and independent trips often bounce between country fact sheets, spreadsheets for dates and budgets, and map apps. They need a fast mobile planner that works reliably on flaky connections and keeps trip budgets and dates validated in one place.

## Solution
**Lechu Travel** pairs a live destination catalogue (REST Countries v3.1) with personal trip CRUD storage (MockAPI) behind a clean, offline-capable Flutter client:
- **Explore**: Search countries with 350ms debounce, filter by region, view country facts, open Google Maps externally, and fall back to a local Documents JSON cache with cache-age banner when offline.
- **My Trips**: Create, edit, filter by status (`Planned`, `Booked`, `Completed`), and delete trips with cross-field date validation (`endDate >= startDate`), tabular budgets, and unsaved-changes confirmation via `PopScope`.
- **Profile & Settings**: Persist theme preference, default explore region, secure session token, and a profile avatar via gallery or runtime-permissioned camera capture.

## Architecture & Scope
- Layered feature-first structure (`lib/core/` + `lib/features/{auth,destinations,trips,settings,profile,home}`).
- Deterministic `FakeDestinationRepository` and `FakeTripRepository` selectable at build time with `--dart-define=USE_FAKES=true`.
- 7 screens, adaptive 2-column grid at `>= 600px`, light & dark themes, and 28 automated unit + widget tests.
