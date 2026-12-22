# CiniFind — Demo Build

This is a real, working start on CiniFind — not a throwaway demo. It
covers the core loop from the blueprint: **create a profile → search
the directory → request a booking → confirm → complete → rate.**

## What's included
- Email/password signup & login (Supabase Auth)
- Profile creation (name, age, role, experience, city, locality, skill tags, bio, portfolio link)
- Talent Directory with search (name / city / role filters)
- Booking request flow with a real status state machine: requested → confirmed → completed (or cancelled)
- Post-completion rating, auto-rolled into each profile's average rating and completed-bookings count
- Black + amber/gold dark theme throughout
- A minor-safety guardrail: signup blocks under-18 profiles outright (real guardian-linked flow is a later feature, not built yet — this stops the unsafe case rather than silently allowing it)

## What's deliberately NOT in this build yet
These are real, designed features from the blueprint that need more time or third-party services than this build window allowed. Each is flagged in code comments too, so nothing here should be mistaken for a bug:
- Masked contact / in-app chat (needs a telephony provider like Exotel or Knowlarity)
- Message scanning for off-platform contact-sharing attempts
- Dispute resolution flow (the `disputed` status exists in the database, just not wired into the UI)
- Guardian-linked minor accounts (currently: under-18 signup is blocked, not routed to a guardian flow)
- Payment/escrow (Razorpay Route / Cashfree) — this is V2 territory per the roadmap, no real money moves in this build
- Audition Board and Location Marketplace modules (both are later modules per the sequencing we locked)
- Which side can transition a booking to which status is enforced only in the Flutter UI right now, not yet at the database level — worth hardening before any real public use

## Setup — step by step

### 1. Create a Supabase project
Go to [supabase.com](https://supabase.com), create a free account if you don't have one, then **New Project**. Pick any name/region, set a database password (save it somewhere), and wait ~2 minutes for it to spin up.

### 2. Run the schema
In your new project: **SQL Editor** (left sidebar) → **New query** → paste the entire contents of `supabase/schema.sql` from this project → **Run**. This creates all three tables (profiles, bookings, ratings), sets up Row Level Security so people can only see/edit what they should, and adds triggers that keep ratings and completed-booking counts up to date automatically.

### 3. Turn off email confirmation (for faster testing)
Still in Supabase: **Authentication** → **Providers** → **Email** → turn off "Confirm email". This lets you sign up and log straight in during testing without needing to click a confirmation link in an inbox. (Turn this back on before any real public use.)

### 4. Get your API keys
**Project Settings** (gear icon) → **API**. Copy the **Project URL** and the **anon public** key.

### 5. Install Flutter dependencies
Open a terminal in this project's root folder and run:
```
flutter pub get
```

### 6. Run the app with your keys
```
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key-here
```
Replace the two values with what you copied in step 4. This keeps your real keys out of the source code itself.

### 7. Try it end to end
- Sign up as one user (e.g. "Director Test") → create a profile with role = Director
- Sign out, sign up as a second user (e.g. "Actor Test") → create a profile with role = Actor, city = Chennai
- Log back in as the director → search the directory → tap the actor's profile → Request Booking
- Log back in as the actor → go to Bookings tab → Confirm the request
- Either side → Mark as Completed → rate each other

## If something doesn't compile
I wrote this carefully, but I don't have a Flutter environment to actually run it myself before handing it to you — so treat the first `flutter pub get` / `flutter run` as the real first test. Most likely issues, if any come up, will be small: a package version mismatch (try `flutter pub upgrade` if `pub get` complains), or a typo surfaced by the analyzer. Bring back the exact error message and we'll fix it together.
