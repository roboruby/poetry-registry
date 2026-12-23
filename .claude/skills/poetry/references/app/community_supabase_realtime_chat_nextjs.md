# community_supabase_realtime_chat_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_realtime_chat_nextjs (`supabase_realtime_chat_nextjs`)

Class: Community::SupabaseRealtimeChatNextjs::Component - BEM block `community-supabase_realtime_chat_nextjs`.
- `messages:` (any) - default [] - The stored history: hashes of id, content, user: { name: } and created_at.
- `project_url:` (string) - The Supabase project URL (https://<ref>.supabase.co); with publishable_key:, the chat goes live.
- `publishable_key:` (string) - The project's publishable (anon) key, sent to Realtime from the browser.
- `room_name:` (string) - required - The room to join; each room is a separate chat (the Realtime channel name).
- `username:` (string) - required - The current user's name, from the host's session.
- PART `supabase-realtime-chat-nextjs` - The chat: the message list over the form
- PART `supabase-realtime-chat-nextjs-messages` - The scrolling message area
- PART `supabase-realtime-chat-nextjs-empty` - The line shown while there are no messages
- PART `supabase-realtime-chat-nextjs-message` - One message row | states: data-own=true|false (always - true on the current user's messages)
- PART `supabase-realtime-chat-nextjs-header` - The sender's name and time, on the first of their consecutive messages
- PART `supabase-realtime-chat-nextjs-bubble` - The message text
- PART `supabase-realtime-chat-nextjs-form` - The message field and the send button
- PART `supabase-realtime-chat-nextjs-send` - The send button, shown while connected with text in the field
- WIRING root: `community--supabase-realtime-chat-nextjs` registers; values username, room, url, key
- WIRING messages: `community--supabase-realtime-chat-nextjs` targets messages
- WIRING empty: `community--supabase-realtime-chat-nextjs` targets empty
- WIRING list: `community--supabase-realtime-chat-nextjs` targets list
- WIRING template: `community--supabase-realtime-chat-nextjs` targets template
- WIRING field: `community--supabase-realtime-chat-nextjs` targets field
- WIRING send: `community--supabase-realtime-chat-nextjs` targets send
- WIRING form: `community--supabase-realtime-chat-nextjs` actions submit on submit
- WIRING input: `community--supabase-realtime-chat-nextjs` actions refresh on input; targets input
- RULE: username: is the host's current user's name, read on the server; messages whose user name equals it render as own messages.
- RULE: messages: are hashes of id, content, user: { name: } and created_at (or createdAt), an ISO 8601 string or a Time.
- RULE: project_url: and publishable_key: are the Supabase project's URL and publishable (anon) key; without both, no connection opens.
- RULE: Store messages by listening for community--supabase-realtime-chat-nextjs:message (event.detail.message) and posting them to a host route.
