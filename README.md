# Social Media Analytics Using MySQL

A SQL portfolio project that explores social-media activity and engagement across users, posts, comments, likes, followers, and hashtags.

## Project overview

This project uses MySQL to answer business questions about platform activity, popular content, hashtag usage, follower relationships, and country-level engagement.

The repository is organized so that another person can understand the analysis and, subject to the dataset's redistribution permissions, reproduce it.

## Project objectives

- Identify users with the highest combined post and comment activity.
- Find the most-liked posts and their creators.
- Compare average likes per post across countries.
- Identify frequently used hashtags.
- Rank users by follower count.
- Find users who follow others but have never liked or commented.
- Measure likes and comments associated with hashtags.
- Identify busy posting hours and days.
- Find users with no posting, liking, or commenting activity.
- Compare users with followers across countries.
- Explore additional engagement and follower-network questions.

## Repository structure

```text
social-media-sql-analysis/
├── README.md
├── social_media_analysis.sql
├── database/
│   └── social_media_analytics_dataset.sql
├── screenshots/
│   ├── Q1_Most_Active_Users.png
│   ├── Q2_Most_Liked_Posts.png
│   └── ...
└── docs/
    ├── data_dictionary.md
    └── business_questions.md
```

The `screenshots/` and `docs/` folders can be added as their contents are prepared. Keep the filenames consistent with the files actually committed to the repository.

## Database overview

The supplied dataset script is intended to create the `Social_Media` database and these seven tables:

| Table | Purpose |
|---|---|
| `users` | Social-media user details |
| `posts` | Posts created by users |
| `comments` | Comments and their authors |
| `likes` | Likes and the users who gave them |
| `followers` | Follower/followed-user relationships |
| `hashtags` | Hashtag details |
| `post_hashtags` | Mapping between posts and hashtags |

### Relationship notes

- A user can create multiple posts.
- A user can create multiple comments and likes.
- A post can receive multiple likes and comments.
- The `followers` table represents directed follower relationships.
- `post_hashtags` connects posts and hashtags in a many-to-many relationship.

Consult the dataset SQL file for the exact column definitions, keys, and constraints.

## Analysis included

### Main business analyses

1. **Most Active Users** — ranks users by combined posts and comments.
2. **Most Liked Posts and Creators** — finds the top posts by like count and displays their creators.
3. **Countries by Average Likes per Post** — calculates the average likes received by posts created by users in each country.
4. **Trending Hashtags** — finds hashtags used in more than 20 posts.
5. **Top Users by Follower Count** — ranks users by the number of followers.
6. **Followers Who Never Interacted** — finds users who follow at least one account but have never liked or commented on a post.
7. **Hashtags with the Highest Engagement** — totals likes and comments associated with posts carrying each hashtag.
8. **Busiest Posting Hours and Days** — analyzes posting activity by hour and day of week.
9. **Inactive Users** — finds users who have never posted, liked, or commented.
10. **Countries with the Most Followed Users** — counts users with at least one follower in each country.

### Bonus analyses

1. **Average Interactions per Post by User** — calculates average likes plus comments per post. This is an average count, not a percentage.
2. **Mutual Followers** — identifies pairs of users who follow each other.
3. **Most Used Hashtags by the Top Five Users by Follower Count** — finds popular hashtags in posts by the five users with the largest follower counts.
4. **Country-wise Engagement Leaderboard** — totals likes and comments on posts by creator country.

## SQL concepts demonstrated

- `SELECT`, `WHERE`, and `DISTINCT`
- `INNER JOIN` and `LEFT JOIN`
- Self joins
- Subqueries and derived tables
- `EXISTS` and `NOT EXISTS`
- Aggregate functions: `COUNT`, `SUM`, and `AVG`
- `GROUP BY` and `HAVING`
- `COALESCE` and `NULLIF`
- `ORDER BY` and `LIMIT`
- Date/time functions such as `HOUR`, `DAYNAME`, and `DAYOFWEEK`

## Requirements

- MySQL Server (use a version compatible with the SQL syntax in the scripts)
- MySQL Workbench or another MySQL client

## How to run

1. Obtain the dataset script from the `database/` directory, subject to its license and redistribution terms.
2. Open `database/social_media_analytics_dataset.sql` in MySQL Workbench.
3. Execute the dataset script to create and populate the database.
4. Confirm the database and tables exist:

   ```sql
   USE Social_Media;
   SHOW TABLES;
   ```

5. Open `social_media_analysis.sql`.
6. Execute the validation section first, then run the analysis queries.
7. Review the result grids. Query results depend on the dataset version.

## Screenshots

Add screenshots of actual MySQL query result grids to the `screenshots/` directory. Recommended examples:

- Most active users
- Most-liked posts
- Trending hashtags
- Top users by follower count
- Posting activity by hour/day
- Country-wise engagement

Only include screenshots captured from your own execution. Do not use illustrative or fabricated results.

## Dataset attribution and permissions

The supplied dataset SQL file contains an attribution to **Devdatta Supnekar**. Preserve that attribution.

Before making the dataset SQL file publicly downloadable, verify the original source's license or obtain permission to redistribute it. If redistribution is not permitted or the license is unclear, do not commit the dataset dump. Instead, provide the source reference and setup instructions where permitted.

## Notes and limitations

- “Engagement” in this project is defined per query. It may mean likes plus comments; it should not automatically be interpreted as a percentage or as every possible form of social-media engagement.
- The country-level average in analysis 3 is average likes per post, including posts with zero likes.
- The country-level analysis in question 10 counts users who have at least one follower; it does not apply a minimum influencer threshold.
- Actual findings should be described only after reviewing the executed query outputs.

## Author

**Name:** K KISHORE  
**GitHub:** [K-Kishore123](https://github.com/K-Kishore123)

---

*This project is intended for learning and demonstrating SQL-based data analysis. Update this README if the scripts, schema, dataset source, or analysis definitions change.*
