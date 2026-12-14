# CineTrack: Movie & TV Tracker Database

A Letterboxd-style database for tracking movies and TV shows: members log what they watch, rate and review titles, keep a watchlist and follow each other. Built on **PostgreSQL** (Supabase) as a team project for CS340 Database Systems at Prince Sultan University (Fall 2026).

## What's in it

- **14 tables** mapped from an EER model and normalized to **BCNF**
- Keys, foreign keys with `CASCADE` / `RESTRICT` delete rules, and `CHECK` constraints for every business rule that a constraint can express
- **PL/pgSQL triggers** for the rules a constraint can't express:
  - a title is a movie or a TV show, never both and never neither
  - every title has at least one genre
  - every person has at least one credit
  - a watch date can't be in the future
  - passwords must be stored as PBKDF2 hashes, never plain text
- Indexes on foreign keys and row level security for the Supabase API
- **248 rows** of sample data (real films, shows and people; made-up members)
- **20 SQL queries**: joins, outer joins, `GROUP BY` / `HAVING`, correlated subqueries, `NOT EXISTS`, and single-row functions

## Files

| File | What it does |
|---|---|
| `sql/01_cinetrack_schema.sql` | Creates the tables, constraints, triggers, indexes and security. Safe to re-run. |
| `sql/02_cinetrack_data.sql` | Loads the sample data in one transaction |
| `sql/03_queries.sql` | The 20 Phase 5 queries |
| `sql/04_password_trigger.sql` | Trigger SR1, which rejects any password that isn't a proper hash |

## Run it

On PostgreSQL 15 or newer, or in the Supabase SQL Editor:

```bash
psql -d cinetrack -f sql/01_cinetrack_schema.sql
psql -d cinetrack -f sql/02_cinetrack_data.sql
psql -d cinetrack -f sql/03_queries.sql
```

## Tables

`member`, `title`, `movie`, `tv_show`, `season`, `episode`, `genre`, `title_genre`, `person`, `credit`, `review`, `watch`, `watchlist`, `follow`

The team also built a Spring Boot website on top of this database, with password hashing in Java. That code is kept in a separate repository.
