# community_kibo_ui_announcement - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_announcement (`kibo_ui_announcement`)

Class: Community::KiboUiAnnouncement::Component - BEM block `community-kibo_ui_announcement`.
- `themed:` (boolean) - default false - For a tinted announcement: the border fades to the foreground at 5% and the tag sits on the background at 60% over the tint.
- `variant:` (symbol) - one of default|secondary|destructive|outline|ghost|link|success|warning|info, default "outline", required - The Badge's variant. outline, ghost and link sit on the page's background; the others keep the Badge's own fill (destructive, success, warning and info are the soft status tints).
- `href:` (string) - Renders the announcement as a real link, its hover shadow the affordance.
Slots: tag (The leading pill, tucked against the start: a short label such as Latest update.), title (The line after the tag: the message, then a trailing poetry_icon in the same block.).
- PART `kibo-ui-announcement` - The Badge itself, a span or a link with href: | states: data-variant=default|secondary|destructive|outline|ghost|link|success|warning|info (always - the Badge's variant); data-themed=true|false (always - themed:)
- PART `kibo-ui-announcement-tag` - The leading pill, when with_tag is given
- PART `kibo-ui-announcement-title` - The message and its trailing icon, when with_title is given
- RULE: with_tag is the short leading label (Latest update, Error); with_title is the line after it, with a trailing poetry_icon(name: :"arrow-up-right", class: "size-4 shrink-0 text-muted-foreground") in its block.
- RULE: href: makes the whole announcement a real link; without it the announcement is a label.
- RULE: A status announcement is variant: :destructive, :success, :warning or :info with themed: true; the variant names the intent, never a colour preference.
