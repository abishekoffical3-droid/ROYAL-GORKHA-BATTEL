# ROYAL GORKHA BATTLE — Backend

Fastify API with optional PostgreSQL integration. Node.js 22+ and PostgreSQL 14+ are recommended.

## Implemented API foundation

- `GET /health` — process and database-configuration status.
- `POST /v1/auth/register` — creates a player, profile and statistics record.
- `POST /v1/auth/login` — verifies scrypt password hashes and issues a short-lived HS256 bearer token.
- `GET /v1/me` — authenticated player profile and basic statistics.
- `GET /v1/friends` — list accepted friends.
- `GET /v1/friends/requests` — list incoming friend requests.
- `POST /v1/friends/requests` — send a friend request by username.
- `POST /v1/friends/requests/:playerId/accept` — accept a pending request.
- `POST /v1/matchmaking/queue`, `GET /v1/matchmaking/queue`, `DELETE /v1/matchmaking/queue` — persistent queue entry management.

The API automatically applies the idempotent SQL schema on startup when `DATABASE_URL` is configured. With no database configured, health remains available and database-backed endpoints return HTTP 503.

## Local setup

```sh
cd backend
npm install
cp .env.example .env
# Edit DATABASE_URL and set JWT_SECRET to a unique random value.
npm run dev
```

## Quick API example

```sh
curl -X POST http://localhost:8080/v1/auth/register \
  -H 'content-type: application/json' \
  -d '{"username":"player_01","password":"use-a-long-unique-password","displayName":"Player One"}'
```

Use the returned access token as `Authorization: Bearer TOKEN` for protected endpoints.

## Security and production gaps

- Passwords are stored as salted scrypt hashes; access tokens expire after 24 hours.
- Global and authentication-route request limits are enabled. Configure TLS at the public ingress, strict secret management, email verification, account recovery, refresh-token rotation, abuse monitoring and automated backups before public launch.
- Friend-request notification delivery and friend-request inbox endpoints are not yet implemented.
- Queue entries are persisted, but there is no allocator, regional capacity manager, authoritative game server, UDP session handshake or synchronized gameplay yet.
- Do not expose a public API until rate limiting and operational monitoring are configured.
- Never commit database passwords, JWT secrets, signing keys or production tokens.

## Hosting

The API can be containerized with the included Dockerfile. GitHub Actions validates and builds source; it is not a persistent multiplayer server. A real-time game host needs a separate always-on service with UDP support. Do not claim Nepal hosting until a Nepal-based region is actually deployed and measured.
