# community_astryx_component_banner - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_banner (`astryx_component_banner`)

Class: Community::AstryxComponentBanner::Component - BEM block `community-astryx_component_banner`.
- `container:` (symbol) - one of card|section, default "card" - card is rounded; section is square, for a banner across a page.
- `elevation:` (symbol) - one of none|low|med|high, default "none" - The resting shadow: none, low, med or high, for a banner floating over content.
- `status:` (symbol) - one of info|success|warning|error, default "info", required - The tint and glyph: info, success, warning or error.
- `collapsible:` (boolean) - default true - Puts the content behind a chevron in the header; false keeps it shown.
- `description:` (string) - A line of detail under the title.
- `dismiss_label:` (string) - The dismiss button's name and tooltip; by default its tooltip is Dismiss and its name Dismiss and the title.
- `dismissible:` (boolean) - default false - Adds a dismiss button that removes the banner.
- `open:` (boolean) - default false - Renders the collapsible content open.
- `title:` (string) - required - The message.
- `urgent:` (boolean) - default false - Makes the title and description an alert (role=alert), announced at once.
Slots: icon (Replaces the status glyph (decorative: hidden from assistive tech).), end_content (The host's actions, at the end of the header; wraps below the text when narrow.).
- PART `astryx-component-banner` - The frame: the header and the content area, and the shadow when elevated | states: data-status=info|success|warning|error (always); data-container=card|section (always); data-elevation=none|low|med|high (always); data-open (its content is shown (written by the state controller while collapsible)); data-closed (its content is hidden behind the chevron)
- PART `astryx-component-banner-header` - The tinted row: glyph, message, end area
- PART `astryx-component-banner-icon` - The wrapper of a glyph given with with_icon
- PART `astryx-component-banner-message` - The title and description; role=alert when urgent
- PART `astryx-component-banner-title` - The title
- PART `astryx-component-banner-description` - The description
- PART `astryx-component-banner-end` - The actions, the chevron and the dismiss button
- PART `astryx-component-banner-tip` - The chevron's tooltip text, which follows its name
- PART `astryx-component-banner-content` - The card-coloured area under the header
- WIRING root: `community--astryx-component-banner` (if interactive?) registers; values expand_label, collapse_label | `poetry--core--state` (if toggle?) registers
- WIRING toggle: `poetry--core--state` actions toggle on click; targets trigger | `community--astryx-component-banner` targets toggle
- WIRING tip: `community--astryx-component-banner` targets tip
- WIRING dismiss: `community--astryx-component-banner` actions dismiss on click
- WIRING content: `poetry--core--state` (if toggle?) targets content
- RULE: status: (info, success, warning, error) sets the colour and glyph only; say the status in the title too.
- RULE: Content in the block sits behind a chevron, closed until open: true; collapsible: false keeps it shown.
- RULE: with_end_content holds the host's actions (a poetry_button with variant: :secondary, size: :sm).
- RULE: dismissible: true adds a dismiss button that removes the banner and dispatches community--astryx-component-banner:dismiss; record it on the server if it must stay gone.
- RULE: urgent: true makes the title and description an alert (role=alert) for a message to act on now.
