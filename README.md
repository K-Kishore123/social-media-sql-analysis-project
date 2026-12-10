# Social Media Analytics Using MySQL

A MySQL portfolio project that analyzes social-media activity, content performance, follower relationships, hashtag usage, and country-level engagement.

**Author:** K KISHORE  
**GitHub:** [K-Kishore123](https://github.com/K-Kishore123)

---

## Project overview

This project uses SQL to explore a social-media dataset and answer practical business questions. The analysis focuses on user activity, popular posts, likes and comments, hashtags, follower networks, posting patterns, and country-level comparisons.

The repository includes the SQL analysis script, database setup script, documentation, and screenshots of selected query outputs.

## Project objectives

- Measure user activity using posts and comments.
- Identify highly liked posts and their creators.
- Compare average likes per post across countries.
- Find hashtags used across many posts.
- Rank users by follower count.
- Identify users who follow others but have never liked or commented on a post.
- Compare likes and comments associated with hashtags.
- Explore posting activity by hour and weekday.
- Identify users with no posts, likes, or comments.
- Compare the number of followed users across countries.
- Explore additional user, hashtag, and country-level analysis.

## Tools and technologies

- **Database:** MySQL
- **SQL client:** MySQL Workbench
- **Version control:** Git
- **Repository hosting:** GitHub

## Database overview

The database is named `Social_Media` and contains seven tables:

| Table | Purpose |
|---|---|
| `users` | Stores user account details, join date, and country. |
| `posts` | Stores posts created by users. |
| `comments` | Stores comments made by users on posts. |
| `likes` | Stores likes given by users to posts. |
| `followers` | Stores directed follower relationships between users. |
| `hashtags` | Stores hashtag names and categories. |
| `post_hashtags` | Maps posts to their associated hashtags. |

The `post_hashtags` table links posts and hashtags in a many-to-many relationship. The `followers` table records both the account being followed (`user_id`) and the account doing the following (`follower_user_id`).

For column names, data types, keys, and relationship details, see [`docs/data_dictionary.md`](docs/data_dictionary.md).

## Analysis included

The analysis script contains **10 main business questions**. Posting activity is explored in two separate queries (hour and weekday), followed by **4 bonus analyses**.

### Main business questions

| No. | Analysis | What it answers |
|---|---|---|
| Q1 | Most Active Users | Which users have the highest combined number of posts and comments? |
| Q2 | Most Liked Posts and Creators | Which posts received the most likes, and who created them? |
| Q3 | Countries by Average Likes per Post | Which countries have the highest average likes per post? Posts with zero likes are included in the average. |
| Q4 | Trending Hashtags | Which hashtags are associated with more than 20 posts? |
| Q5 | Top Users by Follower Count | Which users have the largest follower counts? |
| Q6 | Users Who Follow Others but Never Interacted | Which users follow at least one account but have never liked or commented on any post? |
| Q7 | Hashtag Engagement | What are the total likes and comments associated with posts carrying each hashtag? |
| Q8A | Busiest Posting Hours | During which hours are the most posts created? |
| Q8B | Busiest Posting Days | Which weekdays have the highest posting activity? |
| Q9 | Inactive Users | Which users have never posted, liked, or commented? |
| Q10 | Countries with the Most Followed Users | Which countries have the most users with at least one follower? |

### Bonus analyses

1. **Average Interactions per Post by User** — calculates average likes plus comments per post for each user. This is an average interaction count, not an engagement percentage.
2. **Mutual Followers** — identifies pairs of users who follow each other.
3. **Most Used Hashtags by the Top Five Users by Follower Count** — examines hashtag usage among the five users with the largest follower counts.
4. **Country-wise Engagement Leaderboard** — compares likes and comments on posts by the creator's country.

The full business-question list is available in [`docs/business_questions.md`](docs/business_questions.md).

## SQL concepts demonstrated

- Filtering and sorting: `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT`
- Joins: `INNER JOIN`, `LEFT JOIN`, and self joins
- Aggregation: `COUNT()`, `SUM()`, `AVG()`, `GROUP BY`, and `HAVING`
- Subqueries and derived tables
- Correlated subqueries with `EXISTS` and `NOT EXISTS`
- NULL handling with `COALESCE`
- Conditional and numeric expressions
- Date/time analysis with `HOUR()`, `DAYNAME()`, and `DAYOFWEEK()`

## Repository structure

```text
social-media-sql-analysis-project/
├── README.md
├── social_media_analysis.sql
├── database/
│   └── social_media_analytics_dataset.sql
├── docs/
│   ├── business_questions.md
│   └── data_dictionary.md
└── screenshots/
    ├── Q1_Most_Active_Users.png
    ├── Q2_Most_Liked_Posts.png
    ├── Q5_Top_Influencers.png
    └── Q7_Hashtag_Engagement.png
```

## How to run the project

### Prerequisites

- MySQL Server
- MySQL Workbench or another MySQL client that can execute `.sql` scripts

### Setup and execution

1. Clone or download this repository.
2. Open `database/social_media_analytics_dataset.sql` in MySQL Workbench.
3. Execute the dataset setup script to create and populate the `Social_Media` database.
4. Confirm that the database and tables are available:

   ```sql
   USE Social_Media;
   SHOW TABLES;
   ```

5. Open `social_media_analysis.sql`.
6. Run the database validation section at the beginning of the file.
7. Execute the analysis queries and review each result grid.

The analysis queries expect the database and tables to match the supplied setup script. Results depend on the data loaded into the database.

## Selected query screenshots

The `screenshots/` folder contains result screenshots captured from MySQL Workbench:

### Q1 — Most Active Users

![Most Active Users query output](screenshots/Q1_Most_Active_Users.png)

### Q2 — Most Liked Posts

![Most Liked Posts query output](screenshots/Q2_Most_Liked_Posts.png)

### Q5 — Top Users by Follower Count

![Top Influencers query output](screenshots/Q5_Top_Influencers.png)

### Q7 — Hashtag Engagement

![Hashtag Engagement query output](screenshots/Q7_Hashtag_Engagement.png)

## Notes on interpreting the results

- In Q3, the average is based on likes per post and includes posts with zero likes.
- In Q6, “never interacted” means the user has no like records and no comment records. It does not mean the user has never interacted with the accounts they follow.
- In Q7, a post associated with more than one hashtag contributes its likes and comments to each associated hashtag.
- In Q10, a user is counted as a followed user when at least one follower relationship exists. The query does not apply a separate follower-count threshold.
- Bonus 1 reports an average number of interactions per post, not a percentage-based engagement rate.

## Dataset and reuse note

The database setup script is included in `database/`. Before making this repository public or redistributing the dataset file, verify that its original source terms allow redistribution. If permission is unclear or does not allow redistribution, remove the dataset dump from the public repository and provide an appropriate source/setup reference instead.

## Conclusion

This project demonstrates how MySQL can be used to investigate social-media activity and engagement through joins, aggregations, subqueries, date/time functions, and relationship analysis. The query outputs can help explore user activity, content popularity, hashtag performance, and follower patterns.

---

*For questions, suggestions, or feedback, you can connect through the GitHub profile linked above.*
