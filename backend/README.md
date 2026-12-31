# ROYAL GORKHA BATTLE — Backend

This folder contains the first backend API foundation.

## Current scope

- Fastify HTTP API
- Health endpoint: `GET /health`
- Basic service identity endpoint: `GET /`
- Structured request logging with authorization and cookie redaction
- Docker build for later deployment

This is an initial foundation, not a production game backend. Authentication, player profiles, matchmaking, PostgreSQL persistence, rate limiting, and dedicated match servers are not implemented yet.

## Requirements

- Node.js 22 or newer
- npm

## Local development

```sh
cd backend
npm install
cp .env.example .env
npm run dev
```

Check the service:

```sh
curl http://localhost:8080/health
```

## Production build

```sh
npm install
npm run build
npm start
```

## Deployment policy

The intended primary match region is Kathmandu, Nepal. The API must not claim to be hosted in Nepal until it is deployed and verified in a Nepal-based data center. GitHub Actions is used for source validation and builds; it is not a persistent multiplayer host.

Never commit real credentials, database passwords, signing keys, or production tokens.
