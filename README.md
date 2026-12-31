# ROYAL GORKHA BATTLE

An original Nepal-inspired 3D battle royale project built with free/open-source tools where practical.

## Current development status

**Phase 1 — Local gameplay foundation (in progress).**

The repository currently includes:
- Godot 4 project and a procedural greybox of the original Gorkha Highlands map.
- A local third-person player prototype with movement, sprint, jump and camera look.
- Prototype firing, reload, health and armor state.
- Supply pickups for ammunition, armor and health.
- English training HUD and a pause panel with look-sensitivity setting.
- Original weapon and item catalog data.
- Fastify/TypeScript backend foundation, PostgreSQL initial schema and backend CI.

These are development foundations. They have not yet been verified as a complete playable build, and the game is **not yet an online multiplayer release**.

## Planned game systems

- Main menu, player profile and lobby.
- Solo, Duo and Squad queues.
- Matchmaking and dedicated authoritative game servers.
- Original large-scale Nepal-inspired maps and points of interest.
- Loot, inventory, equipment and weapon balancing.
- Safe-zone phases, combat, spectating and match results.
- Progression, missions, cosmetics, settings and accessibility.
- Android touch controls, performance profiles and device testing.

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
