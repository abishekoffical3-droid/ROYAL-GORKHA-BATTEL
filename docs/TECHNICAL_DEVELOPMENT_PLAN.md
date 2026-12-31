# ROYAL GORKHA BATTLE — Technical Development Plan

## Product rules
- Product name: ROYAL GORKHA BATTLE.
- The game world is inspired by Nepal: Himalayan foothills, forests, rivers, rural settlements, stone paths, suspension bridges and original Gorkha-inspired visual motifs.
- Every player-facing word must be English. Do not add Nepali-script UI, subtitles, notifications or chat labels.
- Build with open-source tools and self-owned code. Do not add paid SaaS, paid SDKs, paid assets or mandatory third-party services.
- Do not generate an APK during the foundation phase. First complete the backend, server foundation, map blockout and playable character foundation. APK testing starts only after the agreed milestone is complete.
- Use original game code, names, characters, map layouts and art. Do not copy Free Fire assets or proprietary implementation.

## Architecture
### 1. Backend API
Current foundation: Node.js 22+, TypeScript and Fastify.
Planned modules:
- Configuration and health/readiness checks
- Player accounts and secure authentication
- Player profiles and progression
- Matchmaking queue and lobby lifecycle
- Match directory and dedicated-server allocation
- Inventory and loadout data
- Match results, statistics and leaderboards
- Admin operations, audit events and abuse controls

PostgreSQL is the planned self-hosted database. Use reviewed libraries for password hashing and cryptography; never invent cryptographic algorithms.

### 2. Dedicated game server
- Godot 4 headless server build using ENet/UDP for real-time matches.
- Server-authoritative movement validation, combat outcomes, inventory changes, match timers and results.
- Clients send input intent; the server validates and replicates accepted state.
- Validate every network message, limit message rates, and reject invalid or out-of-match requests.
- Keep API traffic (accounts, profiles, matchmaking) separate from real-time match traffic.

### 3. Nepal hosting requirement
The target region is Nepal. Do not report the service as Nepal-hosted until a real machine physically hosted in Nepal is configured and tested. Initial development can run locally. Public always-on hosting requires a machine, electricity and internet; free CI services are not multiplayer servers. No paid provider is required by the design, but zero-cost uptime and capacity cannot be guaranteed.

## World and map direction
Working map concept: **Gorkha Highlands**.
- A fictional, original Nepal-inspired playable region, not a copy of a real military site.
- Distinct areas: hilltop fort-style landmark, terraced village, pine forest, river valley, suspension bridge, open training ground and rocky ridge.
- Gameplay needs: readable routes, cover, varied elevation, fair spawn separation, clear landmarks and safe traversal.
- First implementation target: greybox/blockout using simple Godot meshes and collision. Art polish comes after layout and performance checks.
- Mobile target: GL Compatibility renderer, controlled draw calls, low-cost materials, level-of-detail planning and baked/static lighting where practical.

## Character direction
- First playable character is an original, non-branded Gorkha-inspired adventurer.
- Initial prototype: Godot CharacterBody3D, camera-relative movement, sprint, jump, collision and animation-state placeholders.
- Later: original model, rig, animation set, outfit variants and server-validated equipment.
- Do not use real-person likenesses or unlicensed character models.

## Milestones (no APK until milestone 10/8 is complete)
1. Backend foundation and CI verification.
2. Database schema and migration strategy.
3. Player identity/profile API.
4. Matchmaking and lobby API.
5. Dedicated server bootstrap and server/client protocol.
6. Server-authoritative match state and validation.
7. Gorkha Highlands greybox map and collision.
8. Playable character controller and camera.
9. Integrate backend, dedicated server, map and character; run automated checks.
10. Only after milestones 1–9 are complete: create a test APK and test on a real Android device.

## Current status
- Fastify API foundation exists.
- Backend CI has passed on GitHub Actions.
- Authentication, database, matchmaking, dedicated match server, map blockout and playable character are not yet implemented.
- No Nepal-hosted production server exists yet.
- No APK should be built during the current phase.
