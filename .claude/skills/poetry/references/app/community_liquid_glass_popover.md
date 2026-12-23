# community_liquid_glass_popover - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_popover (`liquid_glass_popover`)

Class: Community::LiquidGlassPopover::Component - BEM block `community-liquid_glass_popover`.
Slot REQUIRED: with_trigger (the button the panel unfolds from) - a call without it raises.
Slot REQUIRED: with_title (the panel's accessible name) - a call without it raises.
- `align:` (symbol) - one of start|center|end, default "center" - The panel's alignment against the button: :start, :center or :end.
- `content_class:` (string) - Classes merged onto the panel (w-80 widens it).
- `from:` (symbol) - one of top|bottom, default "bottom" - The way the panel comes into place: :bottom (up from below) or :top (down from above).
- `modal:` (boolean) - default false - While open, the rest of the page takes no presses and focus stays in the panel.
- `over:` (symbol) - one of center|edge, default "center" - :center lays the panel around its button, the button in its middle; :edge grows it from the button's own edge, away from it (see side:).
- `side:` (symbol) - one of top|bottom, default "bottom" - With over: :edge, which way the panel grows from its button: :bottom or :top (it flips when there is no room).
- `side_offset:` (integer) - Places the panel that many px off its button instead of over it.
- `tempo:` (symbol) - one of default|quick - :quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset.
Slots: trigger (The button the panel unfolds from: its content as the block (an icon and a label), class: to resize it (h-12 px-5 text-[15px] by default), label: to name a button that shows only an icon, disabled: and other keywords for Poetry's button.; with_trigger yields NOTHING to the block - no |param|, write content directly), title (Names the panel (an h2 at the top of its content).), description (Says what the panel is for, under the title.).
- PART `liquid-glass-popover` - Poetry's popover root, which lays out as its contents
- PART `liquid-glass-popover-label` - The trigger's content, which sways with the glass and is spelled letter by letter
- PART `liquid-glass-popover-list` - The panel's content in one column: what the glass fades in and carries
- PART `liquid-glass-popover-title` - The panel's name, an h2
- PART `liquid-glass-popover-description` - What the panel is for, under the title
- PART `liquid-glass-popover-close` - A button that closes the panel: Poetry's button, a capsule
- WIRING root: `community--liquid-glass-popover` registers; values from, tempo (if tempo)
- WIRING trigger: `community--liquid-glass-popover` targets trigger
- WIRING label: `community--liquid-glass-popover` targets label
- RULE: Build it in the block: popover.with_trigger { "Remind me" } is the button and popover.with_title names the panel; the rest of the block is the panel's content.
- RULE: popover.close { "In an hour" } is a button that closes the panel; listen for community--liquid-glass-popover:close (detail { value }) to act on it. variant: :solid marks the main one.
- RULE: A plain list of actions is a dropdown menu, and choosing a value for a form is a select, not this.
- RULE: The trigger is clear glass: put something behind it to bend (a pattern, an image), as the demo does.
