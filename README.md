# ROYAL GORKHA BATTLE

An original Nepal-inspired 3D battle royale project built with free/open-source tools where practical.

## Current development status

**Phase 1 — Local gameplay foundation (in progress).**

The repository currently includes:
- Lobby with local guest profile, selectable original character roster, cosmetic collection preview and local party-room preview.
- Device-persisted player name, character/cosmetic selection, sensitivity, master volume and graphics preset.
- Godot 4 project and a procedural greybox of the original Gorkha Highlands map.
- A local third-person player prototype with movement, sprint, jump and camera look.
- Prototype firing, reload, health and armor state.
- Supply pickups for ammunition, armor and health, distributed across the major map points of interest.
- Live field-objective HUD for supply, training-time and landmark missions, with progress and completion states.
- Minimap overlays for map grid, player heading, landmark locations and the moving safe-zone boundary.
- Player state telemetry for health, armor, ammunition, sprinting, airborne movement and elimination; procedural character locomotion responds to idle, run, sprint and airborne states.
- English training HUD and a pause panel with look-sensitivity setting.
- Original weapon and item catalog data.
- Fastify/TypeScript API with PostgreSQL-backed registration/login, profile/statistics records, friend requests/friend list and persistent matchmaking queue endpoints.
- PostgreSQL schema migrations, bearer-token authentication, password hashing and API/auth rate limits.
- CI workflow configured to start PostgreSQL and exercise account, profile, friends and matchmaking-queue API flows.

The player visual now uses a procedural stylized rig with separate body parts and movement-state-driven limb animation; it remains a prototype rather than authored production character art. The HUD now shows the three progression missions and the minimap includes the safe-zone boundary; these systems are local prototype features. The player visual now uses a procedural stylized rig with separate body parts and simple movement-driven limb animation; it is not yet a finished high-quality authored 3D model or full animation set. The Gorkha Highlands map has additional village facades, doors, windows, paths, lamp posts and rock clusters, but remains a procedural blockout rather than a completed production map. The backend API code is implemented, but it is not connected to a live PostgreSQL host until deployment secrets are configured. Matchmaking currently persists queue entries only: there is no allocator, deployed dedicated server or synchronized internet gameplay. LAN party connectivity remains a same-network foundation, not a public online service. Android performance and gameplay balance have not been measured on physical devices. The game is **not yet a complete playable online release**.

## Planned game systems

- Main menu, local player profile and lobby shell.
- Local character selection, cosmetic collection/equip state, party-room preview and saved settings.
- Solo, Duo and Squad queues.
- Matchmaking and dedicated authoritative game servers.
- Production art pass for Gorkha Highlands, including authored terrain, interiors, materials, vegetation, lighting and optimized LOD assets.
- Original large-scale Nepal-inspired maps and points of interest (full art pass remains planned).
- Loot, inventory, equipment and weapon balancing.
- Safe-zone phases, combat, spectating and match results.
- Online progression, missions, guilds, social features, cosmetics catalog and accessibility.
- Android touch-control refinement, performance profiling, accessibility and device testing.

## Engineering notes

- [Online multiplayer architecture and deployment blockers](docs/ONLINE_MULTIPLAYER_ARCHITECTURE.md)
- [Character and map production art pipeline](docs/CHARACTER_AND_MAP_ART_PIPELINE.md)
- [Android performance and gameplay balance plan](docs/ANDROID_PERFORMANCE_PLAN.md)

## Prototype desktop controls

| Action | Control |
|---|---|
| Move | W / A / S / D |
| Sprint | Shift |
| Jump | Space |
| Fire | Left mouse button |
| Reload | R |
| Collect nearby supply | E |
| Pause / settings | Esc |

## Technology

- Godot 4.3 / GDScript
- Node.js 22+, TypeScript and Fastify 5
- PostgreSQL schema foundation
- GitHub Actions for automated validation

## Zero-budget and hosting notes

The project avoids mandatory paid assets and paid third-party game services. Free source hosting and CI do not provide a permanently running multiplayer server. A real Nepal-hosted online service will require suitable hardware, a reliable Nepal internet connection, power and network configuration. No Nepal hosting claim is made until a real host is available and verified.

## Build policy

No APK is being produced during the current foundation phase. APK testing will begin only after the core game systems are integrated and the project passes agreed validation gates.
