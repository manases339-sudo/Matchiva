# Matchiva

**Compliance gate:** Do not process real members’ face-verification data or launch biometric verification until the ODPC registration, DPIA, Kenyan biometric-data localization, processor contracts and legal review described in `ODPC_COMPLIANCE.md` are complete. A generic free Supabase region must not be assumed compliant for biometric data.

An original, mobile-first dating platform starter for Kenya. Built with Next.js, TypeScript, Tailwind CSS, Supabase and MediaPipe Face Landmarker.

## Current implementation
- Original Matchiva landing page and visual identity.
- Registration form with 18+ date check, phone/name/DOB/city/country, browser geolocation permission, terms acceptance.
- Browser camera access and MediaPipe face landmark challenge (head turn left, blink, head turn right in random order); selfie capture for review.
- Supabase Auth login and schema for profiles, likes/passes, matches, conversations, messages, payments, subscriptions, reports, blocks, notifications, admin roles and configurable plan prices.
- Admin review page with approval/rejection controls, protected by an `admins` table and RLS policies.
- Discovery page reads approved profiles and records likes/passes; mutual-like RPC creates match and conversation.
- Premium page intentionally does not claim payment success; payment providers are not yet configured.
- PWA manifest and legal-policy starter pages.

## Run locally
1. Install Node.js 20+.
2. Copy `.env.example` to `.env.local` and add a Supabase project URL and anon key.
3. Run `npm install` then `npm run dev`.
4. Open `http://localhost:3000`.

Without Supabase credentials, the landing page works and registration has a local-only demo mode. Demo mode is not a real multi-user service and must not be used for real personal information.

## Supabase setup
1. Create a free Supabase project.
2. In SQL Editor, run `supabase/migrations/0001_initial_schema.sql`.
3. Configure Auth email confirmation and allowed redirect URLs for localhost and your production domain.
4. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` to `.env.local`.
5. Create a user through the app, then add that user's UUID as the first administrator using SQL Editor:
   `insert into public.admins(user_id) values ('YOUR_AUTH_USER_UUID');`
   Never expose the service-role key. Do not make the verification bucket public.

## Important pre-launch work
This is a working foundation, not yet a complete commercial service. Before public launch, finish the remaining items listed in `LAUNCH_CHECKLIST.md`: secure profile/verification photo upload and admin review, full messaging and realtime, subscription/payment server routes and callback verification, phone OTP, robust abuse moderation, account deletion, data export/retention, push notifications, admin analytics, automated tests, and legal/privacy review.

## Verification limitations
MediaPipe Face Landmarker runs in the browser and uses model/WASM assets loaded from public CDNs. It checks face landmarks for head-turn and eye-closure actions. Browser liveness is not identity proof and can be bypassed by sophisticated replay/deepfake attacks. Production needs server-side risk controls, consent, manual review, secure private storage, retention limits and a privacy impact assessment. Camera access requires HTTPS except localhost.

## Deploy
Push to GitHub and import the repository into Vercel. Set environment variables in Vercel. Set Supabase Auth site URL and redirect allow-list to the production HTTPS domain. Add a custom domain in Vercel and update DNS at your registrar. A domain is not purchased by this repository.

If Supabase email confirmation is enabled, users confirm their email and then log in. The login flow redirects accounts without a stored verification selfie to `/complete-verification` to finish the camera challenge and upload the selfie to the private bucket.
