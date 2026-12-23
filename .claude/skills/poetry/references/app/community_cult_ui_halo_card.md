# community_cult_ui_halo_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_card (`cult_ui_halo_card`)

Class: Community::CultUiHaloCard::Component - BEM block `community-cult_ui_halo_card`.
- `padding:` (symbol) - one of none|sm|md|lg, default "md", required - The space inside the surface: none, sm (16px), md (24px) or lg (32px).
- `interactive:` (boolean) - default true - Hover and focus inside light the rim, firm the fill, deepen the border and run the light along the rim; false keeps the card at rest.
- `label:` (string) - The card's accessible name; "Card" when blank.
- `translucent:` (boolean) - default true - A frosted surface the rim shows through; false paints it solid in the card colour.
Slots: title (The heading, an h3.), description (The muted paragraph under the title.), action (The header's corner control, beside the title and description (a card.button).), footer (The bottom row of actions, aligned to the end. class: merges into the row (justify-between spreads two buttons); other options ride onto it.; with_footer yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-halo-card` - The root, a group named by label: | states: data-translucent=true|false (always - translucent:); data-interactive=true|false (always - interactive:)
- PART `cult-ui-halo-card-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-card-rim` - The rim layer, clipped to the frame's corners
- PART `cult-ui-halo-card-glow` - The rim's bottom 58%: its opacity rises while the card is lit
- PART `cult-ui-halo-card-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-card-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-card-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-halo-card-surface` - The surface holding the header, the body and the footer
- PART `cult-ui-halo-card-trail` - The light along the rim, rendered when interactive:
- PART `cult-ui-halo-card-trail-band` - The band the light shows in, masked to the frame's border
- PART `cult-ui-halo-card-trail-bloom` - The light's soft bloom
- PART `cult-ui-halo-card-trail-bloom-fill` - The bloom's gradient
- PART `cult-ui-halo-card-trail-core` - The light's brighter core
- PART `cult-ui-halo-card-trail-core-fill` - The core's gradient
- PART `cult-ui-halo-card-header` - The title grid; a corner action takes a second column
- PART `cult-ui-halo-card-title` - The heading
- PART `cult-ui-halo-card-description` - The muted paragraph under the title
- PART `cult-ui-halo-card-action` - The header's corner control
- PART `cult-ui-halo-card-content` - The body, rendered when the block gives content
- PART `cult-ui-halo-card-footer` - The bottom row of actions
- PART `cult-ui-halo-card-button` - A card.button's wrapper | states: data-variant=primary|secondary (always - the button's variant)
- PART `cult-ui-halo-card-button-frame` - A primary button's pill frame
- PART `cult-ui-halo-card-button-rim` - A primary button's rim, clipped to the pill
- PART `cult-ui-halo-card-button-glow` - The rim's bottom half: its opacity rises while the button is hovered or focused
- PART `cult-ui-halo-card-button-blob-primary` - The button rim's widest blob
- PART `cult-ui-halo-card-button-blob-secondary` - The button rim's warm blob
- PART `cult-ui-halo-card-button-blob-tertiary` - The button rim's cool blob
- PART `cult-ui-halo-card-button-ring` - A secondary button's fixed gradient ring
- RULE: Compose with the slots: with_title, with_description and with_action fill the header, the block is the body, with_footer(class:) holds the actions.
- RULE: Buttons inside the card are card.button(variant: :primary or :secondary, size: :default or :icon) with poetry_button's options (type:, href:, disabled:, label:); an icon-only button needs label:.
- RULE: label: names the card for screen readers (role group); give each card on a page its own.
