# Game Coach Pro Supabase Auth Setup

The prototype now has email/password and Google login buttons. It still falls back to local browser accounts until these two values are added in `game-coach-pro.js`:

```js
const SUPABASE_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
```

## Supabase Project Steps

1. Create a Supabase project.
2. Copy the project URL and anon public key from Project Settings > API.
3. Paste those values into `game-coach-pro.js`.
4. In Supabase Auth, enable Email provider.
5. In Supabase Auth, enable Google provider.
6. Add the app URL as an allowed redirect URL. For the local prototype, use the file path currently opened in the browser. For a hosted app, use the hosted domain.

## Recommended Next Database Tables

- profiles
- accessibility_preferences
- compatibility_wizard_answers
- user_games
- user_submitted_games
- ai_coach_memory

## Important

Do not store real passwords in app code or local storage for production. The current local account fallback is only for prototype testing. Supabase will securely handle passwords once configured.


## Database Setup

Run the SQL in [supabase-schema.sql](./supabase-schema.sql) inside the Supabase SQL Editor. It creates profiles, user_games, accessibility_preferences, compatibility_profiles, user_submitted_games, and coach_memory with row-level security policies.

## What Syncs First

Once the Supabase URL and anon key are added, the prototype is wired to sync:

- profile row creation
- onboarding completed flag
- saved games
- Own / Playing / Want game status

Next sync targets are compatibility wizard answers, accessibility preferences, and coach memory.
