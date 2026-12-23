# community_liquid_glass_toast - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_toast (`liquid_glass_toast`)

Class: Community::LiquidGlassToast::Component - BEM block `community-liquid_glass_toast`.
- `align:` (symbol) - one of start|center|end, default "end" - :start, :center or :end: where along that edge it stands.
- `blur:` (float) - default 10.25 - The toasts' glass: how much the page is frosted, in px like CSS blur().
- `expanded:` (boolean) - default false - Keeps the stack a list, with no Show less in its header.
- `gather:` (boolean) - default true - The page leans in towards a toast as it arrives and ripples as it lets go; false keeps it still.
- `hotkey:` (string) - default "F6" - The key that moves focus to the newest toast.
- `labels:` (any) - The header buttons' words, { less: "Show less", clear: "Clear" } by default.
- `limit:` (integer) - default 3 - How many toasts show at once; the rest wait, their timers held.
- `offset:` (integer) - default 16 - How far the stack keeps from the edges of the screen, in px.
- `optics:` (any) - Fine tuning of the toasts' glass, the original's GlassOptics with snake_case keys, merged over the toasts' own (a line colour or opacity applies to dark glass too).
- `side:` (symbol) - one of top|bottom, default "top" - :top or :bottom: the edge of the screen the stack stands on.
- `tint:` (float) - default 0.6 - The toasts' glass: how much tint covers the page, 0 to 1 (white on a light page, black on a dark one).
- `title:` (string) - The list's name, at the start of its header while the stack is open (Notifications).
- PART `liquid-glass-toast` - The stack: Poetry's toaster (role=region), fixed to its edge of the screen | states: data-side=top|bottom (always - side:); data-align=start|center|end (always - align:); data-listed (the stack is open as a list (pressed, focused, or expanded: true)); data-headed (the open list has two toasts or more: its header takes room)
- PART `liquid-glass-toast-head` - The open list's header: its name and its two buttons | states: data-shown (the list is open with two toasts or more that stay); data-reaching (the pointer or the keyboard's focus is on the clear button)
- PART `liquid-glass-toast-haze` - The header's frost, reaching past its row
- PART `liquid-glass-toast-haze-layer` - One layer of the frost, each more blurred than the one before
- PART `liquid-glass-toast-row` - The header's row: the name and the buttons
- PART `liquid-glass-toast-title` - The list's name
- PART `liquid-glass-toast-reveal` - A header button's face: its word and its icon, one over the other | states: data-at=rest|reach (always - when the word shows)
- PART `liquid-glass-toast-word` - The word a header button shows
- PART `liquid-glass-toast-word-text` - The word itself, measured
- PART `liquid-glass-toast-mark` - The icon a header button shows
- WIRING root: `community--liquid-glass-toast` registers; values glass, gather, expanded, offset, tint, blur; actions down on pointerdown, drag on pointermove, lift on pointerup/pointercancel, press on click, hold on pointerenter/focusin, release on pointerleave/focusout, arrived on poetry:toast:show
- WIRING head: `community--liquid-glass-toast` targets head
- WIRING haze: `community--liquid-glass-toast` targets haze
- WIRING haze_layer: `community--liquid-glass-toast` targets layer
- WIRING reveal: `community--liquid-glass-toast` targets reveal
- WIRING less: `community--liquid-glass-toast` actions less on click; targets less
- WIRING clear: `community--liquid-glass-toast` actions clear on click, reach on pointerenter/focus, unreach on pointerleave/blur; targets clear
- RULE: Render liquid_glass_toast once in the layout; toasts are Poetry's: poetry_toast in its block, in a <template> a trigger stamps, or turbo_stream.poetry_toast.
- RULE: A toast with an action is kept by Poetry until it is closed: pass duration: 5000 for one that leaves by itself.
- RULE: A glass button shows a templated toast with data: Community::LiquidGlassToast::Component.trigger_data(template:).
- RULE: Keep toasts rare: the page leans in for each one (gather: false keeps it still).
