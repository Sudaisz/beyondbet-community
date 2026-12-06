# BeyondBet Community

A sports-fan community site: accounts, a community feed, sample match cards and a "Privileges — Coming soon" notice.

**This is not a betting product.** It contains no odds, wagers, deposits, withdrawals, cash prizes, payment processing or paid privileges. The fixture cards are clearly labelled sample/demo content, not live scores.

## Deploy
This is a static site. Import this GitHub repository into Vercel; the framework should be detected as **Other**. No build command or output directory is required. The site entry point is `index.html`.

## Supabase setup (for accounts and community posts)
The frontend uses the project's publishable key. Publishable keys are intended for browser use; never put a database password, service-role key or secret key in this repository.

1. Open the Supabase SQL Editor for your project.
2. Run the SQL in `supabase/schema.sql`.
3. In Supabase Authentication settings, configure your Site URL to your Vercel deployment URL and add that URL to the allowed redirect URLs.
4. Email confirmation may be enabled in Supabase; if enabled, new members must confirm their email before signing in.

Until the SQL is run, the static site still loads, but publishing and reading community posts will show the setup message.

## Features
- Open email/password registration and login via Supabase Auth
- Public community feed with authenticated posting
- Sample match centre cards (demo data only)
- Mobile-friendly layout
- Static "Privileges — Coming soon" information panel
