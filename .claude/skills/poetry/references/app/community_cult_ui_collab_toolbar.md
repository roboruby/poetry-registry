# community_cult_ui_collab_toolbar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_collab_toolbar (`cult_ui_collab_toolbar`)

Class: Community::CultUiCollabToolbar::Component - BEM block `community-cult_ui_collab_toolbar`.
- `avatars:` (any) - default [] - Collaborators shown where :avatars sits: an array of { name:, image_url: } hashes.
- `groups:` (any) - default [] - The toolbar's groups: each an array of icon keys (phone, compass, desktop, chrome, chat, inbox, toggle, layers, upload, menu) or :avatars.
- `label:` (string) - The toolbar's accessible name; "Collaboration toolbar" when omitted.
- PART `cult-ui-collab-toolbar` - The toolbar's rounded surface
- PART `cult-ui-collab-toolbar-group` - A run of icon buttons
- PART `cult-ui-collab-toolbar-icon` - One icon button
- PART `cult-ui-collab-toolbar-divider` - The thin line between two groups
- PART `cult-ui-collab-toolbar-avatars` - The overlapping stack of collaborators
- PART `cult-ui-collab-toolbar-avatar` - One collaborator's avatar
- RULE: groups: is an array; each entry is an array of icon keys or :avatars. A divider goes between entries.
- RULE: avatars: is an array of { name:, image_url: }; the name is the avatar's accessible name. The buttons do nothing until wired.
