# community_supabase_current_user_avatar_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_current_user_avatar_nextjs (`supabase_current_user_avatar_nextjs`)

Class: Community::SupabaseCurrentUserAvatarNextjs::Component - BEM block `community-supabase_current_user_avatar_nextjs`.
- `name:` (string) - The user's full name; its words give the initials.
- `size:` (symbol) - default "default" - The avatar's diameter: default, sm or lg.
- `src:` (string) - The user's avatar image URL; without it only the initials show.
- PART `supabase-current-user-avatar-nextjs` - The wrapper around the avatar
- RULE: name: and src: come from the host's current user; the component never talks to Supabase.
- RULE: Avatar images are never bundled: pass an image URL.
