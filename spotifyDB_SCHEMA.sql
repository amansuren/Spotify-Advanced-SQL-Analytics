
DROP TABLE IF EXISTS staging_music_data CASCADE;
DROP TABLE IF EXISTS platform_metrics CASCADE;
DROP TABLE IF EXISTS audio_features CASCADE;
DROP TABLE IF EXISTS tracks CASCADE;
DROP TABLE IF EXISTS albums CASCADE;
DROP TABLE IF EXISTS artists CASCADE;

-- SCHEMA --
-- create staging table

CREATE TABLE staging_music_data (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

-- LOAD CSV
COPY staging_music_data
FROM 'F:\Datasets\spotfiy_db\cleaned_dataset.csv'  -- path of you csv file
DELIMITER ','
CSV HEADER;

-- 1. Artists Table
CREATE TABLE artists (
    artist_id SERIAL PRIMARY KEY,
    artist_name VARCHAR(255) NOT NULL UNIQUE
);

INSERT INTO artists (artist_name)
SELECT DISTINCT artist
FROM staging_music_data
WHERE artist IS NOT NULL;

-- 2. Albums Table
CREATE TABLE albums (
    album_id SERIAL PRIMARY KEY,
    album_name VARCHAR(255),
    album_type VARCHAR(50),
    artist_id INT,
    FOREIGN KEY (artist_id) REFERENCES artists(artist_id)
);

INSERT INTO albums (album_name, album_type, artist_id)
SELECT DISTINCT 
    s.album,
    s.album_type,
    a.artist_id
FROM staging_music_data s
JOIN artists a 
ON s.artist = a.artist_name;

-- 3. Tracks Table

CREATE TABLE tracks (
    track_id SERIAL PRIMARY KEY,
    track_name VARCHAR(255),
    album_id INT,
    duration_min FLOAT,
    FOREIGN KEY (album_id) REFERENCES albums(album_id)
);

INSERT INTO tracks (track_name, album_id, duration_min)
SELECT DISTINCT
    s.track,
    al.album_id,
    s.duration_min
FROM staging_music_data s
JOIN albums al 
ON s.album = al.album_name;

-- 4. Audio Features Table
CREATE TABLE audio_features (
    feature_id SERIAL PRIMARY KEY,
    track_id INT,
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    energy_liveness FLOAT,
    FOREIGN KEY (track_id) REFERENCES tracks(track_id)
);

INSERT INTO audio_features (
    track_id, danceability, energy, loudness, speechiness,
    acousticness, instrumentalness, liveness, valence, tempo, energy_liveness
)
SELECT 
    t.track_id,
    s.danceability,
    s.energy,
    s.loudness,
    s.speechiness,
    s.acousticness,
    s.instrumentalness,
    s.liveness,
    s.valence,
    s.tempo,
	s.energy_liveness
FROM staging_music_data s
JOIN tracks t 
ON s.track = t.track_name;

-- 5. Platform Metrics Table
CREATE TABLE platform_metrics (
    metric_id SERIAL PRIMARY KEY,
    track_id INT,
    platform VARCHAR(50),  -- Spotify / YouTube
    views BIGINT,
    likes BIGINT,
    comments BIGINT,
    streams BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    most_played_on VARCHAR(50),
    channel VARCHAR(255),
    FOREIGN KEY (track_id) REFERENCES tracks(track_id)
);

INSERT INTO platform_metrics (
    track_id, platform, views, likes, comments, streams,
    licensed, official_video, most_played_on, channel
)
SELECT 
    t.track_id,
    COALESCE(s.most_played_on, 'Unknown'),
    s.views,
    s.likes,
    s.comments,
    s.stream,
    s.licensed,
    s.official_video,
    s.most_played_on,
    s.channel
FROM staging_music_data s
JOIN tracks t 
  ON s.track = t.track_name;
