# community_liquid_glass_action_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_action_button (`liquid_glass_action_button`)

Class: Community::LiquidGlassActionButton::Component - BEM block `community-liquid_glass_action_button`.
- `material:` (symbol) - one of clear|tinted, default "clear", required - :clear bends the page behind it; :tinted is painted in the button's own bg-* class.
- `size:` (symbol) - one of sm|md|lg, default "md", required - :sm (32px), :md (40px) or :lg (48px) tall, with the type and the droplet to match.
- `disabled:` (boolean) - default false - Disables the button: faded, and the glass keeps still.
- `error_label:` (string) - Replaces the idle label after a failure, until the next press.
- `icon:` (symbol) - default "arrow-right" - A Lucide icon's name: the droplet's idle icon.
- `pending_label:` (string) - The label while the action runs (the idle label when unset).
- `reset_after:` (integer) - default 0 - Milliseconds after a success before the droplet splits off again; 0 stays merged.
- `reset_key:` (string) - Change it (a Turbo morph) to return to idle: the droplet splits off again.
- `success_label:` (string) - The label once the action has succeeded (the idle label when unset).
- `sweep:` (any) - true, or { from: :top | :bottom | :left | :right | :center, colors: [four hex colours] }: on a success the page turns behind a wave of colour.
- `tint:` (float) - Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset.
- PART `liquid-glass-action-button` - The button: Poetry's, as the glass's host | states: data-state=idle|pending|success (always - where the action is); data-material=clear|tinted (always - material:); data-liquid-glass-ready (once the glass's first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured: the colour it ends up)
- PART `liquid-glass-action-button-label` - The label's box, faded at its edges, which springs to the new text's width
- PART `liquid-glass-action-button-sizer` - The label's text, unseen, which the box's width follows
- PART `liquid-glass-action-button-words` - The label's words, which change letter by letter
- PART `liquid-glass-action-button-spacer` - Room at the end of the body for the droplet while it is apart
- PART `liquid-glass-action-button-fallback` - The divider of the CSS look, hidden once the glass draws
- PART `liquid-glass-action-button-drop` - The droplet's place at the end of the button
- PART `liquid-glass-action-button-glyph` - One of the droplet's marks: the icon, the spinner or the check
- PART `liquid-glass-action-button-announcer` - Announces the pending, success and error labels
- WIRING root: `community--liquid-glass-action-button` registers; values pending_label (if pending_label), success_label (if success_label), error_label (if error_label), reset_after, reset_key (if reset_key), sweep (if sweep?), sweep_from (if sweep?), sweep_colors (if sweep_colors?); actions command on command, press on click
- WIRING label: `community--liquid-glass-action-button` targets label
- WIRING sizer: `community--liquid-glass-action-button` targets sizer
- WIRING words: `community--liquid-glass-action-button` targets words
- WIRING drop: `community--liquid-glass-action-button` targets drop
- WIRING glyph: `community--liquid-glass-action-button` targets glyph
- WIRING announcer: `community--liquid-glass-action-button` targets status
- RULE: The idle label is the content block, plain text: liquid_glass_action_button { "Deploy" }.
- RULE: Listen for community--liquid-glass-action-button:action; give event.detail.waitUntil the action's promise to stay pending until it settles (a rejection splits the droplet off again and shows error_label:).
- RULE: Tinted glass takes its colour from the button's own background: material: :tinted with a bg-* and a text-* class.
- RULE: Give sweep: to the one action that turns the whole page; one per page, not one per button.
