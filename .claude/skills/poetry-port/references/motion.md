# motion - an original that animates, written as CSS

For an original whose parts animate with a motion library's variants and
transitions (the animated icons, small effects), where the port is CSS
keyframes and no JavaScript. Springs, scroll-linked values, drag and
layout animation that cannot be keyframes go to poetry-motion instead.

Every rule here was settled against the original running in a browser.
The rules written before that, from reading the original's code alone,
were wrong in 157 of 447 ports: a motion library's defaults are not
CSS's. Read its source for anything this page does not cover, and say in
the notes which file answered.

## The shape of an animated icon

- One small component per icon: `component.rb`, a template, `style.rb`,
  `preview.rb`. No controller, no poetry-motion, nothing it builds on.
- The root is a `<span>` (`inline-flex shrink-0 items-center
  justify-center`), so the icon sits inside a button or a link. It holds
  the original's `<svg>` with every path, line, circle, rect and group
  the original draws, in the same order, with the same geometry;
  `aria-hidden="true"`, `focusable="false"`, width and height from
  `size:`. Copy `overflow` and the line caps only when the original sets
  them.
- Each animated element carries its own `data-slot`, beginning with the
  item's slot and named for what it is (`<slot>-arrow`), even when two
  share a timing.
- The server renders the rest state. An element that rests at opacity 0
  is hidden through its style class.
- All motion is in the item's `css`: `@keyframes` named
  `community-<name>-<what>` at the top level, and the rules that run them
  twice, so reduced motion keeps the rest state and the page's
  `data-motion` comes before the visitor's setting
  (`script/check_registry` refuses an item that asks the system alone):

  ```css
  @media (prefers-reduced-motion: no-preference) {
    :where(:root:not([data-motion="reduce"])) {
      /* the rules */
    }
  }
  :where(:root[data-motion="full"]) {
    /* the same rules */
  }
  ```

  The rest-state rule (`transform-box`, an opacity of 0) lists the
  animated parts by exact slot, outside both.
- Options: `size:` (the original's default), `stroke_width:`, and
  `trigger:` (`:self`, or `:host` for the original's controlled mode),
  rendered as `data-trigger`. No class option: Poetry merges `class:`
  onto the root.
- The trigger selector, the same in every icon (substitute the slot):

  ```css
  [data-slot="<slot>"][data-trigger="self"]:hover,
  :is(a, button, [role="button"], [tabindex]):focus-visible [data-slot="<slot>"][data-trigger="self"],
  [data-lucide-animated-host]:is(:hover, :focus-visible, :has(:focus-visible)) [data-slot="<slot>"][data-trigger="host"],
  [data-slot="<slot>"][data-animate="true"]
  ```

  `:self` runs on the icon's own hover and when the link or button round
  it has keyboard focus; `:host` runs while the nearest element the host
  marks is hovered or focused; a host script sets `data-animate="true"`
  to start it and removes it to stop.
- Every selector names exact slots, one rule per part. A prefix match
  (`[data-slot^="...-alarm-clock-"]`) also catches `alarm-clock-check`.
- The demo is one row that fits 340 px: the icon at its default size, the
  icon at 16 px inside an outline button labelled with its action (the
  button marked as the host, the icon `trigger: :host`), and one at 40 px
  in the muted colour.
- The notes say in one line what keyframes each part runs, and under
  "Left out" that leaving mid-animation snaps to rest where the original
  eases back.

## From transition objects to CSS

- **Keyframes.** `[a, b, c]` becomes stops at its `times`, or evenly
  spaced. A list of times counts only when its length matches the
  values. The ease goes on the animation and applies to each segment.
  `easeInOut` is `cubic-bezier(0.42, 0, 0.58, 1)`, `easeIn`
  `cubic-bezier(0.42, 0, 1, 1)`, `easeOut` `cubic-bezier(0, 0, 0.58, 1)`.
- **Defaults.** A duration with no ease is `easeOut`, everywhere. A
  transition object with no duration is 0.3 s. No transition at all:
  three or more values run 0.8 s on `easeOut`; a single transform target
  (x, y, rotate) is a spring of stiffness 500 and damping 25; scale is
  stiffness 550 and damping 30; opacity and colour are 0.3 s on
  `cubic-bezier(0.25, 0.1, 0.35, 1)`.
- **Springs.** `script/spring_easing STIFFNESS DAMPING [MASS]` prints the
  duration and the `linear()` easing to paste. A duration written beside
  a spring's numbers is ignored. With `--travel` it also says when a step
  that waits for the spring starts.
- **Delay and repeat.** `delay` is `animation-delay` with
  `animation-fill-mode: both`: the first keyframe is held through it.
  `repeat: Infinity` is `infinite`; a reversed or mirrored repeat is
  `alternate`; a repeat delay is folded into the keyframe percentages.
- **A held end state** (`y: -1.5`, no array) is a keyframe from rest to
  it with `animation-fill-mode: both`.
- **Two motions on one element** with different timing go on two
  properties that compose (`translate` for one, `transform` for the
  other), or a `<g>` wrapper takes one. Never two animations on one
  property.
- **Units and pivots.** x and y are px in the view box: animate
  `translate`; rotate is `rotate`, scale is `scale`. An animated SVG
  child turns about its own box's centre: `transform-box: fill-box;
  transform-origin: center`. A static origin in the original's style does
  not survive once the part is animated; an origin set in a variant, or
  on the `<svg>` itself, does. Animate the whole icon only when the
  source animates it.
- **Path length and offset.** Give the path `pathLength="1"` and animate
  `stroke-dasharray: <length> 1` and `stroke-dashoffset: <minus the
  offset>`. At rest no dash is set.
- **Geometry that moves** (`x1`, `y2`, `r`, `d`) is ported as the same
  geometry, never as a scale: scaling a stroked shape scales its stroke
  and squashes its caps. Turn a line into a path and animate
  `d: path(...)` when one end slides; when both ends meet in the middle,
  shrink one dash about the middle.

## The rules that reading alone gets wrong

- **A value's own transition takes nothing from the root.** In
  `{ duration: 0.4, delay: 0.15, opacity: { duration: 0.1 } }` the
  opacity gets 0.1 s and nothing else: no delay, no ease. It starts at
  once while the other values wait. An ease on the root does not reach a
  value with its own object either.
- **A value with only a delay of its own is not defined.** It keeps the
  delay and takes the library's default for the value, not the root's
  duration.
- **A transition given when the animation is started replaces the
  variant's.** `start("name", { delay: n })` drops the variant's spring,
  duration and per-value objects: what runs is the delay and the default
  for each value.
- **Opacity is eased over the whole animation**, not each segment, when
  it has three or more stops (the browser's own engine runs it): each
  stop sits where the whole curve reaches it. Give opacity its own
  keyframes, apart from the transforms that share its transition. Only a
  repeat delay above nothing, a mirrored repeat or a list of eases put it
  back on the per-segment path.
- **Opacity times that do not start at 0** get a first keyframe from the
  element's own opacity: `[0, 1]` at times `[0.5, 1]` on a visible
  element fades out and back in.
- **A step that waits for a spring** starts when the spring is slow and
  near enough, read every 50 ms, not when it has settled to a thousandth.
- **The first hover is not the rule.** A part with no starting value
  jumps on the first hover and animates from the second on. Port what
  every later hover does. The rest pose is the stock glyph unless the
  icon cannot animate from it.

## What a comparison with the original cannot see

Stroke width and fill, a dash that stands for a moving end, and an
original that swaps elements in and out. Render the original's states
beside the port's for those.
