# Cllgmb — Student registration
Next.js registration prototype with Supabase Auth, PostgreSQL and private photo storage.

## Setup
1. Run supabase/setup.sql once in a fresh Supabase project SQL Editor.
2. Enable email/password signup and Confirm email in Authentication. Set the Confirm signup email template body to include {{ .Token }} (six-digit code), not just a confirmation link. Configure OTP expiry to 300 seconds and resend interval to 60 seconds if available. Configure SMTP for real student recipients; default email delivery is restricted.
3. In Vercel import this repository and set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY (publishable or legacy anon key). Never use service role keys here.
4. Deploy. For local testing copy .env.example to .env.local, fill values, npm install, npm run dev.
5. Test signup, OTP, duplicate USN, invalid inputs and photo upload using test accounts.

## Limitations
Prototype only: any email domain is accepted; student affiliation is not verified. A duplicate USN is rejected by the database at email confirmation, not at form entry. Photo upload happens after verification; if it fails, retry without refreshing. Refresh recovery and login are not implemented. Configure auth rate limits and SMTP before launch. No real student data should be used until end-to-end testing is complete.
