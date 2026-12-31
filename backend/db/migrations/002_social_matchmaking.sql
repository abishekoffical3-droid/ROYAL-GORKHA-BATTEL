-- ROYAL GORKHA BATTLE social and matchmaking tables.
-- Core player, profile, match and inventory tables are created by 001_initial_schema.sql.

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
