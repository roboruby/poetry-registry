# community_kibo_ui_avatar_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_avatar_stack (`kibo_ui_avatar_stack`)

Class: Community::KiboUiAvatarStack::Component - BEM block `community-kibo_ui_avatar_stack`.
Slot REQUIRED: with_avatar (at least one avatar) - a call without it raises.
- `animate:` (boolean) - default false - Spreads the row on hover: the overlap closes up to nothing and the avatars glide apart.
- `size:` (integer) - default 40 - The diameter of each avatar, in pixels.
Slots: avatars (One avatar: src: (the photo), label: (the person's name), initials: (the fallback, defaulting to the label's first letters); a block replaces the initials.; many; with_avatar yields NOTHING to the block - no |param|, write content directly; with_avatar keywords: label:, src:, initials: ONLY).
- PART `kibo-ui-avatar-stack` - The row | states: data-animate=true|false (always - animate:)
- PART `kibo-ui-avatar-stack-item` - The round box holding one avatar, with the crescent mask after the first
- RULE: Each avatar is with_avatar(src:, label:, initials:): label: is the person's name and the avatar's accessible name; initials: is the fallback under the photo and defaults to the label's first letters.
- RULE: size: is the diameter of every avatar in pixels (40 by default); the crescent that bites into each avatar after the first scales with it.
- RULE: animate: true spreads the row on hover; without it the stack stays overlapped.
