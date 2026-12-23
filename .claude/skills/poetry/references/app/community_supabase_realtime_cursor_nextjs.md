# community_supabase_realtime_cursor_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_realtime_cursor_nextjs (`supabase_realtime_cursor_nextjs`)

Class: Community::SupabaseRealtimeCursorNextjs::Component - BEM block `community-supabase_realtime_cursor_nextjs`.
- `cursors:` (any) - default [] - Remote cursors to render on the server: an array of { name:, color:, x:, y: } hashes (x, y in viewport pixels).
- `publishable_key:` (string) - The project's publishable (anon) key.
- `room_name:` (string) - required - The Realtime channel everyone in the room joins.
- `throttle_ms:` (integer) - default 50 - The least time between two broadcasts of your pointer, in milliseconds.
- `url:` (string) - The Supabase project URL, https://<project>.supabase.co.
- `username:` (string) - required - The name on your cursor, from the host's current user.
- PART `supabase-realtime-cursor-nextjs` - The wrapper around the host's content; the controller rides here
- PART `supabase-realtime-cursor-nextjs-layer` - The aria-hidden layer the cursors render into
- PART `supabase-realtime-cursor-nextjs-cursor` - One remote cursor, fixed and moved by transform | states: data-user-id
- PART `supabase-realtime-cursor-nextjs-template` - The blank cursor the controller clones for a newcomer
- PART `supabase-realtime-cursor-nextjs-icon` - The cursor's mouse-pointer arrow
- PART `supabase-realtime-cursor-nextjs-name` - The name pill under the arrow
- WIRING root: `community--supabase-realtime-cursor-nextjs` registers; values room, username, url (if), publishable_key (if), throttle
- WIRING layer: `community--supabase-realtime-cursor-nextjs` targets layer
- WIRING template: `community--supabase-realtime-cursor-nextjs` targets template
- RULE: username: comes from the host's current user on the server; room_name: names the channel everyone shares.
- RULE: url: and publishable_key: are the Supabase project URL and its publishable (anon) key; without both no connection opens.
- RULE: cursors: is server-rendered remote cursors, an array of { name:, color:, x:, y: } with x and y in viewport pixels.
- RULE: The cursors are aria-hidden decoration and never take pointer events.
