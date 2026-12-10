/*
===============================================================================
PROJECT: Social Media Analytics Using MySQL
FILE: social_media_analysis.sql
PURPOSE: Business analysis of users, posts, comments, likes, followers,
         hashtags, and country-wise activity.

DATABASE: Social_Media
SOURCE DATASET: social_media_analytics_dataset.sql
AUTHOR: [Add your name]

HOW TO USE:
1. Run database/social_media_analytics_dataset.sql first.
2. Confirm that the seven tables and their data are loaded.
3. Run this file in MySQL Workbench or another MySQL client.
4. Review each result set under its corresponding business question.

NOTE:
- This file contains analytical queries only.
- Query outputs depend on the contents of the supplied dataset.
- The dataset file credits its original author. Preserve that attribution
  and verify redistribution permission before publishing the dataset itself.
===============================================================================
*/

USE Social_Media;

-- ============================================================================
-- 0. DATABASE VALIDATION
-- Run these checks before executing the analysis.
-- ============================================================================

SHOW TABLES;

SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'posts', COUNT(*) FROM posts
UNION ALL
SELECT 'comments', COUNT(*) FROM comments
UNION ALL
SELECT 'likes', COUNT(*) FROM likes
UNION ALL
SELECT 'followers', COUNT(*) FROM followers
UNION ALL
SELECT 'hashtags', COUNT(*) FROM hashtags
UNION ALL
SELECT 'post_hashtags', COUNT(*) FROM post_hashtags;


-- ============================================================================
-- Q1. MOST ACTIVE USERS (POSTS + COMMENTS)
-- Business question:
-- Which users have the highest combined number of posts and comments?
--
-- Approach:
-- Aggregate posts and comments separately by user, then join those results
-- to users. This avoids multiplying post rows by comment rows.
--
-- Concepts: LEFT JOIN, derived tables, COUNT, GROUP BY, COALESCE,
--           ORDER BY, LIMIT.
-- ============================================================================

SELECT
    u.user_id,
    u.username,
    COALESCE(p.total_posts, 0) AS total_posts,
    COALESCE(c.total_comments, 0) AS total_comments,
    COALESCE(p.total_posts, 0) + COALESCE(c.total_comments, 0)
        AS total_activity
FROM users AS u
LEFT JOIN (
    SELECT
        user_id,
        COUNT(*) AS total_posts
    FROM posts
    GROUP BY user_id
) AS p
    ON u.user_id = p.user_id
LEFT JOIN (
    SELECT
        user_id,
        COUNT(*) AS total_comments
    FROM comments
    GROUP BY user_id
) AS c
    ON u.user_id = c.user_id
ORDER BY
    total_activity DESC,
    u.user_id ASC
LIMIT 10;


-- ============================================================================
-- Q2. MOST LIKED POSTS AND CREATORS
-- Business question:
-- Which 10 posts received the highest number of likes, and who created them?
--
-- Approach:
-- Join posts to their creators and left join likes so that posts with zero
-- likes are also retained. COUNT(l.like_id) counts only actual likes.
--
-- Concepts: INNER JOIN, LEFT JOIN, COUNT, GROUP BY, ORDER BY, LIMIT.
-- ============================================================================

SELECT
    p.post_id,
    u.username,
    COUNT(l.like_id) AS total_likes
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.user_id
LEFT JOIN likes AS l
    ON p.post_id = l.post_id
GROUP BY
    p.post_id,
    u.user_id,
    u.username
ORDER BY
    total_likes DESC,
    p.post_id ASC
LIMIT 10;


-- ============================================================================
-- Q3. COUNTRIES WITH THE HIGHEST AVERAGE LIKES PER POST
-- Business question:
-- Among countries whose users have published posts, which countries have the
-- highest average number of likes per post?
--
-- Approach:
-- Count likes for each post first. Then associate each post with its creator's
-- country and calculate the country-level average. Posts with no likes count
-- as zero.
--
-- Concepts: INNER JOIN, LEFT JOIN, derived table, COUNT, AVG, IFNULL,
--           GROUP BY, ROUND, ORDER BY.
-- ============================================================================

SELECT
    u.country,
    ROUND(AVG(COALESCE(l.like_count, 0)), 2) AS avg_likes_per_post
FROM users AS u
INNER JOIN posts AS p
    ON u.user_id = p.user_id
LEFT JOIN (
    SELECT
        post_id,
        COUNT(*) AS like_count
    FROM likes
    GROUP BY post_id
) AS l
    ON p.post_id = l.post_id
GROUP BY
    u.country
ORDER BY
    avg_likes_per_post DESC,
    u.country ASC;


-- ============================================================================
-- Q4. TRENDING HASHTAGS (USED IN MORE THAN 20 POSTS)
-- Business question:
-- Which hashtags are associated with more than 20 posts?
--
-- Approach:
-- Join hashtags to the bridge table that maps hashtags to posts, count the
-- associated posts, and filter aggregated results with HAVING.
--
-- Concepts: INNER JOIN, COUNT, GROUP BY, HAVING, ORDER BY.
-- ============================================================================

SELECT
    h.hashtag_id,
    h.tag_name,
    COUNT(ph.post_id) AS total_posts
FROM hashtags AS h
INNER JOIN post_hashtags AS ph
    ON h.hashtag_id = ph.hashtag_id
GROUP BY
    h.hashtag_id,
    h.tag_name
HAVING COUNT(ph.post_id) > 20
ORDER BY
    total_posts DESC,
    h.tag_name ASC;


-- ============================================================================
-- Q5. TOP USERS BY FOLLOWER COUNT
-- Business question:
-- Which users have the largest number of followers?
--
-- Schema interpretation:
-- In followers, user_id is the account being followed and follower_user_id
-- is the account doing the following.
--
-- Concepts: LEFT JOIN, COUNT, GROUP BY, ORDER BY, LIMIT.
-- ============================================================================

SELECT
    u.user_id,
    u.username,
    COUNT(f.follower_user_id) AS total_followers
FROM users AS u
LEFT JOIN followers AS f
    ON u.user_id = f.user_id
GROUP BY
    u.user_id,
    u.username
ORDER BY
    total_followers DESC,
    u.user_id ASC
LIMIT 10;


-- ============================================================================
-- Q6. USERS WHO FOLLOW OTHERS BUT HAVE NEVER LIKED OR COMMENTED
-- Business question:
-- Which users follow at least one account but have never liked a post or
-- commented on a post?
--
-- Approach:
-- EXISTS verifies that the user follows someone. NOT EXISTS checks that the
-- user has no like records and no comment records.
--
-- Concepts: EXISTS, NOT EXISTS, correlated subqueries.
-- ============================================================================

SELECT
    u.user_id,
    u.username
FROM users AS u
WHERE EXISTS (
    SELECT 1
    FROM followers AS f
    WHERE f.follower_user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM likes AS l
    WHERE l.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM comments AS c
    WHERE c.user_id = u.user_id
)
ORDER BY
    u.user_id ASC;


-- ============================================================================
-- Q7. HASHTAGS WITH THE HIGHEST ENGAGEMENT
-- Business question:
-- Which hashtags are associated with the highest number of likes and comments?
--
-- Approach:
-- Count distinct likes and comments for the posts associated with each
-- hashtag. DISTINCT prevents a post's likes and comments from being
-- multiplied by the join between likes and comments.
--
-- Interpretation:
-- Engagement here means likes + comments attributed to posts carrying a
-- hashtag. A post with multiple hashtags contributes its interactions to
-- each associated hashtag.
--
-- Concepts: INNER JOIN, LEFT JOIN, COUNT(DISTINCT), GROUP BY, ORDER BY.
-- ============================================================================

SELECT
    h.hashtag_id,
    h.tag_name,
    COALESCE(l.total_likes, 0) AS total_likes,
    COALESCE(c.total_comments, 0) AS total_comments,
    COALESCE(l.total_likes, 0) + COALESCE(c.total_comments, 0)
        AS total_engagement
FROM hashtags AS h
INNER JOIN (
    SELECT DISTINCT hashtag_id
    FROM post_hashtags
) AS used_hashtags
    ON h.hashtag_id = used_hashtags.hashtag_id
LEFT JOIN (
    SELECT
        ph.hashtag_id,
        COUNT(DISTINCT lk.like_id) AS total_likes
    FROM post_hashtags AS ph
    INNER JOIN likes AS lk
        ON ph.post_id = lk.post_id
    GROUP BY ph.hashtag_id
) AS l
    ON h.hashtag_id = l.hashtag_id
LEFT JOIN (
    SELECT
        ph.hashtag_id,
        COUNT(DISTINCT cm.comment_id) AS total_comments
    FROM post_hashtags AS ph
    INNER JOIN comments AS cm
        ON ph.post_id = cm.post_id
    GROUP BY ph.hashtag_id
) AS c
    ON h.hashtag_id = c.hashtag_id
ORDER BY
    total_engagement DESC,
    h.tag_name ASC;


-- ============================================================================
-- Q8A. BUSIEST POSTING HOURS
-- Business question:
-- During which hours are the most posts published?
--
-- Concepts: HOUR, COUNT, GROUP BY, ORDER BY.
-- ============================================================================

SELECT
    HOUR(created_at) AS posting_hour,
    COUNT(*) AS total_posts
FROM posts
WHERE created_at IS NOT NULL
GROUP BY HOUR(created_at)
ORDER BY
    total_posts DESC,
    posting_hour ASC;


-- ============================================================================
-- Q8B. BUSIEST POSTING DAYS
-- Business question:
-- Which days of the week have the highest posting activity?
--
-- Concepts: DAYNAME, COUNT, GROUP BY, ORDER BY.
-- ============================================================================

SELECT
    DAYOFWEEK(created_at) AS posting_day_number,
    DAYNAME(created_at) AS posting_day,
    COUNT(*) AS total_posts
FROM posts
WHERE created_at IS NOT NULL
GROUP BY
    DAYOFWEEK(created_at),
    DAYNAME(created_at)
ORDER BY
    total_posts DESC,
    posting_day_number ASC;


-- ============================================================================
-- Q9. INACTIVE USERS
-- Business question:
-- Which users have never created a post, liked a post, or commented on a post?
--
-- Approach:
-- NOT EXISTS independently checks the three activity tables. This avoids
-- creating large intermediate row combinations from multiple LEFT JOINs.
--
-- Concepts: NOT EXISTS, correlated subqueries.
-- ============================================================================

SELECT
    u.user_id,
    u.username
FROM users AS u
WHERE NOT EXISTS (
    SELECT 1
    FROM posts AS p
    WHERE p.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM likes AS l
    WHERE l.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM comments AS c
    WHERE c.user_id = u.user_id
)
ORDER BY
    u.user_id ASC;


-- ============================================================================
-- Q10. COUNTRIES WITH THE MOST FOLLOWED USERS
-- Business question:
-- How many users with at least one follower are there in each country?
--
-- Note:
-- This query treats a user with one or more followers as an influencer
-- candidate. It does not apply a minimum follower threshold.
--
-- Concepts: INNER JOIN, COUNT(DISTINCT), GROUP BY, ORDER BY.
-- ============================================================================

SELECT
    u.country,
    COUNT(DISTINCT u.user_id) AS users_with_followers
FROM users AS u
INNER JOIN followers AS f
    ON u.user_id = f.user_id
GROUP BY
    u.country
ORDER BY
    users_with_followers DESC,
    u.country ASC;


-- ============================================================================
-- BONUS 1. AVERAGE INTERACTIONS PER POST BY USER
-- Business question:
-- On average, how many likes and comments do each user's posts receive?
--
-- Formula:
-- (Total likes on user's posts + total comments on user's posts)
-- / Number of posts created by the user.
--
-- Important:
-- This is an average interactions-per-post metric, not a percentage.
-- Likes and comments are aggregated separately to avoid join multiplication.
--
-- Concepts: derived tables, LEFT JOIN, COUNT, COALESCE, NULLIF, ROUND.
-- ============================================================================

SELECT
    u.user_id,
    u.username,
    COALESCE(p.total_posts, 0) AS total_posts,
    COALESCE(l.total_likes, 0) AS total_likes,
    COALESCE(c.total_comments, 0) AS total_comments,
    COALESCE(l.total_likes, 0) + COALESCE(c.total_comments, 0)
        AS total_interactions,
    ROUND(
        (COALESCE(l.total_likes, 0) + COALESCE(c.total_comments, 0))
        / NULLIF(p.total_posts, 0),
        2
    ) AS avg_interactions_per_post
FROM users AS u
LEFT JOIN (
    SELECT
        user_id,
        COUNT(*) AS total_posts
    FROM posts
    GROUP BY user_id
) AS p
    ON u.user_id = p.user_id
LEFT JOIN (
    SELECT
        p.user_id,
        COUNT(*) AS total_likes
    FROM posts AS p
    INNER JOIN likes AS l
        ON p.post_id = l.post_id
    GROUP BY p.user_id
) AS l
    ON u.user_id = l.user_id
LEFT JOIN (
    SELECT
        p.user_id,
        COUNT(*) AS total_comments
    FROM posts AS p
    INNER JOIN comments AS c
        ON p.post_id = c.post_id
    GROUP BY p.user_id
) AS c
    ON u.user_id = c.user_id
ORDER BY
    avg_interactions_per_post DESC,
    u.user_id ASC;


-- ============================================================================
-- BONUS 2. MUTUAL FOLLOWERS
-- Business question:
-- Which pairs of users follow each other?
--
-- Schema interpretation:
-- f1: user_id is followed by follower_user_id.
-- A reciprocal row must exist with these two IDs reversed.
--
-- The ID comparison returns each mutual pair only once.
--
-- Concepts: SELF JOIN, INNER JOIN, comparison conditions.
-- ============================================================================

SELECT
    f1.user_id AS user_one_id,
    f1.follower_user_id AS user_two_id
FROM followers AS f1
INNER JOIN followers AS f2
    ON f1.user_id = f2.follower_user_id
   AND f1.follower_user_id = f2.user_id
WHERE f1.user_id < f1.follower_user_id
ORDER BY
    user_one_id ASC,
    user_two_id ASC;


-- ============================================================================
-- BONUS 3. MOST USED HASHTAGS BY THE TOP 5 USERS BY FOLLOWER COUNT
-- Business question:
-- Which hashtags appear most frequently in posts created by the five users
-- with the highest follower counts?
--
-- Approach:
-- First select the five users with the largest follower counts. Then count
-- hashtag-to-post mappings for posts created by those users.
--
-- Note:
-- Users are ranked by follower count. User ID provides deterministic
-- ordering when follower counts are tied.
--
-- Concepts: derived table, GROUP BY, COUNT, JOIN, ORDER BY, LIMIT.
-- ============================================================================

SELECT
    h.hashtag_id,
    h.tag_name,
    COUNT(ph.id) AS hashtag_usage_count
FROM hashtags AS h
INNER JOIN post_hashtags AS ph
    ON h.hashtag_id = ph.hashtag_id
INNER JOIN posts AS p
    ON ph.post_id = p.post_id
INNER JOIN (
    SELECT
        f.user_id
    FROM followers AS f
    GROUP BY f.user_id
    ORDER BY
        COUNT(*) DESC,
        f.user_id ASC
    LIMIT 5
) AS top_five_users
    ON p.user_id = top_five_users.user_id
GROUP BY
    h.hashtag_id,
    h.tag_name
ORDER BY
    hashtag_usage_count DESC,
    h.tag_name ASC
LIMIT 5;


-- ============================================================================
-- BONUS 4. COUNTRY-WISE ENGAGEMENT LEADERBOARD
-- Business question:
-- How many likes and comments are received by posts created by users in
-- each country?
--
-- Approach:
-- Aggregate likes and comments by post separately, then total those metrics
-- by the country of the post creator. This avoids join multiplication.
--
-- Concepts: derived tables, LEFT JOIN, SUM, COALESCE, GROUP BY, ORDER BY.
-- ============================================================================

SELECT
    u.country,
    SUM(COALESCE(l.total_likes, 0)) AS total_likes,
    SUM(COALESCE(c.total_comments, 0)) AS total_comments,
    SUM(COALESCE(l.total_likes, 0))
        + SUM(COALESCE(c.total_comments, 0)) AS total_engagement
FROM users AS u
INNER JOIN posts AS p
    ON u.user_id = p.user_id
LEFT JOIN (
    SELECT
        post_id,
        COUNT(*) AS total_likes
    FROM likes
    GROUP BY post_id
) AS l
    ON p.post_id = l.post_id
LEFT JOIN (
    SELECT
        post_id,
        COUNT(*) AS total_comments
    FROM comments
    GROUP BY post_id
) AS c
    ON p.post_id = c.post_id
GROUP BY
    u.country
ORDER BY
    total_engagement DESC,
    u.country ASC;


-- ============================================================================
-- END OF PROJECT ANALYSIS
-- ============================================================================
