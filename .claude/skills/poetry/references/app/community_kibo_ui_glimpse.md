# community_kibo_ui_glimpse - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_glimpse (`kibo_ui_glimpse`)

Class: Community::KiboUiGlimpse::Component - BEM block `community-kibo_ui_glimpse`.
- `close_delay:` (integer) - default 0 - Milliseconds before the card closes after the pointer leaves.
- `content_class:` (string) - Classes for the card; w-80 is its width.
- `description:` (string) - The card's text, two lines at most.
- `description_class:` (string) - Classes for the description.
- `href:` (string) - required - The link's destination; the card previews it.
- `image:` (string) - The card's image address, drawn at 120:63.
- `image_alt:` (string) - default "" - The image's text alternative; empty when it only decorates.
- `image_class:` (string) - Classes for the image.
- `open:` (boolean) - default false - Renders the card already open.
- `open_delay:` (integer) - default 0 - Milliseconds the pointer rests on the link before the card opens.
- `title:` (string) - The card's heading, one line.
- `title_class:` (string) - Classes for the title.
- `trigger_class:` (string) - Classes for the link.
- PART `kibo-ui-glimpse` - The inline wrapper around the link and its card
- PART `kibo-ui-glimpse-image` - The card's image, when image: is given
- PART `kibo-ui-glimpse-title` - The card's heading, when title: is given
- PART `kibo-ui-glimpse-description` - The card's text, when description: is given
- RULE: The block is the link's text; href: is the destination and is required, because the card is pointer-only enrichment and everything in it must exist there.
- RULE: title:, description: and image: are the card's content; leave one out and its line is not drawn. Fetch them with Community::KiboUiGlimpse::Metadata.fetch(url) in a controller and cache the answer.
