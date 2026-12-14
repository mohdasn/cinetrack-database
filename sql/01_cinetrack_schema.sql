-- =====================================================================
-- CS 340 Course Project | Phase 4 - Database Implementation
-- Project : Movie & TV Tracker (Letterboxd-style)
-- Script : 01_cinetrack_schema.sql (tables, constraints, triggers, security)
-- DBMS    : PostgreSQL 15+ (Supabase) - run in the Supabase SQL Editor
-- Source : Phase 2 data dictionary / Phase 3 final schema (14 tables, BCNF)
-- =====================================================================
-- Safe to re-run: everything is dropped first, then recreated.

DROP TABLE IF EXISTS
    follow, watchlist, watch, review, credit, title_genre,
    episode, season, tv_show, movie, person, genre, title, member
CASCADE;

DROP FUNCTION IF EXISTS
    fn_title_disjoint(), fn_title_has_subtype(), fn_title_has_genre(),
    fn_person_has_credit(), fn_watch_not_future()
CASCADE;

-- ---------------------------------------------------------------------
-- 1. TABLES (parents first, then the tables that reference them)
-- ---------------------------------------------------------------------

CREATE TABLE member (
    member_id     INTEGER GENERATED ALWAYS AS IDENTITY,
    username      VARCHAR(30) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(50) NOT NULL,
    bio           VARCHAR(500),
    country       VARCHAR(60),
    join_date     DATE          NOT NULL,
    CONSTRAINT pk_member           PRIMARY KEY (member_id),
    CONSTRAINT uq_member_username UNIQUE (username),                -- BR1
    CONSTRAINT uq_member_email     UNIQUE (email)                   -- BR1
);

CREATE TABLE title (
    title_id          INTEGER GENERATED ALWAYS AS IDENTITY,
    title_name        VARCHAR(150) NOT NULL,
    release_year      INTEGER       NOT NULL,
    synopsis          VARCHAR(1000),
    original_language VARCHAR(40) NOT NULL,
    age_rating        VARCHAR(10),
    poster_url        VARCHAR(255),
    CONSTRAINT pk_title PRIMARY KEY (title_id),
    CONSTRAINT ck_title_release_year CHECK (release_year BETWEEN 1888 AND
2100)
);

CREATE TABLE movie (
    title_id         INTEGER NOT NULL,
    runtime_minutes INTEGER NOT NULL,
    CONSTRAINT pk_movie PRIMARY KEY (title_id),
     CONSTRAINT fk_movie_title FOREIGN KEY (title_id)
         REFERENCES title (title_id) ON DELETE CASCADE,
     CONSTRAINT ck_movie_runtime CHECK (runtime_minutes > 0)
);

CREATE TABLE tv_show (
    title_id    INTEGER      NOT NULL,
    show_status VARCHAR(10) NOT NULL,
    end_year    INTEGER,
    network     VARCHAR(60),
    CONSTRAINT pk_tv_show PRIMARY KEY (title_id),
    CONSTRAINT fk_tv_show_title FOREIGN KEY (title_id)
        REFERENCES title (title_id) ON DELETE CASCADE,
    CONSTRAINT ck_tv_show_status CHECK (show_status IN ('Ongoing', 'Ended',
'Cancelled')),
    -- Phase 2 note: end_year stays empty while the show is ongoing
    CONSTRAINT ck_tv_show_end_year CHECK (
        (show_status = 'Ongoing' AND end_year IS NULL)
        OR (show_status <> 'Ongoing' AND (end_year IS NULL OR end_year
BETWEEN 1888 AND 2100))
    )
);

CREATE TABLE season (
     title_id      INTEGER NOT NULL,
     season_number INTEGER NOT NULL,
     season_title VARCHAR(100),
     air_year      INTEGER,
     CONSTRAINT pk_season PRIMARY KEY (title_id, season_number),
-- BR4
     CONSTRAINT fk_season_tv_show FOREIGN KEY (title_id)
         REFERENCES tv_show (title_id) ON DELETE CASCADE,                  -- BR13
     CONSTRAINT ck_season_number CHECK (season_number > 0)
);

CREATE TABLE episode (
     title_id        INTEGER      NOT NULL,
     season_number   INTEGER      NOT NULL,
     episode_number INTEGER       NOT NULL,
     episode_title   VARCHAR(150) NOT NULL,
     air_date        DATE,
     runtime_minutes INTEGER,
     CONSTRAINT pk_episode PRIMARY KEY (title_id, season_number, episode_number), -- BR5
     CONSTRAINT fk_episode_season FOREIGN KEY (title_id, season_number)
         REFERENCES season (title_id, season_number) ON DELETE CASCADE,    -- BR13
     CONSTRAINT ck_episode_number CHECK (episode_number > 0),
     CONSTRAINT ck_episode_runtime CHECK (runtime_minutes IS NULL OR runtime_minutes > 0)
);

CREATE TABLE genre (
    genre_id    INTEGER GENERATED ALWAYS AS IDENTITY,
     genre_name VARCHAR(40) NOT NULL,
     description VARCHAR(255),
     CONSTRAINT pk_genre PRIMARY KEY (genre_id),
     CONSTRAINT uq_genre_name UNIQUE (genre_name)
);

CREATE TABLE person (
    person_id   INTEGER GENERATED ALWAYS AS IDENTITY,
    first_name VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(60),
    biography   VARCHAR(1000),
    CONSTRAINT pk_person PRIMARY KEY (person_id)
);

CREATE TABLE title_genre (
    title_id INTEGER NOT NULL,
    genre_id INTEGER NOT NULL,
    CONSTRAINT pk_title_genre PRIMARY KEY (title_id, genre_id),
    CONSTRAINT fk_title_genre_title FOREIGN KEY (title_id)
        REFERENCES title (title_id) ON DELETE CASCADE,
    -- a genre that is still in use cannot be deleted
    CONSTRAINT fk_title_genre_genre FOREIGN KEY (genre_id)
        REFERENCES genre (genre_id) ON DELETE RESTRICT
);

CREATE TABLE credit (
     person_id      INTEGER     NOT NULL,
     title_id       INTEGER     NOT NULL,
     credit_type    VARCHAR(20) NOT NULL,
     character_name VARCHAR(100),
     billing_order INTEGER,
     CONSTRAINT pk_credit PRIMARY KEY (person_id, title_id, credit_type),    -- BR11
     CONSTRAINT fk_credit_person FOREIGN KEY (person_id)
         REFERENCES person (person_id) ON DELETE CASCADE,
     CONSTRAINT fk_credit_title FOREIGN KEY (title_id)
         REFERENCES title (title_id) ON DELETE CASCADE,
     CONSTRAINT ck_credit_type CHECK (credit_type IN ('Actor', 'Director',
'Writer', 'Producer')),
     CONSTRAINT ck_credit_billing CHECK (billing_order IS NULL OR billing_order > 0)
);

CREATE TABLE review (
    member_id   INTEGER      NOT NULL,
    title_id    INTEGER      NOT NULL,
    rating      DECIMAL(2,1) NOT NULL,
    review_text VARCHAR(1000),
    review_date DATE         NOT NULL,
    has_spoilers CHAR(1)     NOT NULL DEFAULT 'N',
    CONSTRAINT pk_review PRIMARY KEY (member_id, title_id),                  -- BR7 (one per title)
    CONSTRAINT fk_review_member FOREIGN KEY (member_id)
        REFERENCES member (member_id) ON DELETE CASCADE,                    -- BR13
    -- a title that has reviews cannot be deleted
    CONSTRAINT fk_review_title FOREIGN KEY (title_id)
        REFERENCES title (title_id) ON DELETE RESTRICT,
    -- BR7: from 0.5 to 5.0 in steps of 0.5
    CONSTRAINT ck_review_rating CHECK (rating BETWEEN 0.5 AND 5.0 AND
MOD(rating * 2, 1) = 0),
    CONSTRAINT ck_review_spoilers CHECK (has_spoilers IN ('Y', 'N'))
);

CREATE TABLE watch (
     member_id     INTEGER NOT NULL,
     title_id      INTEGER NOT NULL,
     watched_date DATE     NOT NULL,      -- not in the future: see trg_watch_not_future
     times_watched INTEGER NOT NULL DEFAULT 1,
     CONSTRAINT pk_watch PRIMARY KEY (member_id, title_id),                 -- BR6 (one per title)
     CONSTRAINT fk_watch_member FOREIGN KEY (member_id)
         REFERENCES member (member_id) ON DELETE CASCADE,                   -- BR13
     CONSTRAINT fk_watch_title FOREIGN KEY (title_id)
         REFERENCES title (title_id) ON DELETE RESTRICT,
     CONSTRAINT ck_watch_times CHECK (times_watched >= 1)
);

CREATE TABLE watchlist (
     member_id INTEGER NOT NULL,
     title_id   INTEGER NOT NULL,
     date_added DATE     NOT NULL,
     priority   INTEGER,                  -- 1 = highest
     CONSTRAINT pk_watchlist PRIMARY KEY (member_id, title_id),
-- BR8
     CONSTRAINT fk_watchlist_member FOREIGN KEY (member_id)
         REFERENCES member (member_id) ON DELETE CASCADE,                   -- BR13
     CONSTRAINT fk_watchlist_title FOREIGN KEY (title_id)
         REFERENCES title (title_id) ON DELETE RESTRICT,
     CONSTRAINT ck_watchlist_priority CHECK (priority IS NULL OR priority
BETWEEN 1 AND 3)
);

CREATE TABLE follow (
     follower_id INTEGER NOT NULL,
     followed_id INTEGER NOT NULL,
     follow_date DATE    NOT NULL,
     CONSTRAINT pk_follow PRIMARY KEY (follower_id, followed_id),           -- BR9 (no duplicates)
     CONSTRAINT fk_follow_follower FOREIGN KEY (follower_id)
         REFERENCES member (member_id) ON DELETE CASCADE,                   -- BR13
     CONSTRAINT fk_follow_followed FOREIGN KEY (followed_id)
         REFERENCES member (member_id) ON DELETE CASCADE,                   -- BR13
    CONSTRAINT ck_follow_not_self CHECK (follower_id <> followed_id)                                  -- BR9 (no self-follow)
);

-- ---------------------------------------------------------------------
-- 2. TRIGGERS for the rules that plain DDL constraints cannot express
--    Deferred triggers are checked at COMMIT, so a title can be inserted
--    together with its movie/TV row and its genres in one transaction.
-- ---------------------------------------------------------------------

-- BR2 (disjoint): a title cannot be both a movie and a TV show
CREATE FUNCTION fn_title_disjoint() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    IF TG_TABLE_NAME = 'movie'
        AND EXISTS (SELECT 1 FROM tv_show WHERE title_id = NEW.title_id) THEN
         RAISE EXCEPTION 'BR2: title % is already a TV show and cannot also be a movie', NEW.title_id
             USING ERRCODE = 'check_violation';
    ELSIF TG_TABLE_NAME = 'tv_show'
        AND EXISTS (SELECT 1 FROM movie WHERE title_id = NEW.title_id) THEN
         RAISE EXCEPTION 'BR2: title % is already a movie and cannot also be a TV show', NEW.title_id
             USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_movie_disjoint
    BEFORE INSERT OR UPDATE OF title_id ON movie
    FOR EACH ROW EXECUTE FUNCTION fn_title_disjoint();

CREATE TRIGGER trg_tv_show_disjoint
    BEFORE INSERT OR UPDATE OF title_id ON tv_show
    FOR EACH ROW EXECUTE FUNCTION fn_title_disjoint();

-- BR2 (total): every title is a movie or a TV show
CREATE FUNCTION fn_title_has_subtype() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
DECLARE
    v_id INTEGER;
BEGIN
     IF TG_TABLE_NAME = 'title' THEN
          v_id := NEW.title_id;
     ELSE                                   -- movie / tv_show row deleted or re-pointed
          v_id := OLD.title_id;
     END IF;
     IF EXISTS (SELECT 1 FROM title WHERE title_id = v_id)
        AND NOT EXISTS (SELECT 1 FROM movie    WHERE title_id = v_id)
        AND NOT EXISTS (SELECT 1 FROM tv_show WHERE title_id = v_id) THEN
          RAISE EXCEPTION 'BR2: title % must be either a movie or a TV show', v_id
              USING ERRCODE = 'check_violation';
     END IF;
     RETURN NULL;
END $$;

CREATE CONSTRAINT TRIGGER trg_title_has_subtype
    AFTER INSERT ON title
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_title_has_subtype();

CREATE CONSTRAINT TRIGGER trg_movie_keeps_subtype
    AFTER DELETE OR UPDATE OF title_id ON movie
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_title_has_subtype();

CREATE CONSTRAINT TRIGGER trg_tv_show_keeps_subtype
    AFTER DELETE OR UPDATE OF title_id ON tv_show
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_title_has_subtype();

-- BR3: every title has at least one genre
CREATE FUNCTION fn_title_has_genre() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
DECLARE
    v_id INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'title' THEN
         v_id := NEW.title_id;
    ELSE                                   -- title_genre row deleted or re-pointed
         v_id := OLD.title_id;
    END IF;
    IF EXISTS (SELECT 1 FROM title WHERE title_id = v_id)
        AND NOT EXISTS (SELECT 1 FROM title_genre WHERE title_id = v_id) THEN
         RAISE EXCEPTION 'BR3: title % must have at least one genre', v_id
             USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END $$;

CREATE CONSTRAINT TRIGGER trg_title_has_genre
    AFTER INSERT ON title
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_title_has_genre();
CREATE CONSTRAINT TRIGGER trg_title_genre_keeps_genre
    AFTER DELETE OR UPDATE OF title_id ON title_genre
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_title_has_genre();

-- BR10: every person has at least one credit
CREATE FUNCTION fn_person_has_credit() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
DECLARE
    v_id INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'person' THEN
         v_id := NEW.person_id;
    ELSE                                   -- credit row deleted or re-pointed
         v_id := OLD.person_id;
    END IF;
    IF EXISTS (SELECT 1 FROM person WHERE person_id = v_id)
        AND NOT EXISTS (SELECT 1 FROM credit WHERE person_id = v_id) THEN
         RAISE EXCEPTION 'BR10: person % must be credited on at least one title', v_id
             USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END $$;

CREATE CONSTRAINT TRIGGER trg_person_has_credit
    AFTER INSERT ON person
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_person_has_credit();

CREATE CONSTRAINT TRIGGER trg_credit_keeps_person
    AFTER DELETE OR UPDATE OF person_id ON credit
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_person_has_credit();

-- BR6: a watch date cannot be in the future
CREATE FUNCTION fn_watch_not_future() RETURNS trigger
LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
    IF NEW.watched_date > CURRENT_DATE THEN
        RAISE EXCEPTION 'BR6: watched_date % is in the future',
NEW.watched_date
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_watch_not_future
    BEFORE INSERT OR UPDATE OF watched_date ON watch
    FOR EACH ROW EXECUTE FUNCTION fn_watch_not_future();

-- ---------------------------------------------------------------------
-- 3. SUPPORTING INDEXES (foreign keys that are not the first column of a
--    primary key; speeds up joins and the FK checks on delete)
-- ---------------------------------------------------------------------
CREATE INDEX idx_title_genre_genre ON title_genre (genre_id);
CREATE INDEX idx_credit_title      ON credit (title_id);
CREATE INDEX idx_review_title      ON review (title_id);
CREATE INDEX idx_watch_title       ON watch (title_id);
CREATE INDEX idx_watchlist_title   ON watchlist (title_id);
CREATE INDEX idx_follow_followed   ON follow (followed_id);

-- ---------------------------------------------------------------------
-- 4. SECURITY (Supabase exposes the public schema through its API)
--    Row Level Security ON with no policies = the public API (anon /
--    authenticated keys) can read or write nothing. The SQL Editor and
--    Table Editor use the postgres role and are not affected.
-- ---------------------------------------------------------------------
ALTER TABLE member      ENABLE ROW LEVEL SECURITY;
ALTER TABLE title       ENABLE ROW LEVEL SECURITY;
ALTER TABLE movie       ENABLE ROW LEVEL SECURITY;
ALTER TABLE tv_show     ENABLE ROW LEVEL SECURITY;
ALTER TABLE season      ENABLE ROW LEVEL SECURITY;
ALTER TABLE episode     ENABLE ROW LEVEL SECURITY;
ALTER TABLE genre       ENABLE ROW LEVEL SECURITY;
ALTER TABLE person      ENABLE ROW LEVEL SECURITY;
ALTER TABLE title_genre ENABLE ROW LEVEL SECURITY;
ALTER TABLE credit      ENABLE ROW LEVEL SECURITY;
ALTER TABLE review      ENABLE ROW LEVEL SECURITY;
ALTER TABLE watch       ENABLE ROW LEVEL SECURITY;
ALTER TABLE watchlist   ENABLE ROW LEVEL SECURITY;
ALTER TABLE follow      ENABLE ROW LEVEL SECURITY;
