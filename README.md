# NEXUS Messenger

Telegram-inspired messenger prototype with email registration, login, a shared realtime chat, and message history.

## 1. Create a Supabase project

Create a free project at https://supabase.com/dashboard.

## 2. Create the messages table

Open **SQL Editor** in Supabase and run the complete script from [supabase/schema.sql](supabase/schema.sql).

This enables Row Level Security: only signed-in users can read messages, and users can insert messages only under their own account ID.

## 3. Connect the frontend

In Supabase open **Project Settings → API** (or **Data API**) and copy:
- Project URL
- Publishable key (or legacy anon public key)

Open `index.html`. Replace:
- `YOUR_SUPABASE_URL`
- `YOUR_SUPABASE_ANON_KEY`

These are public client credentials. **Never put a service_role/secret key in frontend code.**

## 4. Publish

Enable GitHub Pages for this repository:
**Settings → Pages → Deploy from a branch → main → /(root) → Save**.

The app will be available at `https://fhfh567487.github.io/NEXUS/` after Pages finishes deploying.

## Current scope

- Email sign-up and sign-in
- One shared public room
- Persistent messages in Supabase
- Realtime updates
- Search in messages

This is an early prototype, not a full Telegram replacement. Add private chats, contacts, file uploads, password recovery, moderation, and stronger profile controls before production use.
