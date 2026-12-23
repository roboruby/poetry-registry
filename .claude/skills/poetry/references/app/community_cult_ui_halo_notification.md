# community_cult_ui_halo_notification - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_notification (`cult_ui_halo_notification`)

Class: Community::CultUiHaloNotification::Component - BEM block `community-cult_ui_halo_notification`.
- `description:` (string) - The first message's description, under the title.
- `dismissible:` (boolean) - default false - Shows the dismiss button; the card then lights on hover and focus, a light running along its rim.
- `open:` (boolean) - default true - false renders it hidden until a --show or --next command.
- `politeness:` (symbol) - default "status" - status (role status, polite) or alert (role alert, assertive).
- `rim_variant:` (symbol) - default "default" - The rim's palette: default (pink, violet and blue), success (greens) or destructive (reds).
- `slide_from:` (symbol) - default "bottom" - The edge it slides in from and out to: bottom or top.
- `title:` (string) - The first message's title, spelled in glyph by glyph.
- `translucent:` (boolean) - default true - A frosted surface the rim shows through; false paints it solid in the card colour.
Slots: messages (A message after the first, shown by a --next command: title:, description:, politeness: (:status or :alert) and rim_variant: as on the notification.; many; with_message keywords: title:, description:, politeness:, rim_variant: ONLY).
- PART `cult-ui-halo-notification` - The sliding root; the controller rides here | states: data-slide-from=bottom|top (always - the side it enters from and leaves to); data-closed (while the exit plays, set by the controller)
- PART `cult-ui-halo-notification-message` - One message: a live region round its card, hidden unless shown
- PART `cult-ui-halo-notification-card` - The card, a group named Notification or Alert | states: data-rim-variant=default|success|destructive (always - the message's rim_variant); data-interactive=true|false (always - dismissible:); data-translucent=true|false (always - translucent:)
- PART `cult-ui-halo-notification-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-notification-rim` - The rim layer, clipped to the frame's corners
- PART `cult-ui-halo-notification-glow` - The rim's bottom 58%: its opacity rises while the card is lit
- PART `cult-ui-halo-notification-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-notification-blob-secondary` - The second blob, travelling over 5 seconds
- PART `cult-ui-halo-notification-blob-tertiary` - The third blob, travelling over 4 seconds
- PART `cult-ui-halo-notification-surface` - The surface holding the words and the dismiss button
- PART `cult-ui-halo-notification-trail` - The light along the rim, rendered when dismissible:
- PART `cult-ui-halo-notification-trail-band` - The band the light shows in, masked to the frame's border
- PART `cult-ui-halo-notification-trail-bloom` - The light's soft bloom
- PART `cult-ui-halo-notification-trail-bloom-fill` - The bloom's gradient
- PART `cult-ui-halo-notification-trail-core` - The light's brighter core
- PART `cult-ui-halo-notification-trail-core-fill` - The core's gradient
- PART `cult-ui-halo-notification-row` - The words beside the dismiss button
- PART `cult-ui-halo-notification-text` - The title over the description
- PART `cult-ui-halo-notification-title` - The title
- PART `cult-ui-halo-notification-description` - The description
- PART `cult-ui-halo-notification-words` - A line's whole text, for screen readers
- PART `cult-ui-halo-notification-letters` - A line's glyphs, hidden from screen readers
- PART `cult-ui-halo-notification-glyph` - One glyph, fading in after the ones before it
- WIRING root: `community--cult-ui-halo-notification` registers; actions command on command, morphed on turbo:morph-element
- WIRING message: `community--cult-ui-halo-notification` targets message
- WIRING dismiss: `community--cult-ui-halo-notification` actions dismiss on click
- RULE: title: is required (or at least one with_message); description: is the muted line under it.
- RULE: politeness: :status for updates a person can read when ready, :alert for urgent ones; rim_variant: :success or :destructive colours the rim to match.
- RULE: dismissible: true shows the X, which hides the notification and dispatches community--cult-ui-halo-notification:dismiss (cancel it to keep the notification).
- RULE: Give the notification an id: when buttons command it (commandfor: the id, command: "--next", "--show", "--hide" or "--slide").
