# Online Multiplayer Architecture — ROYAL GORKHA BATTLE

## Current verified implementation

- The backend can create player accounts, authenticate with a short-lived bearer token, persist profile/statistics rows, store friend relationships and persist matchmaking queue entries.
- The Godot project has a same-Wi-Fi/LAN ENet party foundation.
- The API queue is not a matchmaking allocator. It does not create a match, reserve a server or issue a join ticket.
- The current game client does not synchronize player movement, animation, inventory, world state or match results over the public internet.
- No dedicated game server is deployed.

## Target architecture

1. Identity/API service — account lifecycle, profiles, friends, parties, queue admission, moderation and signed short-lived join tickets.
2. Queue allocator — groups compatible players by mode, region, latency and party size; reserves capacity atomically in PostgreSQL.
3. Match orchestrator — starts and monitors one authoritative headless Godot server process/container per match on a host that supports UDP.
4. Authoritative match server — owns simulation, movement validation, game phase, pickups, zone state, player state and final results. Clients send input intents, not trusted state.
5. Realtime transport — authenticated UDP session using Godot ENet or a custom transport; reconnect and timeout handling.
6. Persistence — match lifecycle, participant results, progression, audit events and inventory updates are committed transactionally.
7. Operations — health probes, metrics, structured logs, deployment rollbacks, abuse controls and database backups.

## Required server-side gameplay work

- Convert the current local match flow to a server-authoritative state machine.
- Add a dedicated-server entry point and headless server configuration.
- Add authenticated session handshake and match-ticket validation.
- Replicate player transforms and gameplay state with interpolation and bounded update rates.
- Validate movement and interactions server-side; never accept client-submitted rewards or results without verification.
- Add disconnect grace period, reconnect tokens, match shutdown and result persistence.
- Build allocator/orchestrator integration only after a persistent UDP-capable host is selected.

## Deployment blockers

A public online service cannot be completed from GitHub Actions alone. It needs a persistent host with UDP support, a real PostgreSQL service, DNS/TLS, secrets, monitoring and a tested deployment pipeline. A server address or Nepal region must not be advertised until a real host is provisioned and latency measured.

## Free-tier constraint

Free web/API hosting often sleeps, limits execution time or does not expose the UDP networking needed by a real-time game server. Use free tiers for development and API experiments only; do not promise reliable public matchmaking on a sleeping HTTP-only service.
