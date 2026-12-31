# Reference System Analysis — ROYAL GORKHA BATTLE

## Purpose and boundaries

This document studies the public, player-facing structure of Garena Free Fire as a reference for the broad mobile battle-royale genre. It is not a request to copy Free Fire. ROYAL GORKHA BATTLE must use original names, interface layouts, characters, progression, maps, art, audio, and implementation.

This is a product-systems study. It deliberately does not document real-world weapon operation or technical weapon specifications.

## What the reference game demonstrates

Public Garena descriptions and patch notes show that the experience is made from several connected layers:

1. A short-session Battle Royale match loop with a large player pool, player-selected deployment, a shrinking safe area, scavenging, survival and a final winner.
2. Team play, including squads of up to four and a separate compact team mode.
3. A lobby and loadout layer where players prepare before matchmaking.
4. Character appearance and ability configuration, including reusable presets.
5. A pet/companion customization layer.
6. Ranked seasons, rank goals, profile achievements and leaderboards.
7. Social systems such as friends, team invitations, guilds, guild activity and tournaments.
8. Post-match progression and review.
9. A configurable HUD, controls, graphics/performance settings and accessibility options.
10. Live operations: rotating events, missions, news and reward tracks.

These are feature categories, not a specification to reproduce exact Free Fire values or screens.

## ROYAL GORKHA BATTLE product architecture

### A. Account and identity
- Guest profile for offline development.
- Account creation and secure sign-in later.
- Unique player ID, display name, avatar and region preference.
- Session expiry, reconnect and account recovery.
- Privacy controls and report/block tools.

### B. Main lobby
- Player character preview and profile summary.
- Main navigation: Play, Character, Collection, Missions, Friends, Guild, Leaderboards, Events and Settings.
- Party panel with leader indicator, member slots, invite flow and ready state.
- Mode selection and region/connection status.
- News and maintenance notices.

### C. Match modes
- Battle Royale: Solo, Duo and Squad.
- Casual and Ranked playlists, introduced separately.
- A compact team-round mode as a later independent playlist.
- Training area for learning controls and testing the map.
- Custom rooms only after identity, moderation and server lifecycle are stable.

### D. Match lifecycle
1. Player selects a playlist.
2. Party readiness and eligibility are checked.
3. Matchmaking finds a compatible lobby.
4. A dedicated match instance is allocated.
5. Players enter a waiting area.
6. Match begins using an original deployment flow.
7. The world, pickups, safe-area phases and player state are managed by the match server.
8. The match ends when its server-defined completion condition is reached.
9. The server stores results and grants eligible progression.
10. Clients return to the lobby and can inspect the result.

The server, not the client, owns match time, player state, eligibility and final results.

### E. Character and appearance
- Original character roster with distinct visual identities.
- Appearance is separate from gameplay ability selection.
- Cosmetic slots: outfit, headwear, backpack appearance, footwear and emotes.
- Character ability presets with clear descriptions, cooldown/limits and balance tags.
- Presets can be named, saved and associated with playlists.
- No pay-to-win stat purchases; progression rewards should remain fair.

### F. Companion system
- Optional original companions with cosmetic identity.
- Companion appearance and lobby display controls.
- If companions ever affect gameplay, effects must be small, transparent, balanced and server validated.
- Companion visibility can be disabled for performance.

### G. Collection and inventory
- Account collection for owned cosmetics and unlocks.
- Match-only backpack for temporary supplies.
- Clear separation between permanent account inventory and temporary match inventory.
- Server validates all grants, pickups, consumption and match rewards.
- Sorting, capacity feedback and contextual item descriptions.

### H. Progression
- Account level and experience.
- Separate playlist ranks and seasonal resets.
- Missions: daily, weekly, seasonal and onboarding.
- Achievements, profile badges and titles.
- Match summary with placement, participation, survival duration, team result and earned XP.
- Leaderboards with season, region and friends filters.
- No paid service is required for progression.

### I. Social and community
- Friends list, presence, invite, accept/decline and recent teammates.
- Party voice/text communication only after moderation and privacy safeguards.
- Guild creation, membership roles, announcements, activity and guild leaderboard.
- Player reporting, blocking, mute and moderation audit history.
- Tournament/custom-room features are late-stage, not foundation requirements.

### J. Settings and accessibility
- Control layout editor and sensitivity preferences.
- Separate audio sliders.
- Graphics presets selected for device capability.
- Frame-rate cap and battery/thermal-aware profile.
- HUD scale, opacity and repositioning.
- Language selector; project default and all shipped visible strings remain English.
- Network diagnostics, reconnect feedback and data-use awareness.
- Accessibility: readable text, color-safe indicators, captions and reduced visual effects.

### K. Live operations
- News panel and maintenance notices.
- Rotating missions and time-limited events.
- Reward tracks and season calendar.
- Server-configured event content, not hard-coded client-only rewards.
- All event rewards validated by backend.

## Build order and acceptance gates

### Stage 1 — Offline vertical slice
- Boot to main menu.
- Guest profile.
- Character preview placeholder.
- Training map can be entered and exited.
- Movement, camera, pause, HUD and generic supply collection work.
- A complete local match lifecycle reaches a results screen.
- No online matchmaking claims.

### Stage 2 — Core product shell
- Main lobby and navigation.
- Party data model and ready state (local simulation first).
- Mode selection.
- Character appearance and preset data.
- Collection and settings persistence.
- English-only UI audit.

### Stage 3 — Backend foundation
- Authentication and sessions.
- Player profile, progression and inventory APIs.
- Party/lobby state and matchmaking queue.
- PostgreSQL migrations and automated integration tests.
- Rate limits, audit events and moderation primitives.

### Stage 4 — Online match foundation
- Dedicated headless match server.
- Server registration and health heartbeat.
- Two-client local network test.
- Server-owned timers, player state, safe-area state and results.
- Disconnect/reconnect and server restart handling.

### Stage 5 — Complete online loop
- Matchmaking to match allocation.
- Party entry and team assignment.
- Match completion and result persistence.
- Progression rewards and leaderboard updates.
- Spectator/result flow and abuse validation.

### Stage 6 — Mobile product quality
- Touch control layout and HUD editor.
- Low, medium and high graphics profiles.
- Device performance profiling and thermal testing.
- Audio, accessibility, privacy and moderation review.
- Regression testing on supported physical devices.

### Stage 7 — Release candidate
- End-to-end tests pass.
- No critical crash or data integrity issues.
- Reconnect and network-loss scenarios pass.
- Server load and abuse checks pass.
- Only after these gates may an Android test package be produced.

## Current repository status

The repository currently has a Godot greybox map, a local player prototype, a basic HUD, supply pickup prototypes, a shrinking safe-area prototype, a local match-state class, a Fastify backend foundation and an initial PostgreSQL schema.

These components are not yet a complete connected game. The next implementation priority should be a coherent offline vertical slice and main-lobby product shell, not adding isolated feature scripts. Existing prototype scripts must be validated and refactored before expanding them.

## Public reference sources

- Google Play public game description: https://play.google.com/store/apps/details?id=com.dts.freefireth
- Garena official patch notes — Character System Remake: https://ff.garena.com/en/article/1120/
- Garena official patch notes — Guild System 2.0: https://ff.garena.com/en-pk/article/1274/
- Garena official game update — loadout, HUD and spectator adjustments: https://freefiremobile-a.akamaihd.net/common/web_event/aswqooiwd/ff27.html?lang=en
- Garena official update — ranked goals and presets: https://dl.dir.freefiremobile.com/common/web_event/aswqooiwd/4E3Wy4BM.html?lang=en

## Reality check

A polished online mobile battle-royale is a substantial production project. Free source code hosting and CI do not equal free, permanent multiplayer hosting. We will implement original systems incrementally, verify each milestone, and avoid claiming that planned or prototype systems are finished.
