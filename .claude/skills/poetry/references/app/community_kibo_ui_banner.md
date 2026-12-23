# community_kibo_ui_banner - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_banner (`kibo_ui_banner`)

Class: Community::KiboUiBanner::Component - BEM block `community-kibo_ui_banner`.
- `action_href:` (string) - Makes the action a real link to this address.
- `closable:` (boolean) - default true - Shows the close button.
- `close_label:` (string) - The close button's accessible name; "Close banner" when blank.
- `icon:` (symbol) - format: icon-name - A Lucide icon name for the round chip at the start; none when blank.
- `inset:` (boolean) - default false - Rounds the banner's corners, for one set inside a layout.
- `visible:` (boolean) - default true - Whether the banner shows; false renders it hidden.
Slots: title (The message, taking the free width; it may hold <strong>.), action (The action button's label.).
- PART `kibo-ui-banner` - The banner itself | states: data-inset (set when inset)
- PART `kibo-ui-banner-icon` - The round chip holding the icon, when icon: is given
- PART `kibo-ui-banner-title` - The message, when with_title is given
- PART `kibo-ui-banner-action` - The action button or link, when with_action is given
- PART `kibo-ui-banner-close` - The close button, unless closable: is false
- WIRING root: `community--kibo-ui-banner` registers; values visible
- WIRING close: `community--kibo-ui-banner` actions close on click
- RULE: with_title is the message and may hold <strong>; with_action is the action button's label, a real link when action_href: is given and a plain button otherwise.
- RULE: Listen for community--kibo-ui-banner:close to know a person closed it; the banner then stays hidden until its visible value is written again.
- RULE: A banner's colour is the primary pair: set --primary and --primary-foreground on a wrapper to token values (var(--destructive), var(--background)), never raw colours.
