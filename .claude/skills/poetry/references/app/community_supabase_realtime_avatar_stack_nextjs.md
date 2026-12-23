# community_supabase_realtime_avatar_stack_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_realtime_avatar_stack_nextjs (`supabase_realtime_avatar_stack_nextjs`)

Class: Community::SupabaseRealtimeAvatarStackNextjs::Component - BEM block `community-supabase_realtime_avatar_stack_nextjs`.
- `avatars:` (any) - default [] - The people in the room, current user first: hashes with name: and image:.
- `max_avatars:` (integer) - default 3 - How many avatars show before the "+N" avatar.
- `orientation:` (symbol) - one of vertical|horizontal, default "vertical" - vertical lays the stack out in a row, horizontal in a column (the original's naming).
- `room_name:` (string) - The Realtime channel the presence room joins.
- `size:` (symbol) - default "lg" - Each avatar's diameter: lg (the original's 40px, which its -space-x-4 overlap is set for), default or sm.
- `supabase_key:` (string) - The project's publishable (anon) key; turns presence on.
- `supabase_url:` (string) - The project URL, https://<project>.supabase.co; turns presence on.
- PART `supabase-realtime-avatar-stack-nextjs` - The stack's root | states: data-orientation=vertical|horizontal (always - the resolved orientation)
- PART `supabase-realtime-avatar-stack-nextjs-list` - The overlapping avatars, each a tooltip whose focusable trigger wraps the avatar (data-overflow on the "+N" one); the controller re-renders it
- WIRING root: `community--supabase-realtime-avatar-stack-nextjs` registers (if realtime?); values url (if realtime?), key (if realtime?), room (if realtime?), max (if realtime?), name (if realtime?), image (if realtime?); actions morphed on turbo:morph-element (if realtime?)
- WIRING list: `community--supabase-realtime-avatar-stack-nextjs` targets list (if realtime?)
- WIRING avatar_template: `community--supabase-realtime-avatar-stack-nextjs` targets avatarTemplate (if realtime?)
- WIRING overflow_template: `community--supabase-realtime-avatar-stack-nextjs` targets overflowTemplate (if realtime?)
- RULE: avatars: are hashes with name: and image:, the current user first; the server renders them.
- RULE: orientation: keeps the original's naming: vertical lays the stack out in a row, horizontal in a column.
- RULE: Presence needs all of supabase_url:, supabase_key: (the publishable key) and room_name:; without them no connection opens.
