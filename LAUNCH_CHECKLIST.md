# Matchiva launch checklist

## Must complete before accepting real members
- [ ] Replace local/demo registration path with Supabase Auth + secure profile completion flow.
- [ ] Upload verification selfie directly to private Supabase Storage; do not persist base64 image data in Postgres/localStorage.
- [ ] Build admin-only signed URL review for verification images; add explicit approve/reject reason and audit trail.
- [ ] Confirm MediaPipe challenge behavior on supported Android/iOS browsers; tune thresholds and add retry/timeout/failure states.
- [ ] Add verified phone OTP provider and abuse controls; phone field alone is not phone verification.
- [ ] Implement discovery exclusions for prior swipes, blocks, reports, age/gender preferences and safe approximate distance. Never expose coordinates.
- [ ] Add complete match list, conversation list, real-time messages, read receipts, unread counts, block/report flows and message moderation policy.
- [ ] Enforce messaging paywall server-side (not only in UI); configure whether free users can message mutual matches.
- [ ] Build server-only M-Pesa Daraja STK Push initiation, callback signature/validation, transaction lookup/reconciliation and idempotent subscription activation.
- [ ] Build card provider integration with hosted/tokenized checkout; never store PAN/CVV.
- [ ] Add webhook event verification, subscription renewals/expiry, cancellations, receipts, refunds and payment audit log.
- [ ] Build administrator analytics from real database queries, admin action audit log, moderation queue and user suspension/appeals.
- [ ] Add secure account deletion, data access/export, retention and deletion jobs.
- [ ] Add password reset, email verification UX, session management, rate limits, CAPTCHA/risk controls and security headers.
- [ ] Add tests for auth, RLS, approval, mutual match, blocked users, payment idempotency and role escalation.
- [ ] Complete ODPC biometric compliance gate in `ODPC_COMPLIANCE.md`: register as controller/processor for biometric processing, submit DPIA at least 60 days before processing, keep a full up-to-date serving copy of biometric data in a Kenyan data centre, document cross-border safeguards and processor contracts, consent/lawful basis, retention and breach response.
- [ ] Obtain Kenyan legal review for terms, privacy notice, refunds, consumer protection and online safety.
- [ ] Add support email, legal operator identity, company details and verified domain.
- [ ] Configure backups, monitoring, incident response and production database policies.

## First administrator
Create a normal auth account, obtain its UUID from Supabase Authentication > Users, then run:
`insert into public.admins(user_id) values ('UUID');`

## Free-first deployment
Supabase free tier + Vercel hobby tier + GitHub can support an early prototype. Review current plan limits and terms before commercial use; free tiers can pause, limit usage or prohibit some commercial workloads. Domain registration is normally paid separately.
