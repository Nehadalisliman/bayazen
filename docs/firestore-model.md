# Bayazen data model (Firestore)

Project: `shoespage-295e7`. This document is the contract between the app and
the database. Field names are the ones the existing Dart models already read,
so both spellings are written where a model uses snake_case.

## Collections

### `categories`
| field | type | notes |
|---|---|---|
| id | number | stable number the UI uses (int) |
| name | string | Arabic label |
| title | string | same as name, kept for the screens that read `title` |
| created_at | timestamp | server time |

Doc id convention: `category_<id>`.

### `courses`
| field | type | notes |
|---|---|---|
| id | number | int id used by the models |
| name / title | string | course title, both kept |
| description | string | short Arabic description |
| categoryId | number | → `categories.id` |
| teacher / instructor | string | display name, «معلم» when unknown |
| celeb_id | number | legacy id of the teacher |
| studentsCount | number | shown on the cards |
| lessonsCount | number | shown on the progress card |
| image | string | URL; empty until Storage/billing is fixed |
| price | number | 0 for free |
| created_at / updated_at | timestamp | server time |

Doc id convention: `course_<slug>`.

### `chapters`
| field | type | notes |
|---|---|---|
| id | number | int id |
| title | string | chapter title |
| description | string | short description |
| courseId | string | doc id of the course |
| programId | string | same as courseId, read by the older screens |
| celeb_id | number | teacher id |
| library_id | number | 0 when the chapter has no library |
| created_at | timestamp | server time |

### `videos`
| field | type | notes |
|---|---|---|
| id | number | int id |
| title | string | lesson title |
| description | string | short description |
| link | string | video URL (YouTube/HLS/file); empty until she adds media |
| chapterId | number | → `chapters.id` |
| courseId | string | course doc id |
| celeb_id | number | teacher id |
| created_at | timestamp | server time |

### `libraries`
| field | type | notes |
|---|---|---|
| id | number | int id |
| title | string | library title |
| description | string | short description |
| programId | string | course doc id |
| celeb_id | number | teacher id |
| created_at | timestamp | server time |

### `stories`
| field | type | notes |
|---|---|---|
| id | number | int id |
| title / description | string | caption |
| image | string | image URL |
| celebId | number | author id |
| created_at | timestamp | server time |

### `students`, `celebs`, `enrollments`, `progress`, `submissions`,
### `ratings`, `quizzes`, `quizResults`, `certificates`, `messages`,
### `notifications`, `comments`, `assignments`, `announcements`,
### `liveSessions`, `lessonQuestions`
Written by the app through `FirebaseService`. Every document carries `id`
(number) and `created_at`/`updated_at` timestamps; user-owned documents carry
the owner's uid in `studentId`/`celebId`/`userId`.

## Indexes

Single-field indexes are automatic. Composite indexes worth creating when the
data grows:

1. `videos`: `chapterId` (asc) + `created_at` (desc)
2. `chapters`: `courseId` (asc) + `created_at` (asc)
3. `courses`: `categoryId` (asc) + `created_at` (desc)
4. `enrollments`: `studentId` (asc) + `courseId` (asc)
5. `notifications`: `userId` (asc) + `created_at` (desc)
6. `comments`: `videoId` (asc) + `created_at` (desc)

## Rules

`firestore.rules` and `storage.rules` in the repo root: public read for the
catalog, sign-in required for writes and for personal data, everything else
closed. Not deployed; review and test on a copy first.

## Seed

`lib/core/Services/seed_service.dart` runs on app start and writes one complete
course (categories, one course, three chapters, four lessons, two libraries)
only into collections that are empty. Running it twice changes nothing. The
video `link` fields are intentionally empty: media needs Storage, which needs
the paid plan, or an external URL she can paste.

## Images without Storage

The Spark plan cannot serve uploads. Until billing is enabled, images have to
be external URLs (a public image host, Drive share link, or her own hosting).
The app already falls back to a neutral placeholder when `image` is empty.
