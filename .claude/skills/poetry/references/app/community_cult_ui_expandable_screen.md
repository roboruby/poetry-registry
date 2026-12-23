# community_cult_ui_expandable_screen - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_expandable_screen (`cult_ui_expandable_screen`)

Class: Community::CultUiExpandableScreen::Component - BEM block `community-cult_ui_expandable_screen`.
Content block REQUIRED (the expanded screen) - a blockless call raises.
Slot REQUIRED: with_trigger (the control that expands the screen) - a call without it raises.
- `animation_duration:` (float) - default 0.3 - Seconds the panel takes to grow to full screen.
- `close_button_class:` (string) - Classes merged onto the close button, which takes the panel's text color.
- `content_class:` (string) - Classes merged onto the panel; bg-primary text-primary-foreground by default.
- `content_radius:` (string) - default "24px" - The expanded panel's corner radius, a CSS length.
- `default_expanded:` (boolean) - default false - Renders the screen already expanded.
- `label:` (string) - required - The expanded screen's accessible name, announced when it opens.
- `lock_scroll:` (boolean) - default true - Stops the page behind from scrolling while it is expanded.
- `show_close_button:` (boolean) - default true - Renders the round close button in the panel's corner.
- `trigger_radius:` (string) - The corner the panel grows from and shrinks back to, a CSS length; the trigger's own corner when blank.
Slots: trigger (The control that expands the screen - a composed Button (keywords are Button props), wired for you (aria-expanded, aria-controls); compose: true yields the wiring for your own control.; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-expandable-screen` - The root around the trigger: the box the panel grows from (the original's transparent background layer), with trigger_radius as its corner | states: data-open (expanded); data-closed (collapsed)
- PART `cult-ui-expandable-screen-trigger` - Holds the trigger; fades and shrinks away while the screen is expanded and comes back after the panel starts to close | states: data-open (expanded); data-closed (collapsed)
- PART `cult-ui-expandable-screen-content` - The modal <dialog> that holds the panel, a viewport-filling frame with no backdrop | states: data-open (expanded); data-closed (collapsed or shrinking back)
- PART `cult-ui-expandable-screen-panel` - The full-screen panel the morph clips: content_class colors it, content_radius rounds it, and it scrolls
- PART `cult-ui-expandable-screen-body` - The content block, faded in after the panel starts to grow
- PART `cult-ui-expandable-screen-close` - The round close button in the panel's top right corner
- WIRING root: `community--cult-ui-expandable-screen` registers; values duration, lock_scroll
- WIRING trigger: `community--cult-ui-expandable-screen` targets trigger
- WIRING control: `community--cult-ui-expandable-screen` actions expand on click; targets control
- WIRING content: `community--cult-ui-expandable-screen` actions collapse on cancel, closed on close, submitted on submit; targets content
- WIRING panel: `community--cult-ui-expandable-screen` targets panel
- WIRING close: `community--cult-ui-expandable-screen` actions collapse on click
- RULE: with_trigger(compose: true) { |wiring| ... } composes YOUR control as the trigger: the block is yielded the trigger wiring (the Stimulus behavior the overlay needs; poppers add id/aria and their trigger slot, modals hand only the open action) - splat it onto a wiring-free control (poetry_sidebar_menu_button, a plain tag); without compose: the classic composed Button renders.
- RULE: label: is the expanded screen's accessible name; with_trigger takes Button props and opens it.
- RULE: The content block is the whole screen: lay it out to fill the panel and scroll, and leave the top right corner to the close button.
- RULE: Close it from inside with Escape, the close button, a form with method="dialog", or any control wired to community--cult-ui-expandable-screen#collapse.
