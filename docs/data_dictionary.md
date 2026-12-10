# Data Dictionary — Social Media Analytics

This document describes the tables and columns defined in the supplied `social_media_analytics_dataset.sql` script. It reflects the schema declarations in that file; it does not infer additional constraints or indexes.

## Database

- Database name: `Social_Media`
- Storage engine: InnoDB
- Character set: UTF8MB4

## 1. `users`

Stores social-media account details.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `user_id` | INT | PRIMARY KEY | Unique identifier for a user. |
| `username` | VARCHAR(50) | NOT NULL | User's username. |
| `join_date` | DATE | — | Date the user joined the platform. |
| `country` | VARCHAR(150) | — | Country associated with the user. |

## 2. `posts`

Stores posts created by users.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `post_id` | INT | PRIMARY KEY | Unique identifier for a post. |
| `user_id` | INT | NOT NULL; FOREIGN KEY → `users.user_id` | User who created the post. |
| `content` | TEXT | — | Text content of the post. |
| `created_at` | DATETIME | — | Date and time the post was created. |

Relationship: One user can be associated with multiple posts.

## 3. `comments`

Stores comments made by users on posts.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `comment_id` | INT | PRIMARY KEY | Unique identifier for a comment. |
| `post_id` | INT | NOT NULL; FOREIGN KEY → `posts.post_id` | Post receiving the comment. |
| `user_id` | INT | NOT NULL; FOREIGN KEY → `users.user_id` | User who wrote the comment. |
| `comment_text` | TEXT | — | Comment content. |
| `created_at` | DATETIME | — | Date and time the comment was created. |

Relationships: A post can have multiple comments, and a user can write multiple comments.

## 4. `likes`

Stores likes made by users on posts.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `like_id` | INT | PRIMARY KEY | Unique identifier for a like record. |
| `post_id` | INT | NOT NULL; FOREIGN KEY → `posts.post_id` | Post that received the like. |
| `user_id` | INT | NOT NULL; FOREIGN KEY → `users.user_id` | User who gave the like. |
| `created_at` | DATETIME | — | Date and time the like was recorded. |

Relationships: A post can have multiple like records, and a user can like multiple posts.

## 5. `followers`

Stores directed follower relationships between users.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `follower_id` | INT | PRIMARY KEY | Unique identifier for a follower relationship record. |
| `user_id` | INT | NOT NULL; FOREIGN KEY → `users.user_id` | Account being followed. |
| `follower_user_id` | INT | NOT NULL; FOREIGN KEY → `users.user_id` | Account that follows `user_id`. |
| `follow_date` | DATE | — | Date the follow relationship was recorded. |

Important interpretation: In this schema, `follower_user_id` is the follower, while `user_id` is the account being followed. A mutual-follow relationship is represented by a second row with these two user IDs reversed.

## 6. `hashtags`

Stores hashtag names and their categories.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `hashtag_id` | INT | PRIMARY KEY | Unique identifier for a hashtag. |
| `tag_name` | VARCHAR(50) | NOT NULL | Hashtag text/name. |
| `category` | VARCHAR(50) | — | Category associated with the hashtag. |

## 7. `post_hashtags`

Associates posts with hashtags. This is the junction table for the many-to-many relationship between posts and hashtags.

| Column | Data type | Constraints | Description |
|---|---|---|---|
| `id` | INT | PRIMARY KEY | Unique identifier for the mapping record. |
| `post_id` | INT | NOT NULL; FOREIGN KEY → `posts.post_id` | Post associated with the hashtag. |
| `hashtag_id` | INT | NOT NULL; FOREIGN KEY → `hashtags.hashtag_id` | Hashtag associated with the post. |

Relationship: A post can be associated with multiple hashtags, and a hashtag can be associated with multiple posts.

## Relationship summary

| Parent table | Child table | Relationship through |
|---|---|---|
| `users` | `posts` | `posts.user_id` |
| `users` | `comments` | `comments.user_id` |
| `users` | `likes` | `likes.user_id` |
| `users` | `followers` | `followers.user_id` and `followers.follower_user_id` |
| `posts` | `comments` | `comments.post_id` |
| `posts` | `likes` | `likes.post_id` |
| `posts` | `post_hashtags` | `post_hashtags.post_id` |
| `hashtags` | `post_hashtags` | `post_hashtags.hashtag_id` |

## Schema notes

- The supplied schema declares primary keys and the foreign keys listed above.
- The script does not declare explicit `UNIQUE` constraints on `username`, `tag_name`, user/post pairs in `likes`, or post/hashtag pairs in `post_hashtags`.
- The script does not declare explicit secondary indexes.
- Column nullability is marked as `NOT NULL` only where shown in the table definitions. A dash in the Constraints column means no additional constraint is declared for that column in the supplied `CREATE TABLE` statement.
- The dataset script credits Devdatta Supnekar. Preserve that attribution and verify the source's redistribution terms before publishing the dataset dump.
