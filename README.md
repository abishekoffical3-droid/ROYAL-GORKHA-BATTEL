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
- Supply pickups for ammunition, armor and health.
- English training HUD and a pause panel with look-sensitivity setting.
- Original weapon and item catalog data.
- Fastify/TypeScript backend foundation, PostgreSQL initial schema and backend CI.

The lobby, progression and local gameplay features are development foundations. Character visuals are still procedural placeholder geometry rather than finished art/animation; the party room is a UI preview only; and online account login, internet matchmaking, authoritative dedicated servers and full synchronized match gameplay are not connected. LAN party connectivity is a same-network lobby foundation only, not a public online service. The game has **not yet been verified as a complete playable build** and is not an online multiplayer release.

## Planned game systems

- Main menu, local player profile and lobby shell.
- Local character selection, cosmetic collection/equip state, party-room preview and saved settings.
- Solo, Duo and Squad queues.
- Matchmaking and dedicated authoritative game servers.
- Expanded Gorkha Highlands greybox with pine trees, market buildings, terrace details and named landmarks.
- Original large-scale Nepal-inspired maps and points of interest (full art pass remains planned).
- Loot, inventory, equipment and weapon balancing.
- Safe-zone phases, combat, spectating and match results.
- Online progression, missions, guilds, social features, cosmetics catalog and accessibility.
- Android touch-control refinement, performance profiling, accessibility and device testing.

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
