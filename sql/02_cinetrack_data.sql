-- =====================================================================
-- CS 340 Course Project | Phase 4 - Database Implementation
-- Script : 02_cinetrack_data.sql (data population)
-- Run AFTER 01_cinetrack_schema.sql.
-- Titles and people are real films, TV shows and public figures; the
-- members, reviews, watches, watchlists and follows are made-up sample
-- users (example.com e-mails, dummy password hashes).
-- One transaction: the deferred rules (BR2, BR3, BR10) are checked once
-- at COMMIT, after every row is in. To reload, run script 01 again first.
-- =====================================================================

BEGIN;

-- MEMBER (8)
INSERT INTO member (member_id, username, email, password_hash, display_name,
                    bio, country, join_date)
OVERRIDING SYSTEM VALUE VALUES
(1, 'khalid_reels', 'khalid.reels@example.com',
   '$2b$12$XknHuMAEKr4oHG/cbdt8NpwEB7qKFs0rwqfDs/y8r0Glu6.ZPgrQ4',
   'Khalid Al-Harbi', 'Sci-fi and thrillers. Nolan completionist.',
   'Saudi Arabia', '2023-01-15'),
(2, 'noura_cine', 'noura.cine@example.com',
   '$2b$12$DTe0f9i6W3mdppYvZOXyDgFNrJbVbcv0dj4znAP.FBrum0slfblXf',
   'Noura Al-Qahtani', 'Animation, A24 and anything with a good soundtrack.',
   'Saudi Arabia', '2023-03-02'),
(3, 'liam_b', 'liam.b@example.com',
   '$2b$12$C7cSJYbth5EqDRsDSU5BGB3a6SHdrVd9qbU.g49ml9RqKcuCGx5qh',
   'Liam Brennan', NULL,
   'Ireland', '2023-05-19'),
(4, 'sofia_m', 'sofia.m@example.com',
   '$2b$12$CyYk.mMAVCsSnya4.QGYJB.MiAvlVtVaBETJVtzp/g72mMA3pUofj',
   'Sofia Martins', 'Weekend cinema-goer, subtitles always on.',
   'Portugal', '2023-09-08'),
(5, 'yuki_t', 'yuki.t@example.com',
   '$2b$12$fe4H7Gi3nwMaiY2o0qQMDXEXdT.tRtvFLdbGQhw7QxaCunoFaPluM',
   'Yuki Tanaka', 'Studio Ghibli fan since childhood.',
   'Japan', '2024-02-11'),
(6, 'omar_h', 'omar.h@example.com',
   '$2b$12$F8inscZeZGwtmlejOOBpcq4/Zq8k5VW6zZHAThpkpkY3k1FLX9poB',
   'Omar Hassan', 'Crime dramas and long series.',
   NULL, '2024-06-30'),
(7, 'emma_clarke', 'emma.clarke@example.com',
   '$2b$12$WWPdrqXzHg1kQviYPvUSGOyO3iWjUfcaaUbEVLTKJLliOsKZPuhYb',
   'Emma Clarke', 'Prestige TV over movies, mostly.',
   'United Kingdom', '2025-01-20'),
(8, 'priya_s', 'priya.s@example.com',
   '$2b$12$W8Nf9gP9hKK3AUxILO1fEjbDo.hIlesuL/LO4sv7C1Qjhvxir5aeR',
   'Priya Sharma', 'Working through a very long watchlist.',
   'India', '2025-08-04');

-- GENRE (9)
INSERT INTO genre (genre_id, genre_name, description)
OVERRIDING SYSTEM VALUE VALUES
(1, 'Action',    'Fast-paced stories built around fights, chases and set pieces.'),
(2, 'Animation', 'Films and series made with drawn or computer-generated images.'),
(3, 'Comedy',    'Stories meant to amuse, from dry satire to slapstick.'),
(4, 'Crime',     'Stories about criminals, investigators and the law.'),
(5, 'Drama',     'Character-driven stories with a serious tone.'),
(6, 'Fantasy',   'Stories set in worlds with magic or supernatural elements.'),
(7, 'History',   'Stories based on real historical events.'),
(8, 'Sci-Fi',    'Stories shaped by science, technology or imagined futures.'),
(9, 'Thriller', 'Suspenseful stories that keep the audience on edge.');

-- PERSON (36)
INSERT INTO person (person_id, first_name, last_name, birth_date, nationality, biography)
OVERRIDING SYSTEM VALUE VALUES
( 1, 'Christopher', 'Nolan', '1970-07-30', 'British',
     'British-American director known for large-scale, mind-bending films.'),
( 2, 'Leonardo', 'DiCaprio', '1974-11-11', 'American',
     'American actor and producer; Best Actor Oscar winner for The Revenant.'),
( 3, 'Marion', 'Cotillard', '1975-09-30', 'French',
     'French actress; Best Actress Oscar winner for La Vie en Rose.'),
( 4, 'Joon-ho', 'Bong', '1969-09-14', 'South Korean',
     'South Korean director; Parasite won the Palme d''Or and the Best Picture Oscar.'),
( 5, 'Kang-ho', 'Song', '1967-01-17', 'South Korean',
     'South Korean actor and frequent collaborator of Bong Joon-ho.'),
( 6, 'Yeo-jeong', 'Cho', '1981-02-10', 'South Korean', NULL),
( 7, 'Christian', 'Bale', '1974-01-30', 'British',
     'British actor who played Batman in Nolan''s trilogy.'),
( 8, 'Heath', 'Ledger', '1979-04-04', 'Australian',
     'Australian actor; posthumous Oscar winner for playing the Joker.'),
( 9, 'Michael', 'Caine', '1933-03-14', 'British',
     'British actor whose career spans more than six decades.'),
(10, 'Hayao', 'Miyazaki', '1941-01-05', 'Japanese',
     'Japanese animator and co-founder of Studio Ghibli.'),
(11, 'Rumi', 'Hiiragi', '1987-08-01', 'Japanese',
     'Japanese actress who voiced Chihiro in the original Spirited Away.'),
(12, 'Frank', 'Darabont', '1959-01-28', 'American',
     'American director, born in France; known for Stephen King adaptations.'),
(13, 'Tim', 'Robbins', '1958-10-16', 'American', 'American actor and director.'),
(14, 'Morgan', 'Freeman', '1937-06-01', 'American',
     'American actor and narrator known for his distinctive voice.'),
(15, 'Daniel', 'Kwan', '1988-02-10', 'American',
     'American filmmaker; one half of the directing duo Daniels.'),
(16, 'Daniel', 'Scheinert', '1987-06-07', 'American',
     'American filmmaker; one half of the directing duo Daniels.'),
(17, 'Michelle', 'Yeoh', '1962-08-06', 'Malaysian',
     'Malaysian actress; Best Actress Oscar winner for Everything Everywhere All at Once.'),
(18, 'Ke Huy', 'Quan', '1971-08-20', 'American',
     'Vietnamese-born American actor; Best Supporting Actor Oscar winner for EEAAO.'),
(19, 'Vince', 'Gilligan', '1967-02-10', 'American',
     'American writer and producer; creator of Breaking Bad.'),
(20, 'Bryan', 'Cranston', '1956-03-07', 'American',
     'American actor; four-time Emmy winner for Breaking Bad.'),
(21, 'Aaron', 'Paul', '1979-08-27', 'American',
     'American actor; three-time Emmy winner for playing Jesse Pinkman.'),
(22, 'Craig', 'Mazin', '1971-04-08', 'American',
     'American screenwriter; creator of Chernobyl.'),
(23, 'Johan', 'Renck', NULL, 'Swedish', 'Swedish director and musician.'),
(24, 'Jared', 'Harris', '1961-08-24', 'British', NULL),
(25, 'Stellan', 'Skarsgård', '1951-06-13', 'Swedish', NULL),
(26, 'Dong-hyuk', 'Hwang', '1971-05-26', 'South Korean',
     'South Korean director and screenwriter; creator of Squid Game.'),
(27, 'Jung-jae', 'Lee', '1972-12-15', 'South Korean', NULL),
(28, 'Ho-yeon', 'Jung', '1994-06-23', 'South Korean',
     'South Korean model and actress; Squid Game was her acting debut.'),
(29, 'Ben', 'Stiller', '1965-11-30', 'American',
     'American actor, comedian and director.'),
(30, 'Adam', 'Scott', '1973-04-03', 'American', NULL),
(31, 'Patricia', 'Arquette', '1968-04-08', 'American',
     'American actress; Best Supporting Actress Oscar winner for Boyhood.'),
(32, 'Christopher', 'Storer', NULL, 'American',
     'American director and screenwriter; co-creator of The Bear.'),
(33, 'Jeremy Allen', 'White', '1991-02-17', 'American',
     'American actor known for The Bear and Shameless.'),
(34, 'Ayo', 'Edebiri', '1995-10-03', 'American',
     'American actress and writer.'),
(35, 'Joss', 'Whedon', '1964-06-23', 'American',
     'American writer and director; creator of Firefly.'),
(36, 'Nathan', 'Fillion', '1971-03-27', 'Canadian', NULL);

-- TITLE (12: six movies and six TV shows)
INSERT INTO title (title_id, title_name, release_year, synopsis, original_language,
                    age_rating, poster_url)
OVERRIDING SYSTEM VALUE VALUES
( 1, 'Inception', 2010,
     'A thief who steals secrets through dreams is hired to plant an idea in a target''s mind.',
     'English', 'PG-13', 'https://example.com/posters/inception.jpg'),
( 2, 'Parasite', 2019,
     'A poor family schemes its way into a wealthy household, until a secret upends everything.',
     'Korean', 'R', 'https://example.com/posters/parasite.jpg'),
( 3, 'The Dark Knight', 2008,
     'Batman, Gordon and Dent take on Gotham''s organised crime, then face the anarchic Joker.',
     'English', 'PG-13', 'https://example.com/posters/the-dark-knight.jpg'),
( 4, 'Spirited Away', 2001,
     'A girl trapped in a spirit world works in a bathhouse for the gods to free her parents.',
     'Japanese', 'PG', 'https://example.com/posters/spirited-away.jpg'),
( 5, 'The Shawshank Redemption', 1994,
     'A banker jailed for life in Shawshank prison finds friendship and hope over two decades.',
     'English', 'R', 'https://example.com/posters/the-shawshank-redemption.jpg'),
( 6, 'Everything Everywhere All at Once', 2022,
     'A laundromat owner is pulled into a multiverse conflict and must save her family.',
     'English', 'R', 'https://example.com/posters/everything-everywhere-all-at-once.jpg'),
( 7, 'Breaking Bad', 2008,
     'A dying chemistry teacher turns to making methamphetamine to secure his family''s future.',
     'English', 'TV-MA', 'https://example.com/posters/breaking-bad.jpg'),
( 8, 'Chernobyl', 2019,
     'A dramatisation of the 1986 nuclear disaster and the people who dealt with its aftermath.',
     'English', 'TV-MA', 'https://example.com/posters/chernobyl.jpg'),
( 9, 'Squid Game', 2021,
     'Players deep in debt risk their lives in deadly children''s games for a huge cash prize.',
     'Korean', 'TV-MA', 'https://example.com/posters/squid-game.jpg'),
(10, 'Severance', 2022,
     'Employees at a mysterious company have their work and personal memories separated.',
     'English', 'TV-MA', 'https://example.com/posters/severance.jpg'),
(11, 'The Bear', 2022,
     'A fine-dining chef returns to Chicago to run his late brother''s chaotic sandwich shop.',
     'English', 'TV-MA', 'https://example.com/posters/the-bear.jpg'),
(12, 'Firefly', 2002,
     'The crew of a small spaceship takes odd jobs on the edge of a future solar system.',
     'English', 'TV-14', 'https://example.com/posters/firefly.jpg');

-- MOVIE (6) and TV_SHOW (6)
INSERT INTO movie (title_id, runtime_minutes) VALUES
(1, 148), (2, 132), (3, 152), (4, 125), (5, 142), (6, 139);

INSERT INTO tv_show (title_id, show_status, end_year, network) VALUES
( 7, 'Ended',     2013, 'AMC'),
( 8, 'Ended',     2019, 'HBO'),
( 9, 'Ended',     2025, 'Netflix'),
(10, 'Ongoing',   NULL, 'Apple TV+'),
(11, 'Ended',     2026, 'FX'),
(12, 'Cancelled', 2002, 'Fox');

-- SEASON (17): every season released up to now
INSERT INTO season (title_id, season_number, season_title, air_year) VALUES
( 7, 1, 'Season 1', 2008), ( 7, 2, 'Season 2', 2009), ( 7, 3, 'Season 3',
2010),
( 7, 4, 'Season 4', 2011), ( 7, 5, 'Season 5', 2012),
( 8, 1, 'Season 1', 2019),
( 9, 1, 'Season 1', 2021), ( 9, 2, 'Season 2', 2024), ( 9, 3, 'Season 3',
2025),
(10, 1, 'Season 1', 2022), (10, 2, 'Season 2', 2025),
(11, 1, 'Season 1', 2022), (11, 2, 'Season 2', 2023), (11, 3, 'Season 3',
2024),
(11, 4, 'Season 4', 2025), (11, 5, 'Season 5', 2026),
(12, 1, 'Season 1', 2002);

-- EPISODE (12): sample of two seasons, Breaking Bad S1 and Chernobyl S1
INSERT INTO episode (title_id, season_number, episode_number, episode_title, air_date) VALUES
(7, 1, 1, 'Pilot',                              '2008-01-20'),
(7, 1, 2, 'Cat''s in the Bag...',               '2008-01-27'),
(7, 1, 3, '...And the Bag''s in the River',     '2008-02-10'),
(7, 1, 4, 'Cancer Man',                         '2008-02-17'),
(7, 1, 5, 'Gray Matter',                        '2008-02-24'),
(7, 1, 6, 'Crazy Handful of Nothin''',          '2008-03-02'),
(7, 1, 7, 'A No-Rough-Stuff-Type Deal',         '2008-03-09'),
(8, 1, 1, '1:23:45',                            '2019-05-06'),
(8, 1, 2, 'Please Remain Calm',                 '2019-05-13'),
(8, 1, 3, 'Open Wide, O Earth',                 '2019-05-20'),
(8, 1, 4, 'The Happiest Day in Soviet History', '2019-05-27'),
(8, 1, 5, 'Vichnaya Pamyat',                    '2019-06-03');

-- TITLE_GENRE (30): every title has 2 or 3 genres
INSERT INTO title_genre (title_id, genre_id) VALUES
( 1, 1), ( 1, 8), ( 1, 9),   ( 2, 3), ( 2, 5), ( 2, 9),
( 3, 1), ( 3, 4), ( 3, 5),   ( 4, 2), ( 4, 6),
( 5, 4), ( 5, 5),            ( 6, 3), ( 6, 5), ( 6, 8),
( 7, 4), ( 7, 5), ( 7, 9),   ( 8, 5), ( 8, 7), ( 8, 9),
( 9, 5), ( 9, 9),            (10, 8), (10, 9),
(11, 3), (11, 5),            (12, 1), (12, 8);

-- CREDIT (47)
INSERT INTO credit (person_id, title_id, credit_type, character_name, billing_order) VALUES
-- Inception
( 1, 1, 'Director', NULL, NULL), ( 1, 1, 'Writer', NULL, NULL),
( 2, 1, 'Actor', 'Dom Cobb', 1), ( 3, 1, 'Actor', 'Mal', 2),
-- Parasite
( 4, 2, 'Director', NULL, NULL), ( 4, 2, 'Writer', NULL, NULL),
( 5, 2, 'Actor', 'Kim Ki-taek', 1), ( 6, 2, 'Actor', 'Park Yeon-kyo', 2),
-- The Dark Knight
( 1, 3, 'Director', NULL, NULL),
( 7, 3, 'Actor', 'Bruce Wayne / Batman', 1), ( 8, 3, 'Actor', 'Joker', 2),
( 9, 3, 'Actor', 'Alfred Pennyworth', 3),
-- Spirited Away
(10, 4, 'Director', NULL, NULL), (10, 4, 'Writer', NULL, NULL),
(11, 4, 'Actor', 'Chihiro Ogino', 1),
-- The Shawshank Redemption
(12, 5, 'Director', NULL, NULL), (12, 5, 'Writer', NULL, NULL),
(13, 5, 'Actor', 'Andy Dufresne', 1), (14, 5, 'Actor', 'Ellis "Red" Redding', 2),
-- Everything Everywhere All at Once
(15, 6, 'Director', NULL, NULL), (16, 6, 'Director', NULL, NULL),
(15, 6, 'Writer', NULL, NULL),    (16, 6, 'Writer', NULL, NULL),
(17, 6, 'Actor', 'Evelyn Wang', 1), (18, 6, 'Actor', 'Waymond Wang', 2),
-- Breaking Bad
(19, 7, 'Writer', NULL, NULL), (19, 7, 'Producer', NULL, NULL),
(20, 7, 'Actor', 'Walter White', 1), (21, 7, 'Actor', 'Jesse Pinkman', 2),
-- Chernobyl
(22, 8, 'Writer', NULL, NULL), (23, 8, 'Director', NULL, NULL),
(24, 8, 'Actor', 'Valery Legasov', 1), (25, 8, 'Actor', 'Boris Shcherbina',
2),
-- Squid Game
(26, 9, 'Director', NULL, NULL), (26, 9, 'Writer', NULL, NULL),
(27, 9, 'Actor', 'Seong Gi-hun', 1), (28, 9, 'Actor', 'Kang Sae-byeok', 2),
-- Severance
(29, 10, 'Director', NULL, NULL), (29, 10, 'Producer', NULL, NULL),
(30, 10, 'Actor', 'Mark Scout', 1), (31, 10, 'Actor', 'Harmony Cobel', 2),
-- The Bear
(32, 11, 'Writer', NULL, NULL),
(33, 11, 'Actor', 'Carmen "Carmy" Berzatto', 1), (34, 11, 'Actor', 'Sydney Adamu', 2),
-- Firefly
(35, 12, 'Writer', NULL, NULL), (35, 12, 'Producer', NULL, NULL),
(36, 12, 'Actor', 'Malcolm Reynolds', 1);

-- REVIEW (16)
INSERT INTO review (member_id, title_id, rating, review_text, review_date, has_spoilers)
VALUES
(1, 1, 4.5,
   'Dense, clever and beautifully scored. The ending still has me arguing with friends.',
   '2023-02-11', 'N'),
(1, 3, 5.0,
   'Ledger''s Joker carries the whole film. Best superhero movie, no contest.',
   '2023-02-19', 'N'),
(1, 7, 5.0,
   'The best-written drama I have watched. Walter''s slow turn is unforgettable.',
   '2023-07-02', 'N'),
(2, 4, 5.0,
   'Pure magic. The bathhouse scenes feel new every time I rewatch it.',
   '2023-03-11', 'N'),
(2, 2, 4.5,
   'Funny, tense and then devastating. The basement reveal changes the whole film.',
   '2023-06-23', 'Y'),
(2, 6, 4.0,
   'Wildly inventive and surprisingly moving, a bit chaotic in the middle.',
   '2023-05-15', 'N'),
(3, 5, 5.0,
   'A story about patience and hope. Freeman narrating is perfect.',
   '2023-06-03', 'N'),
(3, 10, 4.5,
   'Great premise and an unsettling office design. The season 1 finale is a gut punch.',
   '2025-03-29', 'Y'),
(4,  2, 4.0,
   'Sharp class satire. Loved the production design of the two houses.',
   '2023-10-15', 'N'),
(4, 9, 3.5,
   'Gripping at first, but the later games felt predictable.',
   '2023-11-27', 'N'),
(5, 4, 5.0, NULL, '2024-02-21', 'N'),
(6, 3, 4.5,
   'Gordon and Dent give the story real weight beyond the Joker.',
   '2024-07-10', 'N'),
(6, 8, 4.5,
   'Hard to watch and impossible to look away from.',
   '2025-02-15', 'N'),
(7, 10, 5.0,
   'Smart, strange and funny. I cannot wait for season three.',
   '2025-02-03', 'N'),
(7, 11, 4.0,
   'Stressful in the best way. The kitchen scenes feel real.',
   '2025-04-18', 'N'),
(8, 1, 3.5,
   'Great visuals, but the exposition is heavy for me.',
   '2025-10-03', 'N');

-- WATCH (25)
INSERT INTO watch (member_id, title_id, watched_date, times_watched) VALUES
(1, 1, '2023-02-10', 3), (1, 3, '2023-02-18', 2), (1, 2, '2023-04-05', 1),
(1, 7, '2023-07-01', 1), (1, 8, '2024-01-12', 1),
(2, 4, '2023-03-10', 4), (2, 6, '2023-05-14', 2), (2, 2, '2023-06-22', 1),
(2, 11, '2024-08-03', 1),
(3, 5, '2023-06-02', 2), (3, 1, '2023-08-19', 1), (3, 7, '2024-03-15', 1),
(3, 10, '2025-03-28', 1),
(4, 2, '2023-10-14', 1), (4, 9, '2023-11-26', 1),
(5, 4, '2024-02-20', 5), (5, 6, '2024-05-18', 1),
(6, 3, '2024-07-09', 2), (6, 5, '2024-08-21', 1), (6, 8, '2025-02-14', 1),
(7, 10, '2025-02-02', 1), (7, 11, '2025-04-17', 2), (7, 12, '2025-09-12', 1),
(8, 2, '2025-09-14', 1), (8, 1, '2025-10-02', 1);

-- WATCHLIST (12): priority 1 = highest, NULL = not set
INSERT INTO watchlist (member_id, title_id, date_added, priority) VALUES
(1, 4, '2024-03-01', 2), (1, 6, '2024-05-20', 1), (1, 10, '2025-02-10', 1),
(2, 7, '2023-08-12', 1), (2, 8, '2024-02-02', 3),
(3, 2, '2023-07-04', 2), (3, 11, '2024-09-09', NULL),
(4, 5, '2023-12-01', 1), (5, 1, '2024-03-03', 2), (6, 7, '2024-07-15', 1),
(7, 2, '2025-02-20', NULL), (8, 12, '2025-09-30', 3);

-- FOLLOW (12)
INSERT INTO follow (follower_id, followed_id, follow_date) VALUES
(2, 1, '2023-03-10'), (1, 2, '2023-03-12'), (3, 1, '2023-06-01'),
(4, 2, '2023-09-20'), (4, 1, '2023-09-25'), (5, 2, '2024-02-15'),
(6, 1, '2024-07-02'), (6, 3, '2024-07-20'), (7, 5, '2025-01-25'),
(7, 2, '2025-02-01'), (8, 7, '2025-08-20'), (8, 1, '2025-09-02');

-- Move each identity counter past the ids inserted above, so the next
-- automatically generated key does not collide with the sample data.
SELECT setval(pg_get_serial_sequence('member', 'member_id'), (SELECT
MAX(member_id) FROM member));
SELECT setval(pg_get_serial_sequence('title', 'title_id'), (SELECT
MAX(title_id) FROM title));
SELECT setval(pg_get_serial_sequence('genre', 'genre_id'), (SELECT
MAX(genre_id) FROM genre));
SELECT setval(pg_get_serial_sequence('person', 'person_id'), (SELECT
MAX(person_id) FROM person));

COMMIT;
