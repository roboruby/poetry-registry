# community_liquid_glass_slide_to_confirm - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_slide_to_confirm (`liquid_glass_slide_to_confirm`)

Class: Community::LiquidGlassSlideToConfirm::Component - BEM block `community-liquid_glass_slide_to_confirm`.
- `size:` (symbol) - one of sm|md|lg|xl, default "md", required - :sm, :md, :lg or :xl: a track 40, 48, 56 or 96 px tall, with the type and icon to match.
- `disabled:` (boolean) - default false - Dims the control and ignores the pointer and the keyboard.
- `error_label:` (string) - Replaces the instruction after a failure, until the next slide.
- `fill:` (boolean) - default true - false leaves the track bare: the thumb pulls no fill behind it.
- `fill_class:` (string) - The fill's bg-* and the text-* written on it (the theme's primary when unset); with fill: false it colours the success alone.
- `hint:` (boolean) - default true - Nudges the thumb every few seconds until it has been touched.
- `mirror:` (boolean) - default false - The held thumb's rim mirrors the page round the track, and the icon glows.
- `pending_label:` (string) - Written beside the spinner while a promise given to waitUntil runs.
- `pull_page:` (any) - default false - true, or the side the sweep after it comes from (:top, :bottom, :left, :right or :center; true is the sweep's own default): the page leans in as the thumb is pulled, for a sweepPage the :confirm listener plays. Only where a sweep can play.
- `reset_after:` (integer) - default 0 - Milliseconds after a success before the track opens again; 0 stays confirmed.
- `shimmer:` (boolean) - default true - The label is dim and a band of light crosses it, at rest and under the glass.
- `success_label:` (string) - Written beside the check once it succeeds.
- `threshold:` (float) - default 0.9 - Share of the track the thumb must pass before letting go confirms; the end itself confirms without letting go.
Slots: icon (The thumb's icon at rest, in place of the chevron; the check takes its place on a success.).
- PART `liquid-glass-slide-to-confirm` - The slider: the track the thumb runs in, named by the instruction | states: data-liquid-glass-host (always - marks it as glass for other glass on the page); data-state=idle|pending|success (always - where the action is); data-disabled (disabled: true); data-liquid-glass-moving (while the glass draws the thumb); data-liquid-glass-traveling (while the thumb's glass is clear)
- PART `liquid-glass-slide-to-confirm-canvas` - The canvas the thumb's glass is drawn in, placed by the engine
- PART `liquid-glass-slide-to-confirm-track` - The track; once confirmed its left edge retreats into the thumb
- PART `liquid-glass-slide-to-confirm-bed` - The track's grey pill, which swells round the held thumb
- PART `liquid-glass-slide-to-confirm-done` - The success colour under the thumb, without the glass
- PART `liquid-glass-slide-to-confirm-status` - The pending or success label, beside the drawn-in thumb
- PART `liquid-glass-slide-to-confirm-label` - The instruction (or the error label), beside the thumb | states: data-failed (after a failure, until the next slide); data-shimmer (shimmer: true and not disabled)
- PART `liquid-glass-slide-to-confirm-words` - The label's words and the band over them
- PART `liquid-glass-slide-to-confirm-dim` - The words, dim while the band of light runs
- PART `liquid-glass-slide-to-confirm-band` - The band of light that crosses the label
- PART `liquid-glass-slide-to-confirm-lit` - The label lit, seen through the band
- PART `liquid-glass-slide-to-confirm-fill` - The fill the thumb pulls behind it
- PART `liquid-glass-slide-to-confirm-copy` - The label's copy written on the fill
- PART `liquid-glass-slide-to-confirm-thumb` - The thumb
- PART `liquid-glass-slide-to-confirm-disc` - The white disc: the thumb's look until its glass draws; data-liquid-glass-slide="disc" is where a sweep's ring opens
- PART `liquid-glass-slide-to-confirm-mark` - The thumb's icon at rest
- PART `liquid-glass-slide-to-confirm-glyph` - The icon: the chevron, or the icon slot
- PART `liquid-glass-slide-to-confirm-ink` - The chevron's stroke, which bends into the check
- PART `liquid-glass-slide-to-confirm-spinner` - The spinner, while the action runs
- PART `liquid-glass-slide-to-confirm-check` - The check, on a success
- PART `liquid-glass-slide-to-confirm-announcer` - Announces the pending, success and error labels
- WIRING root: `community--liquid-glass-slide-to-confirm` registers; values threshold, reset_after, hint, shimmer, fill, mirror (if mirror), disabled (if disabled), pending_label (if pending_label), success_label (if success_label), error_label (if error_label), pull_page (if pull_page?), pull_from (if pull_side)
- RULE: The instruction is the content block, plain text: liquid_glass_slide_to_confirm { "Slide to send $240" }.
- RULE: Listen for community--liquid-glass-slide-to-confirm:confirm; pass a promise to event.detail.waitUntil to stay pending until it settles (a rejection springs it back with error_label:).
- RULE: It fills its container: set its width on a parent or with class: (max-w-64).
- RULE: fill_class: takes the fill's bg-* and the text-* written on it; fill: false leaves the track bare.
- RULE: pull_page: true leans the page in with the pull, for a :confirm listener that calls sweepPage with sweepFrom(event.target); wrap the slide in a box marked data-liquid-glass-sweep-keep.
