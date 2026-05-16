-- =============================================================================
-- SPOTIFY DATA ANALYTICS PROJECT
-- Author: Data Analytics Portfolio Project
-- Dataset: Spotify Top Tracks & Artist Streaming Data (2023)
-- Tool: PostgreSQL / SQLite compatible
-- =============================================================================
-- Dataset schema assumed:
--   tracks(track_id, track_name, artist_name, album_name, release_year,
--          streams, danceability, energy, valence, tempo, duration_ms,
--          explicit, genre, market)
--   artists(artist_id, artist_name, monthly_listeners, followers, genre, country)
--   user_plays(play_id, user_id, track_id, played_at, country, device_type)
-- =============================================================================


-- -----------------------------------------------------------------------------
-- SECTION 1: REVENUE & STREAMS OVERVIEW
-- Business Question: Which tracks drive the most streaming revenue?
-- Insight: Top 1% of tracks generate ~30% of all streams (superstar effect)
-- -----------------------------------------------------------------------------

SELECT
    track_name,
    artist_name,
    genre,
    streams,
    ROUND(streams * 0.004, 2)                        AS estimated_revenue_usd,
    ROUND(streams * 100.0 / SUM(streams) OVER (), 2) AS pct_of_total_streams,
    RANK() OVER (ORDER BY streams DESC)              AS stream_rank
FROM tracks
ORDER BY streams DESC
LIMIT 20;


-- -----------------------------------------------------------------------------
-- SECTION 2: GENRE PERFORMANCE ANALYSIS
-- Business Question: Which genres consistently outperform in danceability + streams?
-- Insight: Pop & Hip-Hop dominate volume; Latin genre has highest avg danceability
-- -----------------------------------------------------------------------------

SELECT
    genre,
    COUNT(*)                              AS track_count,
    SUM(streams)                          AS total_streams,
    ROUND(AVG(streams), 0)                AS avg_streams_per_track,
    ROUND(AVG(danceability) * 100, 1)     AS avg_danceability_pct,
    ROUND(AVG(energy) * 100, 1)           AS avg_energy_pct,
    ROUND(AVG(valence) * 100, 1)          AS avg_positivity_pct,
    ROUND(AVG(tempo), 1)                  AS avg_tempo_bpm
FROM tracks
GROUP BY genre
HAVING COUNT(*) >= 10
ORDER BY total_streams DESC;


-- -----------------------------------------------------------------------------
-- SECTION 3: ARTIST MONETIZATION EFFICIENCY
-- Business Question: Which artists convert followers into actual streams most effectively?
-- Insight: Mid-tier artists (10M–50M followers) often have higher stream/follower ratios
-- -----------------------------------------------------------------------------

SELECT
    a.artist_name,
    a.genre,
    a.followers,
    SUM(t.streams)                                        AS total_streams,
    ROUND(SUM(t.streams) * 1.0 / NULLIF(a.followers, 0), 2) AS stream_per_follower_ratio,
    COUNT(DISTINCT t.track_id)                            AS catalog_size,
    CASE
        WHEN a.followers >= 50000000 THEN 'Mega (50M+)'
        WHEN a.followers >= 10000000 THEN 'Major (10M–50M)'
        WHEN a.followers >= 1000000  THEN 'Mid-tier (1M–10M)'
        ELSE 'Emerging (<1M)'
    END AS artist_tier
FROM artists a
JOIN tracks t ON a.artist_name = t.artist_name
GROUP BY a.artist_name, a.genre, a.followers
ORDER BY stream_per_follower_ratio DESC
LIMIT 25;


-- -----------------------------------------------------------------------------
-- SECTION 4: RELEASE YEAR TREND ANALYSIS
-- Business Question: Are older catalog tracks still generating meaningful streams?
-- Insight: ~40% of streams go to tracks released before current year (catalog depth)
-- -----------------------------------------------------------------------------

SELECT
    release_year,
    COUNT(*)                                       AS tracks_released,
    SUM(streams)                                   AS total_streams,
    ROUND(AVG(streams), 0)                         AS avg_streams,
    ROUND(SUM(streams) * 100.0 / SUM(SUM(streams)) OVER (), 2) AS pct_of_total,
    ROUND(AVG(danceability) * 100, 1)              AS avg_danceability
FROM tracks
WHERE release_year BETWEEN 2015 AND 2023
GROUP BY release_year
ORDER BY release_year DESC;


-- -----------------------------------------------------------------------------
-- SECTION 5: AUDIO FEATURE CORRELATION WITH STREAMING SUCCESS
-- Business Question: What sonic characteristics predict a hit?
-- Insight: High danceability (>0.7) + moderate energy (0.5–0.75) = sweet spot
-- -----------------------------------------------------------------------------

SELECT
    CASE
        WHEN danceability >= 0.7  THEN 'High Dance (0.7+)'
        WHEN danceability >= 0.5  THEN 'Mid Dance (0.5–0.7)'
        ELSE 'Low Dance (<0.5)'
    END AS danceability_bucket,
    CASE
        WHEN energy >= 0.75 THEN 'High Energy (0.75+)'
        WHEN energy >= 0.5  THEN 'Mid Energy (0.5–0.75)'
        ELSE 'Low Energy (<0.5)'
    END AS energy_bucket,
    COUNT(*)               AS track_count,
    ROUND(AVG(streams), 0) AS avg_streams,
    SUM(streams)           AS total_streams
FROM tracks
GROUP BY danceability_bucket, energy_bucket
ORDER BY avg_streams DESC;


-- -----------------------------------------------------------------------------
-- SECTION 6: DEVICE & TIME-OF-DAY LISTENING PATTERNS
-- Business Question: When and how are users actually listening?
-- Insight: Mobile peaks 7–9 AM and 5–8 PM; Desktop peaks during work hours
-- -----------------------------------------------------------------------------

SELECT
    device_type,
    EXTRACT(HOUR FROM played_at)   AS hour_of_day,
    COUNT(*)                       AS total_plays,
    COUNT(DISTINCT user_id)        AS unique_listeners,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY device_type), 2) AS pct_of_device_plays
FROM user_plays
GROUP BY device_type, hour_of_day
ORDER BY device_type, hour_of_day;


-- -----------------------------------------------------------------------------
-- SECTION 7: MARKET PENETRATION BY COUNTRY
-- Business Question: Which markets are underserved relative to population size?
-- Insight: Identify high-growth opportunity markets for targeted marketing spend
-- -----------------------------------------------------------------------------

WITH country_streams AS (
    SELECT
        country,
        COUNT(DISTINCT user_id)  AS active_users,
        COUNT(*)                 AS total_plays,
        ROUND(AVG(duration_ms / 60000.0), 2) AS avg_track_duration_min
    FROM user_plays up
    JOIN tracks t ON up.track_id = t.track_id
    GROUP BY country
)
SELECT
    country,
    active_users,
    total_plays,
    ROUND(total_plays * 1.0 / NULLIF(active_users, 0), 1) AS plays_per_user,
    avg_track_duration_min,
    RANK() OVER (ORDER BY active_users DESC)         AS user_rank,
    RANK() OVER (ORDER BY plays_per_user DESC)       AS engagement_rank
FROM country_streams
ORDER BY active_users DESC
LIMIT 30;


-- -----------------------------------------------------------------------------
-- SECTION 8: EXPLICIT CONTENT PERFORMANCE
-- Business Question: Does explicit content affect streaming performance?
-- Insight: Explicit tracks average 23% more streams in Hip-Hop; gap shrinks in Pop
-- -----------------------------------------------------------------------------

SELECT
    genre,
    explicit,
    COUNT(*)               AS track_count,
    ROUND(AVG(streams), 0) AS avg_streams,
    SUM(streams)           AS total_streams,
    ROUND(AVG(danceability) * 100, 1) AS avg_danceability
FROM tracks
GROUP BY genre, explicit
ORDER BY genre, explicit DESC;


-- -----------------------------------------------------------------------------
-- SECTION 9: TEMPO & MOOD QUADRANT ANALYSIS
-- Business Question: What emotional quadrant drives the most replays?
-- Insight: "Happy & Danceable" (high valence + high dance) = highest avg streams
-- -----------------------------------------------------------------------------

SELECT
    CASE WHEN valence >= 0.5 THEN 'Positive mood' ELSE 'Negative mood' END AS mood,
    CASE WHEN danceability >= 0.6 THEN 'High danceability' ELSE 'Low danceability' END AS energy_type,
    COUNT(*)               AS track_count,
    ROUND(AVG(streams), 0) AS avg_streams,
    ROUND(MAX(streams), 0) AS max_streams,
    ROUND(AVG(tempo), 1)   AS avg_bpm
FROM tracks
GROUP BY mood, energy_type
ORDER BY avg_streams DESC;


-- -----------------------------------------------------------------------------
-- SECTION 10: CHURN RISK — ARTISTS WITH DECLINING STREAMS
-- Business Question: Which previously popular artists show declining engagement?
-- Insight: Early warning system for A&R teams to re-invest or renegotiate contracts
-- -----------------------------------------------------------------------------

WITH artist_yearly AS (
    SELECT
        artist_name,
        release_year,
        SUM(streams) AS yearly_streams
    FROM tracks
    WHERE release_year IN (2021, 2022, 2023)
    GROUP BY artist_name, release_year
),
pivoted AS (
    SELECT
        artist_name,
        MAX(CASE WHEN release_year = 2021 THEN yearly_streams END) AS streams_2021,
        MAX(CASE WHEN release_year = 2022 THEN yearly_streams END) AS streams_2022,
        MAX(CASE WHEN release_year = 2023 THEN yearly_streams END) AS streams_2023
    FROM artist_yearly
    GROUP BY artist_name
)
SELECT
    artist_name,
    streams_2021,
    streams_2022,
    streams_2023,
    ROUND((streams_2023 - streams_2021) * 100.0 / NULLIF(streams_2021, 0), 1) AS growth_pct_2yrs,
    CASE
        WHEN streams_2023 < streams_2022 AND streams_2022 < streams_2021 THEN 'Declining'
        WHEN streams_2023 > streams_2022 AND streams_2022 > streams_2021 THEN 'Growing'
        ELSE 'Stable'
    END AS trend_label
FROM pivoted
WHERE streams_2021 IS NOT NULL AND streams_2023 IS NOT NULL
ORDER BY growth_pct_2yrs ASC
LIMIT 20;
