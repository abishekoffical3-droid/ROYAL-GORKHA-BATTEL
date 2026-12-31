# ROYAL GORKHA BATTLE — Full Game Scope

## Goal
Build an original online 3D battle-royale game with the broad genre features players expect from games such as Free Fire: lobby, squads, matchmaking, large map, loot, safe-zone phases, combat, progression and results. This is an original game; no Free Fire code, maps, characters, UI artwork, audio or other proprietary assets are copied.

## Product constraints
- All visible in-game text is English only.
- Nepal-inspired setting and identity.
- Open-source development stack and original project-owned code/assets.
- No paid service is a required dependency.
- Do not build an APK until the integrated game is substantially playable and the agreed pre-test checklist passes.
- Never label a server Nepal-hosted until its physical hosting location is verified.

## Full feature scope

### Client and presentation
- Account entry, guest/dev profile, sign-in and reconnect flow.
- Main menu, player profile, party/lobby, mode selection, settings and news panel.
- Third-person camera, touch controls, movement, sprint, crouch, jump and interaction.
- Character selection, outfits, cosmetics and loadout presentation.
- Match HUD: health, armor, ammo, minimap, alive count, team status, compass and safe-zone timer.
- Loot interaction, inventory, weapon slots, healing and equipment.
- Spectating, match-end results, XP and progression screens.
- Audio settings, graphics settings, accessibility and network status.

### Match gameplay
- Solo, duo and squad modes.
- Matchmaking queue and party management.
- Pre-match waiting area and match start.
- Aircraft/entry sequence or an original alternative deployment flow.
- Loot distribution, pickups, weapon handling, reload and item use.
- Server-controlled damage, hit validation, health, knock/revive and elimination.
- Shrinking safe zone, warning phases and out-of-zone damage.
- Vehicles as a later feature after core movement and networking are stable.
- Spectating, winner state, results and rewards.
- Bots for offline development/testing only; clearly separated from real online players.

### World
Working title: Gorkha Highlands.
- Original Nepal-inspired terrain: Himalayan foothills, ridgelines, river valley, forest, terraced farmland and settlements.
- Named areas: Gorkha Citadel, Pinewatch, Riverbend, Stonebridge, Terrace Fields, Ridge Camp and Valley Market.
- Traversal: roads, footpaths, bridges, slopes and climbable routes where designed.
- Landmarks and cover should make navigation readable and combat fair.
- Greybox first; optimize geometry, visibility, lighting, collision and mobile performance before detailed art.

### Backend and online services
- Player identity, secure authentication and sessions.
- Player profile, progression, statistics and inventory.
- Party and lobby lifecycle.
- Matchmaking, region selection and match allocation.
- Dedicated match server registration, heartbeat and health.
- Authoritative match state, results and anti-abuse validation.
- Leaderboards, reports, moderation tools and audit trail.
- Rate limits, input validation, observability and operational health.

### Server rules
The client is untrusted. The dedicated server owns match truth: movement acceptance, position bounds, combat outcomes, inventory, safe-zone, timers, eliminations and final results. Validate all client messages and apply rate limits. Do not accept client-submitted match results as authoritative.

## Delivery gates
1. Backend API and schema pass automated checks.
2. Identity/profile/session APIs pass tests.
3. Party/lobby/matchmaking APIs pass tests.
4. Dedicated server starts headlessly and passes local two-client protocol tests.
5. Map blockout is navigable and has collision.
6. Character controller and camera work in the editor.
7. Core match loop works end-to-end with server authority.
8. UI, HUD, inventory, loot and results connect to the match loop.
9. Mobile performance, reconnect, abuse validation and regression checks pass.
10. Only then build a test APK and test on physical Android devices.

## Scope reality
This is a large multiplayer game. A full production-scale game cannot be completed in one commit or guaranteed at zero cost. The repository should grow through small verified increments. Free CI is for checks and builds, not a permanent multiplayer host. A self-hosted Nepal server needs suitable hardware, power and internet; capacity and public reachability depend on the connection and ISP.
