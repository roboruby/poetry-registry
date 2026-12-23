# community_astryx_component_avatar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_avatar (`astryx_component_avatar`)

Class: Community::AstryxComponentAvatar::Component - BEM block `community-astryx_component_avatar`.
- `alt:` (string) - The accessible name in place of the name; the tooltip still shows the name.
- `button:` (boolean) - default false - Renders a <button type="button"> for an action wired to its click.
- `fallback_src:` (string) - A second photo, shown when the first fails to load.
- `grouped:` (boolean) - default false - Set by a group: the ring in the background colour, the group's overlap, and no tab stop of its own.
- `href:` (string) - Renders the avatar as a link to here.
- `name:` (string) - The person's name: the initials, the tooltip and the accessible name.
- `rel:` (string) - The link's rel.
- `shape:` (symbol) - one of circle|rounded|square, default "circle" - circle, rounded (the element radius) or square.
- `size:` (any) - one of xsm|sm|md|lg|xl|16|20|24|28|32|36|40|48|60|64|72|96|128|144|180, default "md" - xsm, sm, md, lg or xl (20, 24, 36, 48, 128px), or a pixel size from 16, 20, 24, 28, 32, 36, 40, 48, 60, 64, 72, 96, 128, 144 and 180.
- `src:` (string) - The photo's URL.
- `status:` (symbol) - one of success|neutral|error - The corner dot: success (a filled dot), neutral (a ring) or error (a bar).
- `status_icon:` (symbol) - A Lucide icon in the dot in place of its shape, from the 40px avatar up.
- `status_label:` (string) - What the dot means ("Online"); joined to the accessible name.
- `target:` (string) - The link's target.
- `tooltip:` (any) - default true - true shows the name above the avatar on hover and focus, a string shows that text, false shows none.
- PART `astryx-component-avatar` - The avatar's box: a div, or an <a> or a <button>, which with a tooltip is the tooltip's trigger (slot tooltip-trigger) | states: data-size=xsm|sm|md|lg|xl|16|20|24|28|32|36|40|48|60|64|72|96|128|144|180 (always - the size as given); data-shape=circle|rounded|square (always - the shape); data-astryx-component-avatar-item (set on a link or button avatar, the hook a group finds); data-grouped (set when grouped: is true)
- PART `astryx-component-avatar-status` - The corner dot (aria-hidden: its label is in the name) | states: data-variant=success|neutral|error (with a status); data-tier=small|medium|large (with a status - the dot's size)
- WIRING photos: `community--astryx-component-avatar` registers
- RULE: Always pass name: (or alt:): it gives the initials, the tooltip and the accessible name; a link or button avatar needs one.
- RULE: status: with status_label: adds the corner dot and joins the label to the name ("Jane Doe, Online"); a label alone never names a link.
- RULE: tooltip: false when the avatar sits inside your own tooltip or hover card; a string replaces the name in it.
- RULE: href: renders a link, button: true a <button type="button"> to wire (data: { action: }, commandfor:).
