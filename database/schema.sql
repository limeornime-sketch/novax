-- ════════════════════════════════════════════════════════════════
--  NOVAX — PostgreSQL Schema v1.0 (20 Tables)
-- ════════════════════════════════════════════════════════════════
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100), bio TEXT,
    avatar_url VARCHAR(500), cover_url VARCHAR(500),
    status VARCHAR(20) DEFAULT 'OFFLINE' CHECK (status IN ('ONLINE','OFFLINE','BUSY','DND','INVISIBLE')),
    auth_provider VARCHAR(20) DEFAULT 'EMAIL',
    provider_id VARCHAR(255),
    is_verified BOOLEAN DEFAULT FALSE,
    is_2fa_enabled BOOLEAN DEFAULT FALSE,
    two_fa_secret VARCHAR(255),
    date_of_birth DATE, gender VARCHAR(20),
    is_banned BOOLEAN DEFAULT FALSE, ban_reason TEXT,
    follower_count INT DEFAULT 0, following_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(), updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_users_username ON users USING gin(username gin_trgm_ops);
CREATE INDEX idx_users_email    ON users(email);
CREATE INDEX idx_users_status   ON users(status) WHERE status = 'ONLINE';

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    is_revoked BOOLEAN DEFAULT FALSE,
    ip_address VARCHAR(45), user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    addressee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING','ACCEPTED','BLOCKED','DECLINED')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(requester_id, addressee_id), CHECK(requester_id <> addressee_id)
);
CREATE INDEX idx_friendship_req  ON friendships(requester_id, status);
CREATE INDEX idx_friendship_addr ON friendships(addressee_id, status);

CREATE TABLE posts (
    id UUID DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT, media_urls JSONB DEFAULT '[]',
    media_type VARCHAR(20) DEFAULT 'NONE',
    hashtags TEXT[] DEFAULT '{}', mentions TEXT[] DEFAULT '{}',
    likes_count INT DEFAULT 0, comments_count INT DEFAULT 0, shares_count INT DEFAULT 0,
    visibility VARCHAR(20) DEFAULT 'PUBLIC', is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
) PARTITION BY RANGE (created_at);
CREATE TABLE posts_default PARTITION OF posts DEFAULT;
CREATE INDEX idx_posts_user    ON posts(user_id, created_at DESC);
CREATE INDEX idx_posts_created ON posts(created_at DESC) WHERE is_deleted = FALSE;
CREATE INDEX idx_posts_hashtags ON posts USING gin(hashtags);

CREATE TABLE reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL CHECK (type IN ('LIKE','LOVE','HAHA','WOW','SAD','ANGRY')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(post_id, user_id)
);

CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES comments(id) ON DELETE CASCADE,
    content TEXT NOT NULL, likes_count INT DEFAULT 0,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_comments_post   ON comments(post_id, created_at DESC);
CREATE INDEX idx_comments_parent ON comments(parent_id) WHERE parent_id IS NOT NULL;

CREATE TABLE stories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    media_url VARCHAR(500) NOT NULL, media_type VARCHAR(20),
    thumbnail_url VARCHAR(500), caption TEXT,
    stickers JSONB DEFAULT '[]', text_overlays JSONB DEFAULT '[]',
    filter_type VARCHAR(50), viewers_count INT DEFAULT 0,
    expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '24 hours'),
    is_expired BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_stories_user   ON stories(user_id, created_at DESC);
CREATE INDEX idx_stories_active ON stories(expires_at) WHERE is_expired = FALSE;

CREATE TABLE story_views (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    story_id UUID NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
    viewer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    viewed_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(story_id, viewer_id)
);

CREATE TABLE chats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type VARCHAR(20) DEFAULT 'DIRECT' CHECK (type IN ('DIRECT','GROUP')),
    name VARCHAR(100), avatar_url VARCHAR(500),
    creator_id UUID REFERENCES users(id),
    last_message JSONB, unread_count INT DEFAULT 0,
    is_encrypted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE chat_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(20) DEFAULT 'MEMBER' CHECK (role IN ('OWNER','ADMIN','MEMBER')),
    is_muted BOOLEAN DEFAULT FALSE,
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(chat_id, user_id)
);
CREATE INDEX idx_chat_members_user ON chat_members(user_id);

CREATE TABLE servers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL, description TEXT,
    owner_id UUID NOT NULL REFERENCES users(id),
    avatar_url VARCHAR(500), banner_url VARCHAR(500),
    invite_code VARCHAR(20) UNIQUE NOT NULL DEFAULT UPPER(SUBSTR(MD5(RANDOM()::TEXT),1,8)),
    is_public BOOLEAN DEFAULT TRUE, member_count INT DEFAULT 1,
    is_verified BOOLEAN DEFAULT FALSE, boost_level INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE server_members (
    server_id UUID NOT NULL REFERENCES servers(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    nickname VARCHAR(100), message_count INT DEFAULT 0,
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY(server_id, user_id)
);

CREATE TABLE server_roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    server_id UUID NOT NULL REFERENCES servers(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL, color VARCHAR(20) DEFAULT '#99AAB5',
    permissions BIGINT DEFAULT 0, position INT DEFAULT 0,
    is_mentionable BOOLEAN DEFAULT TRUE
);

CREATE TABLE channels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    server_id UUID NOT NULL REFERENCES servers(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('TEXT','VOICE','ANNOUNCEMENT')),
    topic VARCHAR(1024), position INT DEFAULT 0,
    slowmode_sec INT DEFAULT 0, user_limit INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_channels_server ON channels(server_id, position);

CREATE TABLE snaps (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    media_url VARCHAR(500) NOT NULL, media_type VARCHAR(20),
    view_duration_sec INT DEFAULT 5 CHECK (view_duration_sec IN (1,3,5,10)),
    allow_replay BOOLEAN DEFAULT FALSE,
    is_viewed BOOLEAN DEFAULT FALSE, is_replayed BOOLEAN DEFAULT FALSE,
    screenshot_taken BOOLEAN DEFAULT FALSE,
    viewed_at TIMESTAMPTZ, expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_snaps_recipient ON snaps(recipient_id, is_viewed, created_at DESC);
CREATE INDEX idx_snaps_cleanup   ON snaps(expires_at) WHERE expires_at IS NOT NULL;

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    actor_id UUID REFERENCES users(id) ON DELETE SET NULL,
    type VARCHAR(50) NOT NULL, title VARCHAR(255), body TEXT,
    data JSONB DEFAULT '{}',
    is_read BOOLEAN DEFAULT FALSE, is_pushed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_notif_user   ON notifications(user_id, is_read, created_at DESC);
CREATE INDEX idx_notif_unread ON notifications(user_id) WHERE is_read = FALSE;

CREATE TABLE fcm_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token TEXT UNIQUE NOT NULL,
    device_type VARCHAR(20) DEFAULT 'ANDROID',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    balance DECIMAL(18,4) DEFAULT 0 CHECK (balance >= 0),
    total_earned DECIMAL(18,4) DEFAULT 0,
    currency VARCHAR(10) DEFAULT 'NOVAX_COIN',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE bookmarks (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY(user_id, post_id)
);

CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id UUID NOT NULL REFERENCES users(id),
    target_type VARCHAR(30) NOT NULL CHECK (target_type IN ('POST','COMMENT','MESSAGE','USER','SERVER')),
    target_id UUID NOT NULL, reason VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING','REVIEWED','RESOLVED','DISMISSED')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Triggers
CREATE OR REPLACE FUNCTION update_updated_at() RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_users_updated BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE OR REPLACE FUNCTION update_server_member_count() RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN UPDATE servers SET member_count = member_count + 1 WHERE id = NEW.server_id;
  ELSIF TG_OP = 'DELETE' THEN UPDATE servers SET member_count = GREATEST(member_count-1,0) WHERE id = OLD.server_id;
  END IF; RETURN NULL;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_server_count AFTER INSERT OR DELETE ON server_members FOR EACH ROW EXECUTE FUNCTION update_server_member_count();
