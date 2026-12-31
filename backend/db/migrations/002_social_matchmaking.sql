-- ROYAL GORKHA BATTLE PostgreSQL schema.
-- Applied automatically by the API on startup. Keep migrations idempotent.

CREATE TABLE IF NOT EXISTS players (
  id UUID PRIMARY KEY,
  username VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(254) UNIQUE,
  password_hash TEXT,
  status VARCHAR(16) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'suspended', 'deleted')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (username ~ '^[A-Za-z0-9_]{3,20}$')
);

CREATE TABLE IF NOT EXISTS player_profiles (
  player_id UUID PRIMARY KEY REFERENCES players(id) ON DELETE CASCADE,
  display_name VARCHAR(32) NOT NULL,
  avatar_key VARCHAR(80) NOT NULL DEFAULT 'default',
  level INTEGER NOT NULL DEFAULT 1 CHECK (level >= 1),
  experience BIGINT NOT NULL DEFAULT 0 CHECK (experience >= 0),
  country_code CHAR(2),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS player_sessions (
  id UUID PRIMARY KEY,
  player_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  refresh_token_hash TEXT NOT NULL UNIQUE,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_player_sessions_player ON player_sessions(player_id);
CREATE INDEX IF NOT EXISTS idx_player_sessions_expiry ON player_sessions(expires_at);

CREATE TABLE IF NOT EXISTS game_matches (
  id UUID PRIMARY KEY,
  region_code VARCHAR(16) NOT NULL DEFAULT 'unassigned',
  mode VARCHAR(12) NOT NULL CHECK (mode IN ('solo', 'duo', 'squad')),
  status VARCHAR(16) NOT NULL CHECK (status IN ('queued', 'starting', 'active', 'finished', 'cancelled')),
  server_address TEXT,
  server_port INTEGER CHECK (server_port BETWEEN 1 AND 65535),
  max_players SMALLINT NOT NULL DEFAULT 48 CHECK (max_players BETWEEN 2 AND 100),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at TIMESTAMPTZ,
  finished_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_game_matches_queue ON game_matches(status, mode, region_code, created_at);

CREATE TABLE IF NOT EXISTS match_participants (
  match_id UUID NOT NULL REFERENCES game_matches(id) ON DELETE CASCADE,
  player_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  team_number SMALLINT,
  placement SMALLINT CHECK (placement IS NULL OR placement > 0),
  eliminations SMALLINT NOT NULL DEFAULT 0 CHECK (eliminations >= 0),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (match_id, player_id)
);
CREATE INDEX IF NOT EXISTS idx_match_participants_player ON match_participants(player_id, joined_at DESC);

CREATE TABLE IF NOT EXISTS inventory_catalog (
  item_key VARCHAR(64) PRIMARY KEY,
  category VARCHAR(24) NOT NULL CHECK (category IN ('weapon', 'ammo', 'healing', 'armor', 'cosmetic', 'utility')),
  display_name VARCHAR(80) NOT NULL,
  enabled BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS player_inventory (
  player_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  item_key VARCHAR(64) NOT NULL REFERENCES inventory_catalog(item_key),
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity >= 0),
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (player_id, item_key)
);

CREATE TABLE IF NOT EXISTS player_statistics (
  player_id UUID PRIMARY KEY REFERENCES players(id) ON DELETE CASCADE,
  matches_played INTEGER NOT NULL DEFAULT 0 CHECK (matches_played >= 0),
  wins INTEGER NOT NULL DEFAULT 0 CHECK (wins >= 0),
  eliminations INTEGER NOT NULL DEFAULT 0 CHECK (eliminations >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (wins <= matches_played)
);

CREATE TABLE IF NOT EXISTS audit_events (
  id BIGSERIAL PRIMARY KEY,
  actor_player_id UUID REFERENCES players(id) ON DELETE SET NULL,
  event_type VARCHAR(64) NOT NULL,
  target_id UUID,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_audit_events_created ON audit_events(created_at DESC);

CREATE TABLE IF NOT EXISTS friend_requests (
  sender_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  receiver_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (sender_id, receiver_id),
  CHECK (sender_id <> receiver_id)
);
CREATE INDEX IF NOT EXISTS idx_friend_requests_receiver ON friend_requests(receiver_id, created_at);

CREATE TABLE IF NOT EXISTS friendships (
  player_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  friend_id UUID NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (player_id, friend_id),
  CHECK (player_id <> friend_id)
);

CREATE TABLE IF NOT EXISTS matchmaking_queue (
  player_id UUID PRIMARY KEY REFERENCES players(id) ON DELETE CASCADE,
  mode VARCHAR(12) NOT NULL CHECK (mode IN ('solo', 'duo', 'squad')),
  region_code VARCHAR(16) NOT NULL DEFAULT 'unassigned',
  queued_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_matchmaking_queue_lookup ON matchmaking_queue(mode, region_code, queued_at);
