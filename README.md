# Mobile Feedback Backend

Supabase backend assets for the Flutter feedback app.

## Contents

- `supabase/config.toml`: local Supabase CLI configuration
- `supabase/migrations/20260624000100_create_feedback_backend.sql`: feedback table, storage bucket, and RLS policies

## Deploy To Supabase

```powershell
supabase link --project-ref <project-ref>
supabase db push
```

## Local Development

```powershell
supabase start
supabase db reset
```

The migration creates:

- `public.feedback`
- private storage bucket `feedback-images`
- anon/authenticated insert policy for feedback rows
- anon/authenticated upload policy for objects under `feedback/...`
- authenticated read policies for review access

The Flutter app needs the project URL and publishable key passed with `--dart-define`.
