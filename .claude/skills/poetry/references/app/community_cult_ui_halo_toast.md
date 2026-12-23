# community_cult_ui_halo_toast - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_toast (`cult_ui_halo_toast`)

Class: Community::CultUiHaloToast::Component - BEM block `community-cult_ui_halo_toast`.
- `close_button:` (boolean) - default true - Shows the X at the card's top right, which dismisses it.
- `description:` (string) - The muted line under the title, spelled in after it.
- `duration:` (integer) - default 4000 - How long it stays, in milliseconds, paused while hovered or focused; 0 or less keeps it until it is closed.
- `politeness:` (symbol) - default "status" - status (announced politely, the card named Notification) or alert (announced assertively, the card named Alert).
- `rim_variant:` (symbol) - default "default" - The rim's palette: default (pink, violet and blue), success (greens) or destructive (reds).
- `title:` (string) - required - The title, spelled in glyph by glyph and announced first.
- `translucent:` (boolean) - default true - A frosted surface the rim shows through; false paints it solid in the card colour.
- PART `cult-ui-halo-toast` - The card inside Poetry's toast, a group named Notification or Alert | states: data-rim-variant=default|success|destructive (always - rim_variant:); data-translucent=true|false (always - translucent:)
- PART `cult-ui-halo-toast-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-toast-rim` - The rim layer, clipped to the frame's corners
- PART `cult-ui-halo-toast-glow` - The rim's bottom 58%: its opacity rises while the card is lit
- PART `cult-ui-halo-toast-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-toast-blob-secondary` - The second blob, travelling over 5 seconds
- PART `cult-ui-halo-toast-blob-tertiary` - The third blob, travelling over 4 seconds
- PART `cult-ui-halo-toast-surface` - The surface holding the words and the close button
- PART `cult-ui-halo-toast-row` - The words beside the close button
- PART `cult-ui-halo-toast-text` - The title over the description, drawn glyph by glyph and hidden from screen readers, which read the toast's own title and description
- PART `cult-ui-halo-toast-title` - The title's glyphs
- PART `cult-ui-halo-toast-description` - The description's glyphs
- PART `cult-ui-halo-toast-glyph` - One glyph, fading in after the ones before it
- PART `cult-ui-halo-toast-trail` - The light along the rim, shown while the card is lit
- PART `cult-ui-halo-toast-trail-band` - The band the light shows in, masked to the frame's border
- PART `cult-ui-halo-toast-trail-bloom` - The light's soft bloom
- PART `cult-ui-halo-toast-trail-bloom-fill` - The bloom's gradient
- PART `cult-ui-halo-toast-trail-core` - The light's brighter core
- PART `cult-ui-halo-toast-trail-core-fill` - The core's gradient
- RULE: Render it inside a <template> that poetry_toast_trigger(template:) stamps, or append it to the toaster with turbo_stream.append("poetry-toaster"); the page needs one poetry_toaster.
- RULE: title: is required; description: is the muted line under it.
- RULE: politeness: :status for updates a person can read when ready, :alert for failures they must hear about; rim_variant: :success or :destructive colours the rim to match.
- RULE: duration: is in milliseconds (4000 by default); 0 keeps it until it is closed.
