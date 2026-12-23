# community_astryx_component_thumbnail - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_thumbnail (`astryx_component_thumbnail`)

Class: Community::AstryxComponentThumbnail::Component - BEM block `community-astryx_component_thumbnail`.
- `alt:` (string) - What the picture shows. Without it the picture is decorative and hidden from assistive tech.
- `button:` (boolean) - default false - Makes the picture a button that dispatches the open event.
- `disabled:` (boolean) - default false - Half opacity and no pointer; its buttons stay tab stops and do nothing.
- `href:` (string) - Makes the picture a link; a javascript:, vbscript: or data:text/html address links nowhere.
- `label:` (string) - The file name: part of the thumbnail's name, and shown in a tooltip above it.
- `loading:` (boolean) - default false - Uploading: the skeleton without src:, the picture under a spinner with it.
- `open_attributes:` (any) - default {} - Attributes for the picture's button or link (a lightbox's trigger_attributes); they make it a button.
- `removable:` (boolean) - default false - Adds the close button that dispatches the remove event and takes the thumbnail away.
- `show_remove_on:` (symbol) - one of hover|always, default "hover" - hover (on hover and keyboard focus, always on a touch screen) or always.
- `src:` (string) - The picture's address. Without it the silhouette shows (or the skeleton while loading).
- PART `astryx-component-thumbnail` - The group, named by the label and alt text. With a label it is the tooltip's trigger (slot tooltip-trigger), found by its class | states: data-disabled (set when disabled); data-loading (set while loading); data-interactive (set when the picture opens and can: it shows the hover and press tint); data-remove-on=hover|always (with removable: true)
- PART `astryx-component-thumbnail-box` - The rounded square: it clips the picture and draws the focus ring
- PART `astryx-component-thumbnail-open` - The button or link over the picture; aria-disabled while it cannot act
- PART `astryx-component-thumbnail-image` - The picture, cut to the square; hidden when it fails to load
- PART `astryx-component-thumbnail-placeholder` - The silhouette; with data-fallback it shows only when the picture failed
- PART `astryx-component-thumbnail-border` - The 1px inset edge over the picture
- PART `astryx-component-thumbnail-overlay` - The scrim and spinner over the picture while it uploads
- PART `astryx-component-thumbnail-remove` - The top end corner holding the close button
- PART `astryx-component-thumbnail-announcement` - The polite region that announces an upload starting
- WIRING root: `community--astryx-component-thumbnail` (if wired?) registers; values label (if)
- WIRING open: `community--astryx-component-thumbnail` actions open on click, holdKey on keydown
- WIRING remove_button: `community--astryx-component-thumbnail` actions remove on click, holdKey on keydown
- RULE: Pass label: with the file name and alt: describing the picture: together they name the thumbnail, and label: is its tooltip.
- RULE: loading: true without src: is the skeleton; with src: it is the picture under a spinner, for an upload in flight.
- RULE: button: true dispatches community--astryx-component-thumbnail:open; listen on the thumbnail, or pass a lightbox's trigger_attributes(index) as open_attributes:. href: makes it a link to a detail page instead.
- RULE: removable: true dispatches a cancelable community--astryx-component-thumbnail:remove and takes the thumbnail away unless a listener calls preventDefault().
- RULE: src: is a URL the browser loads; the component never bundles an image.
