# Architecture & Design Decisions

## 1. Layered Feature-First Structure
- **Decision**: Organize by feature (`auth`, `destinations`, `trips`, `settings`, `profile`, `home`) with shared infrastructure in `lib/core/`. Enforce boundaries with `tool/check_layers.sh`.
- **Rationale**: Prevents `package:http` from leaking into widgets or state models and keeps models/repositories free of `package:flutter/material.dart`.

## 2. Single `ApiClient` + Sealed `ApiException`
- **Decision**: Route all HTTP traffic through `ApiClient` with a 10-second timeout, Bearer token injection from `SecureStore`, and exhaustive mapping to a 6-variant `sealed class ApiException`.
- **Rationale**: Centralizes retryable network errors, 401 session expiration (`onUnauthorized`), and safe debug logging without exposing tokens.

## 3. Pre-`runApp` Preferences & Auth Bootstrap
- **Decision**: Read `SharedPreferencesAsync` (`darkMode`, `defaultRegion`, `debugTripsHost`) and `SecureStore.readToken()` before calling `runApp`.
- **Rationale**: Eliminates light/dark theme flash and login-screen flicker on cold start.

## 4. Selective Rebuilds with `context.select`
- **Decision**: Use `context.select<TripsModel, int>((m) => m.items.length)` in the bottom navigation badge and `context.select` for theme/auth gates.
- **Rationale**: Prevents unrelated state changes (such as filter toggles or saving flags) from rebuilding the navigation bar or root `MaterialApp`.

## 5. Offline-First Explore Cache + `USE_FAKES` Build Mode
- **Decision**: Cache `getAll()` destinations in `Documents/destinations.json` with a `cachedAt` timestamp, and support `--dart-define=USE_FAKES=true`.
- **Rationale**: Ensures the app degrades gracefully offline with a visible cache-age banner and allows instant, deterministic demos and tests without network dependencies.
