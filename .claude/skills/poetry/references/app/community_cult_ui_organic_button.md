# community_cult_ui_organic_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_organic_button (`cult_ui_organic_button`)

Class: Community::CultUiOrganicButton::Component - BEM block `community-cult_ui_organic_button`.
- `size:` (symbol) - one of sm|md|lg, default "md" - sm 36px, md 44px or lg 56px high, the text and icon scaled with it.
- `animation_speed:` (symbol) - one of slow|normal|fast, default "normal" - How long the icon cell takes to open on hover: slow 500ms, normal 400ms or fast 300ms.
- `href:` (string) - The link address.
- `label:` (string) - The button's text; the block is the text when this is blank.
- `rel:` (string) - The link's rel; noopener noreferrer for an external address when not given.
- `target:` (string) - The link target; _blank for an external address and _self otherwise when not given.
- `variant_color:` (symbol) - one of primary|secondary|dither|toggle_off, default "primary" - primary (white on near-black), secondary (the secondary tokens), dither (cream on plum) or toggle_off (grey on white, dark in the dark scheme).
Slots: icon (Replaces the arrow in the icon cell; the size variant sizes its svg.).
- PART `cult-ui-organic-button` - The link: it carries the surface and label colours as custom properties | states: data-variant-color=primary|secondary|dither|toggle_off (always); data-size=sm|md|lg (always); data-speed=slow|normal|fast (always)
- PART `cult-ui-organic-button-cap` - One of the four SVG end caps
- PART `cult-ui-organic-button-label` - The label's cell
- PART `cult-ui-organic-button-icon` - The icon's cell; it gains padding while the link is hovered
- RULE: The text is label: or the block (label: wins when both are given). href: is the link; an external address opens in a new tab unless target: says otherwise.
- RULE: with_icon replaces the arrow. Colours come from variant_color: only; the fixed ones are the item's own and do not follow the theme.
