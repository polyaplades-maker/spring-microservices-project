-- Run this file ONCE against the Render database music_platform.
-- Unlike 00_create_databases.sql, this script does not create/drop databases.
-- All four services share one database; table names are distinct.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- USER SERVICE
CREATE TABLE IF NOT EXISTS users (
    id           BIGSERIAL PRIMARY KEY,
    username     VARCHAR(50)  NOT NULL UNIQUE,
    password     VARCHAR(100) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    role         VARCHAR(20)  NOT NULL DEFAULT 'USER' CHECK (role IN ('USER', 'ARTIST', 'ADMIN')),
    created_at   TIMESTAMP    NOT NULL DEFAULT now()
);
INSERT INTO users (username, password, display_name, role)
SELECT v.username, crypt(v.password, gen_salt('bf', 10)), v.display_name, v.role
FROM (VALUES
    ('user', 'user', 'Пользователь', 'USER'),
    ('artist', 'artist', 'CODE80', 'ARTIST'),
    ('admin', 'admin', 'Администратор', 'ADMIN')
) AS v(username, password, display_name, role)
WHERE NOT EXISTS (SELECT 1 FROM users u WHERE u.username = v.username);

-- CATALOG SERVICE
CREATE TABLE IF NOT EXISTS artists (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    genre VARCHAR(50) NOT NULL,
    country VARCHAR(50),
    user_id BIGINT UNIQUE
);
CREATE TABLE IF NOT EXISTS albums (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    release_year INT NOT NULL CHECK (release_year BETWEEN 1900 AND 2100),
    artist_id BIGINT NOT NULL REFERENCES artists (id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS tracks (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    duration_sec INT NOT NULL CHECK (duration_sec > 0),
    soundcloud_url VARCHAR(255),
    album_id BIGINT NOT NULL REFERENCES albums (id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_albums_artist ON albums (artist_id);
CREATE INDEX IF NOT EXISTS idx_tracks_album ON tracks (album_id);
INSERT INTO artists (name, genre, country, user_id)
SELECT v.name, v.genre, v.country, v.user_id FROM (VALUES
    ('CODE10', 'Хип-хоп', NULL::VARCHAR, NULL::BIGINT),
    ('CODE80', 'Хип-хоп', NULL::VARCHAR, 2::BIGINT)
) AS v(name, genre, country, user_id)
WHERE NOT EXISTS (SELECT 1 FROM artists a WHERE a.name = v.name);
INSERT INTO albums (title, release_year, artist_id)
SELECT v.title, 2024, a.id FROM (VALUES
    ('I Feel Like Dying', 'CODE10'), ('JUICE', 'CODE10'), ('Lamb', 'CODE10'),
    ('NewL', 'CODE80'), ('SummerLOVE', 'CODE80'), ('Blue', 'CODE80'), ('Champ', 'CODE80')
) AS v(title, artist_name) JOIN artists a ON a.name = v.artist_name
WHERE NOT EXISTS (SELECT 1 FROM albums al WHERE al.title = v.title);
INSERT INTO tracks (title, duration_sec, soundcloud_url, album_id)
SELECT v.title, v.duration_sec, v.soundcloud_url, al.id FROM (VALUES
    ('I Feel Like Dying', 107, 'https://soundcloud.com/code80-472176323/i-feel-like-dying'),
    ('JUICE', 157, 'https://soundcloud.com/yn8/code10juice'),
    ('Lamb', 108, 'https://soundcloud.com/s7a7ic/code10-lamb-og-version'),
    ('NewL', 145, 'https://soundcloud.com/prodam-last-475641358/code80-newl-3'),
    ('SummerLOVE', 180, 'https://soundcloud.com/1dead1/code10-summerlove'),
    ('Blue', 134, 'https://soundcloud.com/code80-472176323/blue-7'),
    ('Champ', 177, 'https://soundcloud.com/scalevillain/champ-hexd-ver')
) AS v(title, duration_sec, soundcloud_url)
JOIN albums al ON al.title = v.title
WHERE NOT EXISTS (SELECT 1 FROM tracks t WHERE t.title = v.title);

-- PLAYLIST SERVICE
CREATE TABLE IF NOT EXISTS playlists (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    user_id BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS playlist_tracks (
    id BIGSERIAL PRIMARY KEY,
    playlist_id BIGINT NOT NULL REFERENCES playlists (id) ON DELETE CASCADE,
    track_id BIGINT NOT NULL,
    added_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (playlist_id, track_id)
);
CREATE INDEX IF NOT EXISTS idx_playlists_user ON playlists (user_id);
INSERT INTO playlists (name, description, user_id)
SELECT v.name, v.description, 1 FROM (VALUES
    ('Мой вайб', 'Лучшее от CODE10 и CODE80'),
    ('На повторе', 'Слушаю каждый день')
) AS v(name, description)
WHERE NOT EXISTS (SELECT 1 FROM playlists p WHERE p.name = v.name AND p.user_id = 1);
INSERT INTO playlist_tracks (playlist_id, track_id)
SELECT p.id, v.track_id FROM (VALUES
    ('Мой вайб', 1), ('Мой вайб', 3), ('Мой вайб', 4), ('Мой вайб', 6),
    ('На повторе', 2), ('На повторе', 5), ('На повторе', 7)
) AS v(playlist_name, track_id) JOIN playlists p ON p.name = v.playlist_name AND p.user_id = 1
ON CONFLICT (playlist_id, track_id) DO NOTHING;

-- STREAMING SERVICE
CREATE TABLE IF NOT EXISTS listening_history (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    track_id BIGINT NOT NULL,
    played_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_history_user ON listening_history (user_id);
CREATE INDEX IF NOT EXISTS idx_history_track ON listening_history (track_id);
CREATE TABLE IF NOT EXISTS likes (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    track_id BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (user_id, track_id)
);
INSERT INTO listening_history (user_id, track_id, played_at)
SELECT v.user_id, v.track_id, now() - v.age FROM (VALUES
    (1, 1, interval '3 day'), (1, 4, interval '2 day'), (1, 1, interval '1 day'),
    (2, 5, interval '5 hour'), (2, 4, interval '2 hour'), (1, 7, interval '1 hour')
) AS v(user_id, track_id, age)
WHERE NOT EXISTS (SELECT 1 FROM listening_history h WHERE h.user_id = v.user_id AND h.track_id = v.track_id AND h.played_at > now() - interval '10 day');
INSERT INTO likes (user_id, track_id)
VALUES (1, 1), (1, 5), (2, 6)
ON CONFLICT (user_id, track_id) DO NOTHING;
