# NEXUS Messenger

Telegram-inspired messenger prototype with email registration, a shared public room, and private one-to-one chats.

## Backend

The project uses Supabase Auth, Postgres, Row Level Security, and Realtime.

The current Supabase project is already connected in `index.html`. The frontend uses only the public publishable key; never put a `service_role` or secret key in browser code.

## Database setup

The complete database setup is in [supabase/schema.sql](supabase/schema.sql).

It creates:
- User profiles, automatically created when a user registers
- Private one-to-one conversations
- Messages linked either to the public room or to a private conversation
- Row Level Security policies so private messages are visible only to conversation participants
- Realtime updates for new messages

The schema has already been applied to the connected Supabase project.

## Publish

GitHub Pages is enabled for this repository:
**Settings → Pages → Deploy from a branch → main → /(root)**.

The app is available at https://fhfh567487.github.io/NEXUS/.

## Current features

- Email sign-up and sign-in
- Public shared room
- Search for registered users and start a private chat
- Persistent private and public messages
- Realtime message updates and typing indicator
- Edit and soft-delete your own messages
- Emoji reactions (👍 ❤️ 😂 🔥)
- Search in the currently open conversation

## Next steps

Contacts, profile photos, group chats, file uploads, read receipts, voice/video calls, password recovery, moderation, and stronger profile controls are not implemented yet. This is an early prototype, not a full Telegram replacement.
