# Meow Words — Quiz Arena Cat Edition

An English-vocabulary quiz made for **Final Exam Part 2** by **Azhar Sulaimanova**. The interface follows a pixel-art cat-club theme. Its 64-word deck mixes everyday English with cat vocabulary. Each round deals eight shuffled questions, gives 20 seconds per question, awards 10 points for a correct answer and adds a 5-point bonus at every third correct answer in a row.

## Student card

| Field | Value |
| --- | --- |
| Student | Azhar Sulaimanova |
| Project | 1 — Quiz Arena |
| Theme | Retro Terminal, pixel-cat edition — ink, paper, and leafy green |
| Data topic | 64 English vocabulary words, including cat vocabulary |
| Special rule | Shuffle 8 questions and their answer choices from the 64-word deck every game |
| Repository | https://github.com/azhara777tsm-png/sulaiazhar |
| Live app | Pending GitHub Pages setup |

## Run locally

This is a static app. From the project folder run:

```powershell
python -m http.server 8000
```

Open `http://127.0.0.1:8000`. The game works in demo mode with a built-in vocabulary deck and a local leaderboard. Open `tests.html` to run the self-tests.

## Connect Supabase

1. Create a Supabase project and open its SQL Editor.
2. Run the complete schema and seed data in `supabase.sql`. This creates the `questions` and `scores` tables, seeds 64 vocabulary questions, and enables row-level security policies for public reads and score inserts.
3. Copy the project URL and the **public anon/publishable key** from Project Settings → API into `config.js`:

   ```js
   window.QUIZ_CONFIG = Object.freeze({
     supabaseUrl: "https://YOUR-PROJECT.supabase.co",
     supabaseAnonKey: "YOUR_PUBLIC_ANON_KEY"
   });
   ```

4. Reload the page. The status badge should read `SUPABASE LIVE`; the question deck and top-ten leaderboard will load from the database.

Never place a database password or `service_role` key in this repository. The browser must use only the public anon/publishable key. RLS policies limit the public client to reading active questions, reading scores, and inserting validated scores. Correct answers are present in this educational browser app; a high-stakes quiz would validate answers on a server or Supabase Edge Function.

If the database is not configured or unreachable, the game shows a clear status message, uses the local question deck, and stores scores in this browser. Demo scores do not sync between devices.

## Deploy with GitHub Pages

The files are plain HTML, CSS and JavaScript, so no build command is needed.

1. Push the project files to the `main` branch of the public repository above.
2. In GitHub, open **Settings → Pages**.
3. Choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
4. Wait for the Pages build. Put the exact published URL in the Student card above and verify it in a private browser window.

The exam asks for at least eight real commits, one after each working step. Keep each commit focused on a completed change. The teacher's minute-60 change request is not included yet; when it arrives, implement it and begin that commit message with `CHANGE:`.

## Concept map

| Idea | Where it lives |
| --- | --- |
| Shuffle each new round | `logic.js` → `shuffle()` and `prepareGame()`; `app.js` calls `prepareGame()` at every start |
| Eight questions and 20-second timer | `app.js` → `startGame()`, `renderQuestion()` and `startTimer()` |
| 10 points plus streak bonus | `logic.js` → `evaluateAnswer()`; a third or sixth consecutive correct answer earns 5 extra points |
| Nickname validation | `logic.js` → `validateNickname()` |
| Database questions and score table | `supabase.sql`; `app.js` → `initialize()`, `loadLeaderboard()` and `saveScore()` |
| Public read/insert permissions | `supabase.sql` → row-level security policies |
| Pixel-cat layout, crisp SVG cat, scanlines, and responsive theme | `index.html` and `style.css` |
| 64-word local cat and English vocabulary deck | `questions.js`; matching Supabase seed rows in `supabase.sql` |
| Eight self-tests | `tests.html` and `tests-runner.js` |
| AI tools, data source, fallback and deployment notes | this `README.md` |

## Self-tests

Open `tests.html`. Eight checks cover array-safe shuffling, shuffled order, an eight-question round, base scoring, the streak bonus, streak reset, nickname validation and accuracy math. The exam requires at least five self-tests.

## AI log

Inputs used to build this project:

1. Student request: “сделай мне проект я Azhar Sulaimanova”.
2. Handout requirement: keep game rules in a separate `logic.js` and write five self-tests.
3. Follow-up request: “и добавь все что тут написано по приавилам”.
4. Design update: use the attached pixel cat reference throughout and expand the English word bank.

Mistake caught during development: the first scaffold only had a local demo, so it did not meet the database part of the rubric. It was corrected with the Supabase client integration, SQL schema, seed questions and RLS policies. The cloud connection still needs the student's project URL and public anon key in `config.js`.

## Two-minute code talk outline

1. `index.html` is the page structure and `style.css` holds the responsive pixel-cat theme and pixel art.
2. `questions.js` supplies a 64-word local fallback. With Supabase configured, `app.js` loads questions and scores from the database.
3. `logic.js` contains pure game rules, so it can be checked without rendering the page.
4. A new game calls `prepareGame()` to shuffle eight words and the answer choices. `evaluateAnswer()` calculates points and streak bonuses.
5. `tests.html` runs the rule checks. `supabase.sql` defines the tables and the public policies.

Practice explaining each part in your own words before the exam talk; this outline is a study aid, not a script to read.
