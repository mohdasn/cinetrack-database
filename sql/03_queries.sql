-- CS 340 Course Project | Phase 5 - SQL Querying
-- 20 queries on the CineTrack database: 10 basic, 10 advanced.
-- Run after 01_cinetrack_schema.sql and 02_cinetrack_data.sql.

-- Query 1 (basic): Titles whose name starts with “The” or ends with “Away”.
SELECT title_id, title_name, release_year
FROM title
WHERE title_name LIKE 'The %'
   OR title_name LIKE '%Away'
ORDER BY title_name;

-- Query 2 (basic): Titles that are at least 15 years old, with their age.
SELECT title_name,
       release_year,
       EXTRACT(YEAR FROM CURRENT_DATE)::INT - release_year AS years_since_release
FROM title
WHERE EXTRACT(YEAR FROM CURRENT_DATE)::INT - release_year >= 15
ORDER BY years_since_release DESC, title_name;

-- Query 3 (basic): Reviews rated from 4.0 to 4.5 that contain no spoilers, with the rating converted to a score out of 10.
SELECT member_id, title_id, rating,
       rating * 2 AS rating_out_of_10,
       review_date
FROM review
WHERE rating BETWEEN 4.0 AND 4.5
  AND has_spoilers = 'N'
ORDER BY rating_out_of_10 DESC, review_date;

-- Query 4 (basic): People who are not American, have a known birth date and were born before 1975.
SELECT first_name, last_name, nationality, birth_date
FROM person
WHERE nationality <> 'American'
  AND birth_date IS NOT NULL
  AND birth_date < '1975-01-01'
ORDER BY birth_date;

-- Query 5 (basic): Members who joined in 2024 or later and either live outside Saudi Arabia or have no country recorded.
SELECT member_id, username, country, join_date
FROM member
WHERE join_date >= '2024-01-01'
  AND (country <> 'Saudi Arabia' OR country IS NULL)
ORDER BY join_date;

-- Query 6 (advanced): Reviews rated 4.5 or more, with the member name, the title, the review month and the start of the review text.
SELECT m.username,
       UPPER(t.title_name)                            AS title,
       r.rating,
       TO_CHAR(r.review_date, 'YYYY-MM')              AS review_month,
       COALESCE(LEFT(r.review_text, 40), '(no text)') AS review_start
FROM review r
JOIN member m ON m.member_id = r.member_id
JOIN title t ON t.title_id = r.title_id
WHERE r.rating >= 4.5
ORDER BY r.rating DESC, m.username;

-- Query 7 (advanced): Every title with its number of reviews and its average rating, including titles nobody has reviewed.
SELECT t.title_id,
       t.title_name,
       COUNT(r.rating)         AS review_count,
       ROUND(AVG(r.rating), 2) AS avg_rating
FROM title t
LEFT JOIN review r ON r.title_id = t.title_id
GROUP BY t.title_id, t.title_name
ORDER BY avg_rating DESC NULLS LAST, t.title_name;

-- Query 8 (advanced): Genres with at least three titles, with their number of titles, number of reviews and average rating.
SELECT g.genre_name,
       COUNT(DISTINCT tg.title_id) AS titles,
       COUNT(r.rating)             AS reviews,
       ROUND(AVG(r.rating), 2)     AS avg_rating
FROM genre g
JOIN title_genre tg ON tg.genre_id = g.genre_id
LEFT JOIN review r ON r.title_id = tg.title_id
GROUP BY g.genre_name
HAVING COUNT(DISTINCT tg.title_id) >= 3
ORDER BY avg_rating DESC;

-- Query 9 (advanced): Titles whose average rating is above the average of all reviews.
SELECT t.title_name,
       ROUND(AVG(r.rating), 2) AS avg_rating
FROM title t
JOIN review r ON r.title_id = t.title_id
GROUP BY t.title_id, t.title_name
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY avg_rating DESC, t.title_name;

-- Query 10 (advanced): Titles a member watched but never reviewed.
SELECT m.username, t.title_name, w.watched_date
FROM watch w
JOIN member m ON m.member_id = w.member_id
JOIN title t ON t.title_id = w.title_id
WHERE NOT EXISTS (SELECT 1
                  FROM review r
                  WHERE r.member_id = w.member_id
                    AND r.title_id = w.title_id)
ORDER BY m.username, w.watched_date;

-- Query M1 (basic): Titles that are not in English and were released after 2000.
SELECT title_name, release_year, original_language
FROM title
WHERE original_language <> 'English'
  AND release_year > 2000
ORDER BY release_year DESC, title_name;

-- Query M2 (basic): Movies longer than 130 minutes, with the runtime split into whole hours, leftover minutes and decimal hours.
SELECT title_id,
       runtime_minutes,
       runtime_minutes / 60                           AS hours,
       runtime_minutes % 60                           AS minutes,
       ROUND(runtime_minutes / 60.0, 2)               AS decimal_hours
FROM movie
WHERE runtime_minutes > 130
ORDER BY runtime_minutes DESC;

-- Query M3 (basic): Viewings that were watched two or more times or on or after 1 June 2025, with a reminder date 30 days after the watch date.
SELECT member_id, title_id, watched_date, times_watched,
       watched_date + 30 AS rewatch_reminder
FROM watch
WHERE times_watched >= 2
   OR watched_date >= '2025-06-01'
ORDER BY watched_date, member_id;

-- Query M4 (basic): Titles whose synopsis contains the word family, crew or girl.
SELECT title_name, release_year, age_rating
FROM title
WHERE synopsis LIKE '%family%'
   OR synopsis LIKE '%crew%'
   OR synopsis LIKE '%girl%'
ORDER BY release_year;

-- Query M5 (basic): Every follow relationship that involves member 1, either as the follower or as the person followed.
SELECT follower_id, followed_id, follow_date
FROM follow
WHERE follower_id = 1
   OR followed_id = 1
ORDER BY follow_date DESC, follower_id;

-- Query M6 (advanced): Every director with the titles they directed.
SELECT UPPER(p.last_name) || ', ' || p.first_name AS director,
       t.title_name,
       t.release_year
FROM credit c
JOIN person p ON p.person_id = c.person_id
JOIN title t ON t.title_id = c.title_id
WHERE c.credit_type = 'Director'
ORDER BY t.release_year, t.title_name;

-- Query M7 (advanced): The number of members who have each title on their watchlist, including titles that are on nobody’s watchlist.
SELECT t.title_name,
       COUNT(wl.member_id) AS on_watchlists
FROM title t
LEFT JOIN watchlist wl ON wl.title_id = t.title_id
GROUP BY t.title_id, t.title_name
ORDER BY on_watchlists DESC, t.title_name;

-- Query M8 (advanced): Members who watched at least three different titles, with the number of titles, the total number of viewings and the latest watch date.
SELECT m.username,
       COUNT(*)             AS titles_watched,
       SUM(w.times_watched) AS total_viewings,
       MAX(w.watched_date) AS last_watched
FROM member m
JOIN watch w ON w.member_id = m.member_id
GROUP BY m.member_id, m.username
HAVING COUNT(*) >= 3
ORDER BY titles_watched DESC, m.username;

-- Query M9 (advanced): Movies longer than the average movie, and by how many minutes.
SELECT t.title_name,
       mo.runtime_minutes,
       ROUND(mo.runtime_minutes
              - (SELECT AVG(runtime_minutes) FROM movie), 1) AS minutes_above_average
FROM movie mo
JOIN title t ON t.title_id = mo.title_id
WHERE mo.runtime_minutes > (SELECT AVG(runtime_minutes) FROM movie)
ORDER BY mo.runtime_minutes DESC;

-- Query M10 (advanced): Reviews where the member rated a title higher than that member’s own average rating.
SELECT m.username,
       t.title_name,
       r.rating,
       (SELECT ROUND(AVG(r2.rating), 2)
        FROM review r2
        WHERE r2.member_id = r.member_id) AS member_average
FROM review r
JOIN member m ON m.member_id = r.member_id
JOIN title t ON t.title_id = r.title_id
WHERE r.rating > (SELECT AVG(r2.rating)
                   FROM review r2
                   WHERE r2.member_id = r.member_id)
ORDER BY m.username, r.rating DESC;

