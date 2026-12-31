import Fastify, { type FastifyRequest } from "fastify";
import rateLimit from "@fastify/rate-limit";
import { createHmac, randomBytes, randomUUID, scryptSync, timingSafeEqual } from "node:crypto";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import pg from "pg";

const { Pool } = pg;
const app = Fastify({
  logger: {
    level: process.env.NODE_ENV === "production" ? "info" : "debug",
    redact: ["req.headers.authorization", "req.headers.cookie", "req.body.password"]
  },
  trustProxy: false,
  bodyLimit: 16 * 1024
});

const port = Number.parseInt(process.env.PORT ?? "8080", 10);
const host = process.env.HOST ?? "0.0.0.0";
const region = process.env.SERVER_REGION ?? "unconfigured";
const databaseUrl = process.env.DATABASE_URL;
const jwtSecret = process.env.JWT_SECRET ?? "";
const tokenTtlSeconds = 60 * 60 * 24;
const pool = databaseUrl ? new Pool({
  connectionString: databaseUrl,
  ssl: process.env.DATABASE_SSL === "true" ? { rejectUnauthorized: true } : undefined,
  max: 10,
  idleTimeoutMillis: 30_000,
  connectionTimeoutMillis: 5_000
}) : null;

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error("PORT must be a valid TCP port.");
}

await app.register(rateLimit, { global: true, max: 120, timeWindow: "1 minute" });

type AuthUser = { id: string; username: string };
type AuthRequest = FastifyRequest & { authUser?: AuthUser };

function databaseRequired(): pg.Pool {
  if (!pool) throw Object.assign(new Error("Database is not configured."), { statusCode: 503 });
  return pool;
}

function hashPassword(password: string): string {
  const salt = randomBytes(16);
  const derived = scryptSync(password, salt, 64);
  return `scrypt:${salt.toString("hex")}:${derived.toString("hex")}`;
}

function verifyPassword(password: string, stored: string): boolean {
  const parts = stored.split(":");
  if (parts.length !== 3 || parts[0] !== "scrypt") return false;
  try {
    const expected = Buffer.from(parts[2]!, "hex");
    const actual = scryptSync(password, Buffer.from(parts[1]!, "hex"), expected.length);
    return expected.length === actual.length && timingSafeEqual(expected, actual);
  } catch {
    return false;
  }
}

function signToken(user: AuthUser): string {
  if (jwtSecret.length < 32) throw Object.assign(new Error("JWT_SECRET must contain at least 32 characters."), { statusCode: 503 });
  const now = Math.floor(Date.now() / 1000);
  const encode = (value: object) => Buffer.from(JSON.stringify(value)).toString("base64url");
  const header = encode({ alg: "HS256", typ: "JWT" });
  const payload = encode({ sub: user.id, username: user.username, iat: now, exp: now + tokenTtlSeconds });
  const unsigned = `${header}.${payload}`;
  const signature = createHmac("sha256", jwtSecret).update(unsigned).digest("base64url");
  return `${unsigned}.${signature}`;
}

function authenticate(request: AuthRequest): AuthUser {
  const token = request.headers.authorization?.match(/^Bearer ([^ ]+)$/)?.[1];
  if (!token || jwtSecret.length < 32) throw Object.assign(new Error("Valid bearer token required."), { statusCode: 401 });
  const parts = token.split(".");
  if (parts.length !== 3) throw Object.assign(new Error("Invalid token."), { statusCode: 401 });
  const unsigned = `${parts[0]}.${parts[1]}`;
  const expected = createHmac("sha256", jwtSecret).update(unsigned).digest();
  const supplied = Buffer.from(parts[2]!, "base64url");
  if (expected.length !== supplied.length || !timingSafeEqual(expected, supplied)) {
    throw Object.assign(new Error("Invalid token."), { statusCode: 401 });
  }
  try {
    const payload = JSON.parse(Buffer.from(parts[1]!, "base64url").toString("utf8")) as {
      sub?: string; username?: string; exp?: number;
    };
    if (!payload.sub || !payload.username || !payload.exp || payload.exp <= Math.floor(Date.now() / 1000)) {
      throw new Error("expired");
    }
    return { id: payload.sub, username: payload.username };
  } catch {
    throw Object.assign(new Error("Expired or invalid token."), { statusCode: 401 });
  }
}

app.setErrorHandler((error, _request, reply) => {
  const status = (error as { statusCode?: number }).statusCode;
  if (status && status >= 400 && status < 500) {
    void reply.code(status).send({ error: error instanceof Error ? error.message : "Request failed." });
    return;
  }
  app.log.error(error);
  void reply.code(500).send({ error: "Internal server error." });
});

app.get("/health", async () => ({
  status: "ok",
  service: "royal-gorkha-battle-api",
  database: pool ? "configured" : "not_configured",
  region,
  timestamp: new Date().toISOString()
}));

app.get("/", async () => ({
  name: "ROYAL GORKHA BATTLE API",
  version: "0.2.0",
  endpoints: ["/health", "/v1/auth/register", "/v1/auth/login", "/v1/me", "/v1/friends", "/v1/matchmaking/queue"]
}));

app.post<{ Body: { username: string; password: string; displayName?: string } }>("/v1/auth/register", {
  config: { rateLimit: { max: 8, timeWindow: "15 minutes" } }
}, async (request, reply) => {
  const db = databaseRequired();
  const { username, password, displayName } = request.body ?? {};
  if (typeof username !== "string" || !/^[A-Za-z0-9_]{3,20}$/.test(username)) {
    return reply.code(400).send({ error: "Username must be 3-20 letters, numbers or underscores." });
  }
  if (typeof password !== "string" || password.length < 10 || password.length > 128) {
    return reply.code(400).send({ error: "Password must be 10-128 characters." });
  }
  const name = typeof displayName === "string" ? displayName.trim().slice(0, 32) : username;
  if (!name) return reply.code(400).send({ error: "Display name is required." });
  const client = await db.connect();
  try {
    await client.query("BEGIN");
    const id = randomUUID();
    await client.query(
      "INSERT INTO players (id, username, password_hash) VALUES ($1, $2, $3)",
      [id, username, hashPassword(password)]
    );
    await client.query(
      "INSERT INTO player_profiles (player_id, display_name) VALUES ($1, $2)",
      [id, name]
    );
    await client.query("INSERT INTO player_statistics (player_id) VALUES ($1)", [id]);
    await client.query("COMMIT");
    const user = { id, username };
    return reply.code(201).send({ user: { ...user, displayName: name }, accessToken: signToken(user), expiresIn: tokenTtlSeconds });
  } catch (error) {
    await client.query("ROLLBACK");
    if ((error as { code?: string }).code === "23505") return reply.code(409).send({ error: "Username is already registered." });
    throw error;
  } finally {
    client.release();
  }
});

app.post<{ Body: { username: string; password: string } }>("/v1/auth/login", {
  config: { rateLimit: { max: 8, timeWindow: "15 minutes" } }
}, async (request, reply) => {
  const db = databaseRequired();
  const { username, password } = request.body ?? {};
  if (typeof username !== "string" || typeof password !== "string") {
    return reply.code(400).send({ error: "Username and password are required." });
  }
  const result = await db.query(
    "SELECT p.id, p.username, p.password_hash, p.status, pr.display_name FROM players p JOIN player_profiles pr ON pr.player_id = p.id WHERE p.username = $1",
    [username]
  );
  const row = result.rows[0] as { id: string; username: string; password_hash: string | null; status: string; display_name: string } | undefined;
  if (!row?.password_hash || !verifyPassword(password, row.password_hash) || row.status !== "active") {
    return reply.code(401).send({ error: "Invalid username or password." });
  }
  const user = { id: row.id, username: row.username };
  return { user: { ...user, displayName: row.display_name }, accessToken: signToken(user), expiresIn: tokenTtlSeconds };
});

app.get("/v1/me", async (request) => {
  const user = authenticate(request as AuthRequest);
  const result = await databaseRequired().query(
    "SELECT p.username, pr.display_name, pr.avatar_key, pr.level, pr.experience, ps.matches_played, ps.wins FROM players p JOIN player_profiles pr ON pr.player_id = p.id LEFT JOIN player_statistics ps ON ps.player_id = p.id WHERE p.id = $1 AND p.status = 'active'",
    [user.id]
  );
  if (!result.rows[0]) throw Object.assign(new Error("Player not found."), { statusCode: 404 });
  return { user: result.rows[0] };
});

app.get("/v1/friends", async (request) => {
  const user = authenticate(request as AuthRequest);
  const result = await databaseRequired().query(
    `SELECT p.id, p.username, pr.display_name, f.created_at
     FROM friendships f JOIN players p ON p.id = CASE WHEN f.player_id = $1 THEN f.friend_id ELSE f.player_id END
     JOIN player_profiles pr ON pr.player_id = p.id
     WHERE (f.player_id = $1 OR f.friend_id = $1) AND p.status = 'active'
     ORDER BY pr.display_name`,
    [user.id]
  );
  return { friends: result.rows };
});

app.get("/v1/friends/requests", async (request) => {
  const user = authenticate(request as AuthRequest);
  const result = await databaseRequired().query(
    `SELECT p.id, p.username, pr.display_name, fr.created_at
     FROM friend_requests fr
     JOIN players p ON p.id = fr.sender_id
     JOIN player_profiles pr ON pr.player_id = p.id
     WHERE fr.receiver_id = $1 AND p.status = 'active'
     ORDER BY fr.created_at DESC`,
    [user.id]
  );
  return { requests: result.rows };
});

app.post<{ Body: { username: string } }>("/v1/friends/requests", async (request, reply) => {
  const user = authenticate(request as AuthRequest);
  const username = request.body?.username;
  if (typeof username !== "string" || username === user.username) return reply.code(400).send({ error: "A different player's username is required." });
  const db = databaseRequired();
  const target = await db.query("SELECT id FROM players WHERE username = $1 AND status = 'active'", [username]);
  if (!target.rows[0]) return reply.code(404).send({ error: "Player not found." });
  const targetId = (target.rows[0] as { id: string }).id;
  try {
    await db.query(
      "INSERT INTO friend_requests (sender_id, receiver_id) VALUES ($1, $2) ON CONFLICT (sender_id, receiver_id) DO UPDATE SET created_at = now()",
      [user.id, targetId]
    );
  } catch (error) {
    if ((error as { code?: string }).code === "23505") return reply.code(409).send({ error: "Friendship or request already exists." });
    throw error;
  }
  return reply.code(202).send({ status: "request_sent" });
});

app.post<{ Params: { playerId: string } }>("/v1/friends/requests/:playerId/accept", async (request, reply) => {
  const user = authenticate(request as AuthRequest);
  const db = databaseRequired();
  const client = await db.connect();
  try {
    await client.query("BEGIN");
    const pending = await client.query(
      "DELETE FROM friend_requests WHERE sender_id = $1 AND receiver_id = $2 RETURNING sender_id",
      [request.params.playerId, user.id]
    );
    if (pending.rowCount !== 1) {
      await client.query("ROLLBACK");
      return reply.code(404).send({ error: "Pending friend request not found." });
    }
    await client.query(
      "INSERT INTO friendships (player_id, friend_id) VALUES ($1, $2) ON CONFLICT DO NOTHING",
      [user.id, request.params.playerId]
    );
    await client.query("COMMIT");
    return { status: "friends" };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
});

app.post<{ Body: { mode: "solo" | "duo" | "squad"; region?: string } }>("/v1/matchmaking/queue", async (request, reply) => {
  const user = authenticate(request as AuthRequest);
  const { mode, region: requestedRegion } = request.body ?? {};
  if (mode !== "solo" && mode !== "duo" && mode !== "squad") return reply.code(400).send({ error: "Mode must be solo, duo or squad." });
  const regionCode = typeof requestedRegion === "string" && /^[a-z0-9-]{2,16}$/i.test(requestedRegion)
    ? requestedRegion.toLowerCase() : "unassigned";
  const db = databaseRequired();
  const result = await db.query(
    `INSERT INTO matchmaking_queue (player_id, mode, region_code)
     VALUES ($1, $2, $3)
     ON CONFLICT (player_id) DO UPDATE SET mode = EXCLUDED.mode, region_code = EXCLUDED.region_code, queued_at = now()
     RETURNING player_id, mode, region_code, queued_at`,
    [user.id, mode, regionCode]
  );
  return reply.code(202).send({ queue: result.rows[0], status: "queued", note: "Queue persistence is active; a match allocator and deployed game server are still required." });
});

app.delete("/v1/matchmaking/queue", async (request) => {
  const user = authenticate(request as AuthRequest);
  await databaseRequired().query("DELETE FROM matchmaking_queue WHERE player_id = $1", [user.id]);
  return { status: "left_queue" };
});

app.get("/v1/matchmaking/queue", async (request) => {
  const user = authenticate(request as AuthRequest);
  const result = await databaseRequired().query(
    "SELECT mode, region_code, queued_at FROM matchmaking_queue WHERE player_id = $1",
    [user.id]
  );
  return { queue: result.rows[0] ?? null };
});

if (pool) {
  try {
    await pool.query(`CREATE TABLE IF NOT EXISTS schema_migrations (
      version VARCHAR(120) PRIMARY KEY,
      applied_at TIMESTAMPTZ NOT NULL DEFAULT now()
    )`);
    for (const migrationFile of ["001_initial_schema.sql", "002_social_matchmaking.sql"]) {
      const alreadyApplied = await pool.query(
        "SELECT 1 FROM schema_migrations WHERE version = $1",
        [migrationFile]
      );
      if (alreadyApplied.rowCount) continue;
      const migrationPath = fileURLToPath(new URL(`../db/migrations/${migrationFile}`, import.meta.url));
      const sql = await readFile(migrationPath, "utf8");
      const client = await pool.connect();
      try {
        await client.query("BEGIN");
        await client.query(sql);
        await client.query("INSERT INTO schema_migrations (version) VALUES ($1)", [migrationFile]);
        await client.query("COMMIT");
        app.log.info({ migration: migrationFile }, "Database migration applied");
      } catch (error) {
        await client.query("ROLLBACK");
        throw error;
      } finally {
        client.release();
      }
    }
    app.log.info("Database migrations are up to date.");
  } catch (error) {
    app.log.error(error, "Database initialization failed");
    process.exit(1);
  }
}

app.addHook("onClose", async () => {
  if (pool) await pool.end();
});

const shutdown = async (signal: string): Promise<void> => {
  app.log.info({ signal }, "Shutdown signal received");
  try {
    await app.close();
    process.exit(0);
  } catch (error) {
    app.log.error(error, "Graceful shutdown failed");
    process.exit(1);
  }
};
process.once("SIGINT", () => void shutdown("SIGINT"));
process.once("SIGTERM", () => void shutdown("SIGTERM"));

try {
  await app.listen({ host, port });
} catch (error) {
  app.log.error(error, "API failed to start");
  process.exit(1);
}
