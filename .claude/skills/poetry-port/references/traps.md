# traps - what went wrong before, by where it bites

Each line is something a check or a reviewer caught in a port that had
passed its porter's own check. The groups are in the order reviews met
them most often.

## Accessibility

- A scrolling region the keyboard cannot reach: give it `tabindex="0"`,
  `role="region"` and an `aria-label` naming what it holds.
- A role without the children it requires: an empty grid's message sits
  in a row and a cell; an empty listbox's message is an option that cannot
  be chosen.
- A progress bar, a listbox or a hidden file input with no name.
- An icon that says something on its own (a failed mark, a status) takes
  Poetry's `label:`. Given `role` and `aria-label` as attributes it is
  still `aria-hidden`: every check passes and a screen reader hears
  nothing. Hold it in a probe (`attr(icon, "aria-hidden").nil?`).
- Controls nested inside a button (a card whose trigger holds its links):
  put the toggle beside the content and stretch its hit area.
- `aria-expanded` or `aria-haspopup` on an element that may not carry
  them (a textarea). A popover's trigger must be a real button, not a
  span with a button's attributes.
- Text that is spelled letter by letter reads from a visually hidden copy
  of the whole text, not from an `aria-label` on an element that may not
  carry one.
- A hover card's content is not reached by keyboard: when it holds the
  link a person needs, the trigger itself is the link.
- A dialog or window that opens focuses the field its content marks, or
  its title; never its first tab stop by accident (a resize handle).
- A label rule in a restyle targets `label[data-slot="label"]`, never
  every label inside the component: a button's inner label is one too.

## Colours and tokens

- `primary` and `accent-foreground` are one colour in the default theme:
  a gradient between them is flat. Use `var(--chart-1)` and
  `var(--chart-4)`.
- Every chart token is blue in the default theme. A note never calls one
  orange or pink, and a demo shows an original's palette by passing its
  colours in.
- `primary` is near-black: a light, a glow or a ray based on it reads as
  grey smoke (use a chart token or the foreground at low opacity), and it
  is never a "good" colour (`text-success` is).
- There is no `--destructive-foreground`: text on a destructive fill is
  `text-background`.
- A chart token used as text fails contrast on white; `text-info` reads.
- One token on a surface that stays dark in both schemes takes the page's
  darker value in light mode: give the surface's coloured text `dark`
  beside the token class.
- Content layered over content (a lens, a popover, a zoomed copy) carries
  its own background, or the layer under it shows through.
- A mark over a tint costs contrast: work out how deep it can be for the
  text on it to keep 4.5:1.
- Where the original's class merge drops a conflicting class
  (`rounded-lg` then `rounded-full`), keep only the one that wins: the
  built stylesheet does not merge them.
- A restyle's rules meet Poetry's own utilities on the same element:
  look in the screenshot for a border, a ring or a position Poetry still
  adds, and override it in the scoped rule.

## Controllers at runtime

None of these shows in the rendered HTML. The browser steps and the
probe find them.

- A controller that names its own member `data`, `targets`, `element`,
  `context`, `scope`, `application` or `identifier` overwrites Stimulus's
  and throws on the next read. Keep state under another name.
- A relative import: one 404 and no controller on the page connects.
- A controller that keeps a clock running after its starting value was
  dropped, or a demo that provokes a failed request to show a fallback:
  a console error on every load.
- A server-set state (`data-selected`) beside a client one
  (`:has(:checked)`): the two disagree after the first click. Never set
  on the server what a checkbox drives in the browser.
- An input moved into a form submits on any Enter: a composer's
  controller stops Enter with Shift held and while a reply is running.
- A spring on a number with no unit jumps in one frame: animate it
  through a custom property or give it a unit, and confirm it in a probe
  with motion on.
- Poetry's scheme is the `.dark` class on `<html>`. A port never falls
  back to `prefers-color-scheme`.
- A panel Poetry's popper places must not carry a transition that covers
  `left`, `top` or every property (`duration-200` alone does): it opens
  over its trigger and travels. Give it `transition-none`, or name the
  properties.
- A window that opens takes focus on purpose; a screenshot can hide a
  focus mark that a transition had not drawn yet.

## The demo

- The pilot host lays demos out in a flex row: a root without `w-full`
  and `min-w-0` shrinks to its content.
- A clock, today's month, an elapsed timer, a countdown, a random
  pattern: the saved demo's text is held to the host's exactly.
- A demo taller than 6000 px, or a block that fills the window with a
  margin round it: its height never settles in a frame.
- External media must load in Chrome, not only answer a request made by
  hand. A lazy image in a hidden panel counts.
- A display class on a closed dialog's content (`flex` on a sheet) beats
  the browser's rule for a closed dialog and draws it: use `open:flex`.
- A card in a flex column takes `shrink-0`; a grid of cards
  `items-start`.
- Letter-by-letter or word-by-word markup has no whitespace between its
  spans (`safe_join`), or the page shows a space between every letter.

## Slots, names and ids

- A `data-slot` the port adds that does not begin with the root's slot:
  two items can then share one.
- Keyframes prefixed `community-` and not `community-<name>-`.
- Renaming the `data-slot` of a poetry-motion component the port builds
  on switches its behaviour off: its rules key on the slot.
- `poetry_instance_id` asked for twice: the mask and what names it, the
  gradient and its fill, the label and its `aria-describedby` each get a
  different id. Nothing fails; the picture is simply not drawn. Memoize.
- An SVG with ids pasted ready-made and rendered twice: the second copy
  is blank. Markup pasted with a reference whose definition was left
  behind: the path is not painted.
- `object_id` as an id changes on every render and breaks a morph.
- A class whose name has single-letter segments (`AZ`) may not load under
  the name printed: use the one Rails loads from the folder.
- A part's `states:` key that is not `data-*`: an `aria-*` state raises
  at class load and leaves a broken pilot copy, which blocks the next
  build until the copy is deleted.

## Composing Poetry components

- A Poetry component composed where it cannot do what the original does:
  check its options in the `poetry` skill before choosing it, and say the
  gap in the notes ("Poetry gap:").
- Ported direct-child selectors (`[&>...]`) miss Poetry's wrapper
  elements: where the original rendered a fragment, Poetry has a real
  element with a `data-slot`.
- To override a class a Poetry component sets under a variant, use the
  same variant (`data-vertical:self-center`); a plain utility loses.
- A composed part that a merged restyle also styles forces its own sizing
  with `!` utilities.
- Before adding padding to a restyle, read the component's rendered
  markup for its own spacers.
- A merged controller with a fixed selector is reused by rendering its
  slot names, never copied.
- `form_with` drops a string-keyed Stimulus attribute passed loose
  (`"data-x-target" => ...`): put it under `data: { x_target: ... }`.

## CSS and Tailwind

- Tailwind's translate, scale and rotate utilities set the individual
  properties, not `transform`: a keyframe that runs beside them animates
  `scale` or `translate`, never `transform`, or the two stack.
- Keep every transform class that sits beside a moving keyframe in the
  original: the keyframe moves along the element's rotated axis.
- A unitless arbitrary value on a shared utility compiles to nothing
  (`stroke-[1.5]`).
- A table in a narrow container needs a scroller: its cells never wrap.
- A library that mounts into an element (a map, a chart, a canvas engine)
  may add its own class with a position or a size: check the element's
  box in the screenshot, and win with `!` utilities.
- A state modifier in the original may be a data attribute, not a
  pseudo-class (`[data-disabled]`): read which element carries it.
- A disabled look keys on the component's own disabled flag, not on any
  disabled child (a number field at its maximum has a disabled stepper).
- A restyle of an element a host dresses with utilities (a button's
  `w-full`, a shadow) puts its look in `@layer base`: there it beats
  Poetry's `cn-*` theme rules on specificity and loses to the host's
  utilities. Only what must beat the composed component's own utility
  classes (`transition-all`, `outline-none`) stays outside the layer.

## Motion read from the original

- A motion library's defaults are not CSS's. Read them from its source,
  never guess: the default ease with a duration and no ease, a value's
  own transition taking no delay from the root, opacity eased over the
  whole animation, an SVG part's pivot at its own centre once it is
  animated.
- Animate the whole icon only when the source does: a whole-icon rotate
  plus a path rotate doubles the turn.
- A list of keyframe times counts only when its length matches the
  values; else the values are spaced evenly.
- A two-step sequence starts its second step only after every part of
  the first has finished.
- The pose holds while hovered and returns on leave; it never snaps back
  mid-hover. A selector never catches a sibling's class
  (`alarm-clock` and `alarm-clock-check`).
- Settle a pattern against the original running in a browser before
  using it on many items. One timing rule written from reading alone was
  copied into 447 icons, and 157 had to be brought back.

## Ruby written from JavaScript

- A hash or a bit trick keeps JavaScript's 32-bit signed arithmetic
  (`x & 0xffffffff`, then subtract `2**32` above `2**31 - 1`): Ruby's
  integers never overflow, so the numbers drift. Compare a few outputs
  with the original's.

## Probes

- `press("Shift+ArrowRight")` in `script/probe` holds no modifier under
  Ferrum 0.20.1: it sends Shift as a key of its own. Hold it with
  `@page.keyboard.hold(:shift) { @page.keyboard.type(:right) }`. An
  existing probe that relies on `press("Shift+...")`, `Meta+` or
  `Control+` may be testing the bare key (cult-ui's Control+Enter note in
  libraries.md is the same bug).
- A probe `js(...)` of two statements runs only the first: wrap it in an
  IIFE.

## Maps

- Maps default to OpenFreeMap through MapLibre GL
  (`https://tiles.openfreemap.org/styles/positron`, and `.../dark` for
  the dark scheme): free, no key. The style's address stays an option a
  host can point anywhere.
