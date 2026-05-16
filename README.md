# 🎵 Spotify Streaming Analytics — SQL Portfolio Project

> **Role:** aspiring product analyst
> **Dataset:** Spotify Top Tracks & Artist Streaming Data (2023)
> **Tools:** SQL (PostgreSQL / SQLite), Data Visualization
> **Focus:** Business Insights · Revenue Analysis · User Behavior

---

## 📌 Project Overview

This project simulates a real-world data analytics task inside Spotify's growth and A&R (Artists & Repertoire) teams. Using structured streaming data across tracks, artists, and user listening sessions, I wrote 10 SQL queries that answer concrete business questions — from identifying underperforming markets to predicting which audio features drive hit songs.

**The goal:** Turn raw streaming data into actionable decisions that could influence marketing budgets, artist contracts, and product features.

---

## 🗂️ Dataset Schema

tracks (track_id, track_name, artist_name, album_name, release_year, streams, danceability, energy, valence, tempo, duration_ms, explicit, genre, market)

artists (artist_id, artist_name, monthly_listeners, followers, genre, country)

user_plays (play_id, user_id, track_id, played_at, country, device_type)

---

## 🔍 Business Questions Answered

| # | Question | Key Finding |
|---|----------|-------------|
| 1 | Which tracks drive the most streaming revenue? | Top 1% of tracks = ~30% of all streams |
| 2 | Which genres outperform in danceability + volume? | Latin leads danceability; Pop leads raw streams |
| 3 | Which artists convert followers into streams most efficiently? | Mid-tier artists (10M–50M) often have higher stream/follower ratios |
| 4 | Are older catalog tracks still relevant? | ~40% of streams come from pre-2022 releases |
| 5 | What audio features predict a hit? | Danceability >0.7 + Energy 0.5–0.75 = optimal zone |
| 6 | When and how are users listening? | Mobile peaks 7–9 AM and 5–8 PM; Desktop during work hours |
| 7 | Which markets are underserved? | Several mid-size markets show high engagement but low user penetration |
| 8 | Does explicit content affect performance? | +23% avg streams for explicit Hip-Hop; minimal gap in Pop |
| 9 | What emotional quadrant drives replays? | High valence + high danceability = highest avg streams |
| 10 | Which artists show declining engagement? | Year-over-year trend model flags at-risk artists for A&R review |

---

## 💡 Key Business Insights & Recommendations

### 1. The Superstar Concentration Problem
The top 1% of tracks drive nearly 30% of total streams. Spotify should double down on playlist placement strategy for emerging artists to reduce over-dependence on a small catalog.

### 2. The Mid-Tier Artist Opportunity
Artists with 10M–50M followers show the highest stream-per-follower efficiency. These artists are underinvested in marketing relative to their ROI potential.

### 3. Catalog Value is Underestimated
40% of streams go to tracks released before 2022. Spotify's Throwback and Nostalgia playlist products have a strong data case for expansion.

### 4. Audio Feature Recipe for a Hit
Tracks landing in the High Danceability (>0.7) + Mid Energy (0.5–0.75) bucket average 2.3x more streams than other combinations.

### 5. Market Expansion Signal
Several markets show high plays-per-user but low total user base — indicating strong organic demand but limited market penetration.

---

## 🛠️ Skills Demonstrated

- SQL Window Functions — RANK(), SUM() OVER(), PARTITION BY
- CTEs — Multi-step logic with WITH clauses
- Aggregation and Grouping — GROUP BY, HAVING, bucketing with CASE WHEN
- Joins — Multi-table analysis across tracks, artists, and user data
- Business Thinking — Translating data patterns into actionable recommendations

---

## 🚀 How to Run

1. Clone the repo: git clone https://github.com/rayxoCODE19/spotify-sql-analytics.git
2. Open spotify_analysis.sql in any SQL editor
3. Run queries individually or all at once

---

This project uses a simulated/public dataset for portfolio purposes. No proprietary Spotify data was used.
