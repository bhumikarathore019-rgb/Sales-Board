# RA Sales Board (Supabase Login + Admin/Employee Privacy)

Lead & follow-up tracking dashboard for a stock market research analyst (RA) team — with Gmail/Password login, Admin approval, soft-delete Trash recovery, and strict per-employee data privacy using **Supabase (Auth + PostgreSQL RLS + Realtime)**.

## Why Supabase?
- **No Google Authenticator needed:** Sign up directly with **GitHub** or Email + Password at [supabase.com](https://supabase.com/).
- **Only 2 keys needed:** `SUPABASE_URL` + `SUPABASE_ANON_KEY` in `supabase-config.js`.
- **1-Click Security Setup:** Paste `supabase-schema.sql` into SQL Editor and click **Run**.

## Features Included
- **Login / Sign Up / Forgot Password / Recovery** with Show/Hide password toggle & mobile autofill support.
- **Strict Per-Employee Privacy (Postgres RLS):** Har active & approved employee ko sirf **apne** clients, follow-ups, CSV export aur dashboard dikhte hain.
- **Admin Approval for New Sign-Ups:** Naye employee accounts `Pending Approval` state mein aate hain — Admin **👥 Team & Access** tab se `Approve` kare tabhi dashboard khulta hai.
- **Admin Offboarding Controls:**
  - `Block Access / Unblock` (instant real-time lockout + database-level RLS deny)
  - `Password` (direct change in Local Test Mode; Dashboard recovery / user disable + reset email in live Supabase mode)
  - `Transfer Leads` (one-click transfer to Admin or any active employee)
- **Soft Delete & Trash Recovery:** Leads delete karne par pehle **🗑️ Trash** tab mein jaati hain (permanent delete sirf Admin kar sakta hai).
- **Search & Duplicate Phone Alert:** Instant search + 10-digit duplicate mobile number warning.
- **1-Click Call & WhatsApp:** `📞 Call` (`tel:`) aur pre-filled `💬 WhatsApp` link.
- **Full Lead Edit & Call History Log:** `✏️ Edit` modal aur `🕒 Log` chronological call/follow-up timeline.
- **Date-Range Filter & Excel-Ready CSV Export:** `All time / Today / This week / This month / Last month / Custom range` + formula-safe UTF-8 CSV download.

## Easy Supabase Setup (3 Minutes)
1. **[supabase.com](https://supabase.com/)** par **GitHub** ya Email se login karein aur **New project** banayein (Free plan).
2. Left menu → **SQL Editor → New query** → [supabase-schema.sql](supabase-schema.sql) ka poora code paste karein → **dono** `YOUR_ADMIN_EMAIL@gmail.com` ko apne exact Admin Gmail se replace karein → **Run** click karein.
3. Left menu → **Project Settings → API** → **Project URL** (`SUPABASE_URL`) aur **`anon` / `publishable` key** (`SUPABASE_ANON_KEY`) copy karke [supabase-config.js](supabase-config.js) mein paste karein, saath hi `ADMIN_EMAIL` update karein.
4. App khol kar **sabse pehle apna Admin Gmail** `Create Account` se register karein (aur confirmation email aaye to inbox link click karein).
5. **Vercel URL add karein (deploy ke baad):** Supabase Dashboard → **Authentication → URL Configuration** → **Site URL** & **Redirect URLs** mein apna Vercel link (`https://your-app.vercel.app`) add karein.

## Run Locally
```bash
python -m http.server 8000 --bind 127.0.0.1
```
Browser mein `http://127.0.0.1:8000` open karein. *(Jab tak `supabase-config.js` mein placeholders hain, app Local Test Mode mein chalti hai — Admin test Gmail: `admin@gmail.com`.)*

## Deploy on Vercel
1. Saari files (`index.html`, `supabase-config.js`, `supabase-schema.sql`, `vercel.json`) **Private GitHub repo** ke ROOT mein upload karein.
2. Vercel → Add New → Project → repo import karein.
3. Framework Preset: **Other**. Build Command aur Output Directory blank chhod kar **Deploy** karein.
