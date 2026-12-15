# libraries - what is settled for a library's items

Each library's first ports settled how its items are ported. Read the
section for the origin before the first line; read two of its merged
ports under `registry/items/` beside it. A new library has no section:
port three items that differ from one another first, check them against
the originals in a browser, write the section, and only then port the
rest (`references/batch.md`).

## Items a Rails host backs (@supabase)

- A port renders what the Rails host shows. A component takes its data as
  options; a block keeps sample arrays at its top.
- Every form and link points at a route the host passes in. No port
  ships a JavaScript client, a management API proxy or an AI route. What
  the original read from the browser session comes from the host's
  current user, on the server.
- A UI repeated per framework is ported once; its twins are skipped
  "same UI as `<item>`".
- Only a feature that needs the client in the browser (realtime chat,
  presence cursors) takes the project's address and publishable key as
  options.

## Unstyled primitives with a stylesheet (@react-aria)

- Where Poetry ships the component, the item is a restyle:
  `type: registry:style`, no `files/`, `restyles: <component>`, its `css`
  scoped to `.react-aria-<family>-<item>` and reaching
  `[data-slot="<component>"]` or one of its parts (`dialog-content`).
- An overlay Poetry moves to `body` takes the class through its
  `content_class:`; else it is scoped as
  `body:has(.<item-class>) [data-slot="<component>-content"]`. Probe the
  open overlay's computed style.
- Where Poetry has no equivalent, a small component over Poetry's
  primitives. A support item with no component of its own is skipped,
  and a theme file is never ported.
- A hooks item with the same markup and stylesheet as a ported CSS item
  is a twin. A Tailwind item is its own restyle, since its look differs.
- The Tailwind items' token map: scope to `.react-aria-tailwind-<item>`,
  keep the original's sizes, radii and shadows, and replace each colour
  by the token that does its job:

  | In the original | In the port |
  |---|---|
  | White surfaces | `--background`, `--popover` |
  | Dark glass | The same token at 70% with the blur, under `.dark` |
  | Neutral text | `--foreground`, `--popover-foreground` |
  | Neutral borders | `--border` |
  | A black/10 and white/10 hairline pair | One `foreground/10` |
  | The blue focus ring | `outline-ring` |
  | Blue highlights | A mix of `--ring` or `--accent` |
  | A black/50 backdrop | Stays black |

- Its state modifiers (`disabled:`, `selected:`) match data attributes
  (`[data-disabled]`), not pseudo-classes: read which element carries
  the attribute. Hover is never painted on a disabled element. Check a
  variant against the original's inline style before porting it: a state
  the inline style always overrides never shows.
- Before adding padding, read the Poetry component's rendered markup for
  its own spacers, and compare where labels start at each level.

## Chat and assistant interfaces (@assistant-ui)

- The host owns the thread. A message is
  `{id:, role:, parts:, status:}`; each part keeps the original's `type:`
  list with snake_case keys; a suggestion is `{prompt:, title:, label:}`.
- One message, part or control is a component taking that data as
  options. A whole screen is a block with sample messages at its top.
- Every action is a `form_with` to a `url:` the host passes. Streaming
  arrives as Turbo Streams: each message and part has a stable DOM id (a
  message's root is `message_<id>`), and running is a `data-status` the
  server sets. Stimulus does only the browser's work.
- Shared helpers are modules called by full name. Every address that
  comes from a model goes through `safe_href`, from the merged
  `assistant-ui-elements-href`.
- Nothing on another host is fetched as the page renders: an address a
  model or a tool supplied tells its host the chat was viewed. An image,
  a poster, a media source or a favicon there is drawn only when the
  same helper's `can_preload?(url, origins)` says so, and the component
  takes the list of origins as an option (`media_origins:`,
  `image_origins:`). A player holds its source until play is pressed.
- A turn with status `"error"` may carry `run_state:` (`"stale"` or
  `"in-progress"`), which the host decides from its own record of the
  run.
- Part shapes:
  - image `{id:, type:, src:, name:, status:, reason:, prompt:}`
  - attachment `{id:, type:, name:, content_type:, src:, status:, error:}`
  - file `{id:, type: "file", src:, name:, content_type:, source_type:, status:}`
  - source `{id:, type: "source", source_type:, url:, title:}`
  - quote `{text:, message_id:}`
  - reasoning: `duration:` in whole seconds, summed across a group
  - tool call: status `"running"`, `"requires-action"`, `"complete"` or
    `"error"` (with `reason:` and `error:`); `timing:` is
    `{started_at:, completed_at:}` in epoch milliseconds; a call that
    waits on a decision carries `approval:` and is drawn with
    `assistant-ui-tool-fallback`
  - a message may carry `metadata:`; directives read
    `:type[label]{name=id}`
- An input moved into a form submits on any Enter: the composer's
  controller stops Enter with Shift held and while a reply is running.

## Components the registry calls blocks (@tool-ui, @manifest)

Their items are marked blocks, but each is a component a host passes
data to (props in the original): port them as components with options,
like the merged ones.

## Animated icons (@lucide-animated)

One CSS-keyframe component per icon, no controller and no poetry-motion.
The whole shape and the timing rules are in `references/motion.md`. Copy
`lucide-animated-a-arrow-down` (tweens, a delay) or
`lucide-animated-alarm-clock` (springs, a shake beside a held lift),
changing only names, paths and motion.

## Maps (@mapcn)

MapLibre GL on OpenFreeMap's styles, loaded at runtime; the style's
address stays an option. A map never renders the same twice, so its
screenshot is kept unless the item's look changed.

## Effects (@magicui, @motion-primitives, @cult-ui)

- Where poetry-motion ships the effect (a dock, a number ticker, an
  animated list, a marquee, a globe), compose it, keep its `data-slot`,
  and compare its spacing and sizing with the original's: add the scoped
  rule the difference needs.
- A motion that only plays on mount renders its end state and lets the
  motion get there.
- A demo that shows a brand's logo carries the logo as the original has
  it.


- **cult-ui halo-* family**: copy `cult-ui-halo-card` and the "Halo family shape" recipe in its notes.
  - Each halo port carries its own copy of the rim under its own prefix, with no registryDependencies between halo items (the originals inline it).
  - The rim is CSS only:
    - a state root sets custom properties (glow 0.72 at rest and 0.92 lit, 0.5 and 0.78 solid, x0.82 under reduced motion; the color-mix fill over `--card` and `--muted`),
    - three blobs travel on keyframes over `left` (6, 5 and 4 s),
    - and the card's trail runs on `offset-path` and pauses rather than resets.
  - Pill items (buttons, badges) put Poetry's button (ghost) or badge inside the item's own pill frame, wearing face classes.
  - `fine-hover:` is plain `hover:`; zinc borders become `ring`; the gradients are the item's own colours (`own-colors`).
  - The state root sits on the element the original listens on: the zone label for the dropzone, the field's focus for the composer.
  - A rim palette that no variant selects is left out.
- **cult-ui shader items (@paper-design/shaders)**: copy `cult-ui-ai-blob-warp` and the "Shader pattern" in its notes.
  - The frame and a canvas, plus a Stimulus controller written from the package's dist
    (`shaders/<name>.js`, `shader-mount.js`; v0.0.81).
  - The package is credited as an npm `sources:` entry with a `LICENSE-paper-design-shaders` notice.
  - Speed is a runtime Stimulus value.
  - The loop pauses off screen, in a hidden tab and under reduced motion (one still frame), and a CSS gradient of the palette sits under the canvas.
  - The probe reads pixels from the controller's own WebGL2 context.
- **cult-ui items that inline another cult-ui item** (prompt-composer's avatar is ai-blob-warp's):
  compose the port through `registryDependencies` with the inliner's own values, in the checkout that holds it.
- **cult-ui re-exports of shadcn parts** (halo-field over Field):
  - Skip as the same UI as Poetry's component when their one change is a geometry the theme owns.
  - The halo look in their demos belongs to another item.
- **Entrances read from the runtime**: a stagger written as `mounted ? 0 : delay` in the same render that flips `mounted` does not stagger. Check the original's page before porting a delay.
- **Every keyframe honours data-motion**: the `prefers-reduced-motion` rule guarded by `:root:not([data-motion="full"])`,
  plus `:root[data-motion="reduce"]`, also for entrances (analytics-chart had only `no-preference`).
- **traps.md, probes**: `press("Control+Enter")` in `script/probe` does not hold Control on the bundled Ferrum 0.20.1 (it types "C");
  hold the modifier through the page's keyboard (as cult-ui-prompt-composer's probe does) until the harness is fixed.


- **cult-ui `animated-*` (all 34)**: deprecated aliases with `files: []` and one registryDependency
  (`halo-*`, `prompt-composer`, `rolling-number`, and their `-demo`s).
  Skip with no worker: "deprecated alias with no files; same UI as `cult-ui-<target>`".
- **cult-ui `*-demo` items (152 in the sources)**: a `registry:component` under the original's `example/`, the demo of `<item>`.
  - The item's port builds its demo from the `<item>-demo` source.
  - The demo item is then skipped as "same UI as `cult-ui-<item>`'s demo" once it is compared with the landed `demo.html.erb`.
  - It is held when `<item>` has not landed.
  - A landed demo that lacks a section is a fix to that port, not a new port.
- **cult-ui items over shadcn parts** (ai-instructions):
  - Bare registryDependencies (`popover`, `command`, `dialog`, `hover-card`) come from `@/components/ui/*` and are shadcn's,
    so compose Poetry's components even where items.json maps them to a cult-ui port of the same name.
  - Copy `cult-ui-ai-instructions` for:
    - a popover over a command with checked rows (`data-state`/`aria-checked`, since the command keeps `aria-selected`),
    - per-row hover cards,
    - and a create dialog whose new rows are cloned from a server-rendered `<template>`.
- **traps.md, focus return after a transition**: `focus()` on an element whose visibility transition still computes `hidden` does nothing.
  - Loop frames until `el.checkVisibility({ visibilityProperty: true })`, with a turn counter a new open bumps and a deadline.
  - motion-primitives-morphing-popover and cult-ui-popover both do it this way.


- **cult-ui apple-* family** (device mockups): copy `cult-ui-apple-iphone-17-pro` and the "Apple family shape" in its notes.
  - Finishes are an option rendered as `data-frame-color`, each finish a block of custom properties in the item's css.
  - Every hardware colour sits in the css keyed by slot under `own-colors` (a Tailwind palette colour written as its oklch).
  - Layers back to front are shadow, frame, bezel, screen, side buttons, highlight.
  - Size in `@layer base` as `width: min(100%, calc(<height> * ratio))` with `aspect-ratio`; a demo pins px where the original uses vh.
  - What a person works is a named button with state on data attributes and `command`/`commandfor` buttons.
  - Transitions are timed with `script/spring_easing`,
    and a duration/bounce spring is converted to stiffness and damping first (watch: 0.34/0.22 is 722/41.9).
  - A static device (`cult-ui-apple-keyboard`) is a data list drawn by one method, non-interactive keys with the press look on `:active`,
    and its own named scroll region when wider than a phone.
- **cult-ui bg-* family**: copy `cult-ui-bg-animated-fractal-dot-grid` and the "bg family shape" in its notes.
  - The root is the positioned box (height from `class:`), an aria-hidden `-layer`, a `-content` above.
  - Raw surfaces become tokens (`bg-gray-100` is `bg-muted`, a multiply blend gets `dark:mix-blend-screen`).
  - Options are runtime Stimulus values; page controls bind by `data-<name>-for`/`-option`; a `--copy` command copies the ERB helper call.
  - The configurator demo is Copy Config as `poetry_toast_trigger`, a 500 px frame and a Configuration card.
  - An engine that animates CSS strings mixes them by the animation library's own rules in a controller (`cult-ui-bg-animated-gradient`).
  - `cult-ui-bg-media` is the media box itself, its overlay drawn over the media (the original's `::before` sits under it and never shows).
- **cult-ui border-beam-* items** (npm `border-beam` 1.4.1, MIT, Jakub Antalik): copy `cult-ui-border-beam-button` and the "Border beam shape" in its notes.
  - The CSS is built from the package's own generated output, one rule set per size reading palette triplets.
  - Credit is an npm `sources:` entry with `LICENSE-border-beam`, pinned.
  - Each item carries its own copy under its prefix, with no registryDependencies.
  - Follow 1.4.1, not the older package the live page runs (its inner glow is stronger).
  - The generator scripts are in `script/port_tools/cult-ui/border_beam/`: `generate_141.rb`, then `build_css3.rb`, then `assemble.rb`.
- **cult-ui base-* items** (base-tooltip, base-select): shadcn's Base UI parts in the Maia theme.
  - Skip with no worker as "same UI as Poetry's tooltip/select in the Maia theme".
  - Items built on them (halo-select, apple-pro-display-xdr) compose Poetry's component directly and are not held.
- **Icons from a set the host may lack** (Tabler in apple-keyboard):
  - The build infers gems from helpers and classes only, so `library: :tabler` breaks a host without poetry-tabler.
  - Inline the glyphs and credit them as an npm `sources:` entry (`@tabler/icons` 3.49.0, the version poetry-tabler ships) with `LICENSE-tabler-icons`.
- **traps.md, translated strings**: a controller that swaps a button's text or name reads the words from the server
  (`t()` with defaults, carried as data attributes), never from literals in the JavaScript.


- **cult-ui SMIL in an inline SVG** (circuit-board): `animation: none` does not stop `<animate>` or `<animateMotion>`.
  Under `prefers-reduced-motion` (guarded by `:root:not([data-motion="full"])`) and `data-motion="reduce"`,
  a small controller calls `svg.pauseAnimations()` at a resting time, follows changes to either setting, and calls `unpauseAnimations()` when motion returns.
- **Unique ids in a block partial** (gradient ids in an inline SVG): blocks have no `poetry_instance_id`.
  Use `local_assigns[:id].presence || "<item>-#{SecureRandom.hex(4)}"`, which Poetry's registry accepts as an id mint,
  and say in the docs that `id:` gives stable ids.
- **App logic in a `-demo`** (color-picker's palette engine and lock toggles):
  - Leave out demo logic built on its own npm engine and name it in the notes.
  - A form "Reset" becomes a form reset with no JavaScript.
- **Demo state the behaviour needs** (choice-poll's submit and limit): this moves into the component as options (`submit:`, `max:`).
- **cult-ui code-block**: compose Poetry's CodeBlock, inside Poetry's Tabs when there are two or more blocks.
  - Restyle the tab bar by `data-slot` under the item's scope class.
  - Bring the visible Copy button through `actions` with `copy: false`.
  - Keep the rouge colouring the original lacks. `language: "text"` makes a block plain.
- **poetry-motion dock with a curve or lift** (apple-pro-display-xdr): the dock sets `--dock-scale` on each child.
  A smoothstep falloff, a lift or a z-raise is a scoped rule that reads it. The dock itself stays linear and flat.
- **A colour option drawn with hex alpha** (collab-avatar appends `18`, `3a` and `55` to a hex):
  - Carry the colour as one custom property on the root
    and mix it with `color-mix(in srgb, var(--x) N%, transparent)` at the matching percentage (9.4%, 22.7%, 33.3%).
  - Default it to a token, so any CSS colour works.
- **cult-ui buttons that link to a sponsor by default** (cosmic-button's anchor to its own site):
  port as a button by default and a link when `href:` is given, with `target:` and `rel:` passing through.
- **Photo avatars from a third-party avatar service** (collab-toolbar): use `<img>` with the name as alt, and initials when no URL is given. Never the service's URL as a default.
- **traps.md, part states**: a Poetry part's `states:` keys must be `data-*`. A `role` there breaks the host load, so set it as an attribute instead.


- **A cult-ui `-demo` that inlines another cult-ui item's code** (family-button's music player is direction-aware-tabs with its own radii and greys):
  - The demo composes that port through `demoDependencies`, setting the inliner's values through the port's options and documented custom properties.
  - Launch it after that port, in the same checkout.
- **Poetry's Tabs under a layout of the port's own** (cult-ui-direction-aware-tabs):
  - The Tabs root is drawn with `display: contents`, so the pill and every panel become items of the port's grid.
  - The panels share one cell, so a leaving panel and an entering one overlap with no absolute positioning.
  - The pill takes `rounded:` by `border-radius: inherit`.
  - A bubble drawn with `mix-blend-mode: difference` keeps the original's greys as `own-colors`, with custom properties a root class can set: theme tokens turn it into a black blob in light.
- **Poetry's drawer as a floating sheet with views** (cult-ui-family-drawer; the "Drawer restyles" rule already covers `content_class:`):
  - The required `with_title` holds the default view's title and its header is hidden.
  - The controller points `aria-labelledby` at the shown view's title.
  - Views are server-rendered, and `data-<item>-to` switches them.
- **A whole-card trigger that wraps controls** (expandable's div role=button around Poetry buttons):
  - Put a real `<button>` (aria-expanded, a name) behind the content and let the card delegate text clicks to it.
  - Inner controls act alone. Axe then passes with no control inside a control.
- **poetry-motion dock that grows widths, not scale** (cult-ui-dock; adds to the curve-or-lift rule):
  - A scoped `scale: 1` on the children and `width: calc(<rest> * var(--dock-scale, 1))` on the card push neighbours apart as the original does.
  - The widths matched the live page's.
- **Presence read from the runtime** (dynamic-island):
  - AnimatePresence around a child with no `key` plays no exit, and parts that remount on every change replay their entrance.
  - Sample the running page before porting an exit or a remount.
- **A duration/bounce spring**: `ruby script/port_tools/spring_from_duration.rb DURATION BOUNCE`
  prints the stiffness and damping as motion resolves them (0.34/0.22 is 722.4/41.93). Feed those to `script/spring_easing`.
- **An SVG filter applied with `filter: url(#id)`** (distorted-glass):
  - The id comes from `poetry_instance_id`, written into a nonce-carrying `<style>` block, with no `style=`.
  - Keep the original's `backdrop-filter: blur(0px)`: without it the displacement distorts only the layer itself, not what lies behind it.
- **cult-ui dither-image** (npm `dither-plugin` 1.1.1, MIT, Florian Kiem):
  - Credited as border-beam's is, under the item's prefix.
  - The black ground the screen blend needs is `own-colors`.
- **The page over the code when they differ** (dock):
  - The live page compiles none of the original's arbitrary shadows, and a layoutId crossfade leaves its dot at opacity 0.
  - Port what the page shows, or keep the code's intent and say so in the notes; this batch kept the code's.


- **cult-ui feature-* family** (sticky-section, poll, voting, carousel):
  - One component whose parts are slots or a list of hashes. The server renders the state it is given (active value, counts, voted, sort order, the current step).
  - A small controller handles only what changes, and dispatches `community--<name>:change`.
  - Copy the landed port of the same kind:
    - `cult-ui-feature-poll` copies `cult-ui-choice-poll` under its own prefix, because choice-poll cannot show results before a vote.
    - `cult-ui-feature-voting` sorts on the server and in the controller. Ties go by declared order (`data-position`), as a stable sort does.
    - `cult-ui-feature-sticky-section` keeps the original's highest-visible-ratio rule. It keeps recording ratios during a click's 800 ms hold.
    - `cult-ui-feature-carousel` renders every step with the rest `hidden`.
      - The controller waits on `getAnimations()` of the leaving parts before it shows the next step.
      - The whole-card trigger is a named button, with the words `aria-live` polite for a press and off for the timer.
- **cult-ui image shaders** (fluted-glass; adds to the shader rule):
  - A plain `<img>` of `src:` sits under the canvas. It shows before the texture loads, and without CORS or WebGL2.
  - The texture loads with `crossOrigin`.
  - A shader that reads no time gets no frame loop. It draws on load, on a resize and on an option change.
- **A modal panel placed at its trigger** (floating-panel):
  - A native `<dialog>` holds the blur layer and the panel, placed from the trigger's rect.
  - The dialog gives role, aria-modal, an inert page and Escape.
  - Focus returns to the trigger with the frame loop from "focus return after a transition".
  - Poetry's Dialog only centres and its Popover is not modal.
- **A fixed-size illustration in a framed demo** (fluid-ai-workloads at 400 by 200):
  give the SVG `max-w-full`, so on a phone it shrinks to its frame with its viewBox, rather than being clipped or widening the page.
- **A `<item>-demo-<variant>` sandbox** (dither-image-demo-upload): judge it by the `-demo` rule.
  - Upload, URL loaders, GIF presets and live sliders over a landed CSS-only item are demo app logic.
  - Skip it as the same UI when every option it tunes is already in the landed demo.
- **traps.md, probes**: proving that a timer does not advance (under reduced motion) is the one place a probe waits a fixed time. Wait a little past the interval, then check that nothing moved.


- **cult-ui gateway-* family** (endpoint, route, svg): copy `cult-ui-gateway-endpoint-illustration` and the "Gateway family shape" in its notes.
  - One component and one SVG, with no JavaScript and no probe, `max-w-full`, `role="img"` and a `label:`.
  - Options are `width: 264`, `height: 120`, `show_*:` toggles, then every colour prop of the original in snake_case.
  - Greys map to tokens (`--border`, `--muted-foreground`, `--foreground`, `--card`). The coloured lines are the original's (`own-colors`).
  - Every id comes from one memoized `poetry_instance_id`.
  - Icon bubbles are `renders_one` slots driven by a table.
    A default glyph that the original draws at absolute coordinates sits in a counter-translate group,
    so slot markup draws in the bubble's own 32 px box.
  - Dark follows the theme where the original keeps white bubbles. Route's `borderColor` is unused upstream, so it is left out.
- **Labels anchored to a globe's places** (cult-ui-globe over poetry-motion's globe kernel):
  - Compose `loadGlobe` as `magicui-globe` does.
    - Chips anchor to the kernel's `--cobe-<id>` and `--cobe-arc-<id>` names through a nonce-carrying per-instance `<style>` block, with no `style=`.
    - Ids are prefixed per instance, and chips are hidden where anchor positioning is missing.
  - Spin is time-based, in radians a second measured on the live page, not per frame.
- **A theme token read in a script** (globe's dark colours):
  - Paint the token into a 1x1 2D canvas and read it back with `getImageData`, which parses oklch.
  - A regex on `rgb(...)` fails on the default theme, which is why cult-ui's live globe falls back to grey.
  - Keep the code's intent and give the grey values in the notes ("The page over the code").
- **A shared-layout move between siblings** (gradient-button-group's well):
  - Each button holds its own well, shown by `aria-current` from the server.
  - The controller FLIPs it from where the old well is drawn (its offset plus any running translate) with WAAPI on `translate`,
    on a `linear()` spring from `script/spring_easing`. A click mid-slide then starts from the drawn well.
  - Under reduced motion it lands at once.
- **halo-* fields and bars** (adds to the halo rule):
  - halo-input puts Poetry's input or textarea in the item's frame with classes that drop its chrome
    (`border-0 bg-transparent shadow-none px-0 py-0 h-auto rounded-none`, the ring and the aria-invalid ring off, under `dark:` too).
    - The frame draws the border, the focus-within ring and the invalid look.
    - `class:` goes to the frame and the other keywords go to the field.
  - halo-progress puts Poetry's progress in the pill frame.
    It restyles `progress-track` and `progress-indicator` by data-slot in unlayered item css, transitions the fill's width on a `linear()` spring,
    and replaces Poetry's indeterminate pulse with the original's strip.
  - halo-search copies `cult-ui-prompt-composer`, with the deletion timing ported line for line.
  - halo-notification renders every message on the server (`with_message`), and the page drives it with `--next`, `--show`, `--hide` and `--slide` commands.
  - The x0.82 reduced-motion dimming goes only where the original has it. halo-search's original has none.
- **traps.md, part states** (adds to it): `aria-current` breaks the host load like `role`.
  - Once the pilot host's copy fails to load, `--refresh` cannot rebuild it, because `build_registry` reads the host.
  - Reinstall it once with `bin/rails g poetry:add --force` from the corrected item JSON, then prove again.


- **cult-ui hero-* family** (heatmap, liquid-metal, dithering, color-panel): copy `cult-ui-hero-heatmap` and the "Hero family shape" in its notes. Change only the parts it marks "Per shader".
  - It uses Poetry's button and badges, with brand logos drawn inline by `logo:` (`:nextjs`, `:ai_sdk`) in `tech_stack:`.
    - The badge's `gap-0` keeps "Next.jsv16" as the original draws it.
    - The CTA's default link is the original's sample content.
  - It has one controller instance per visual. Only the visual the breakpoint shows takes a WebGL context, and it pauses off screen, in a hidden tab and under reduced motion.
  - The settings merge as defaults, then root, then per visual.
    - Root-level shader options exist only where the original has them (heatmap, liquid-metal).
    - Dithering and color-panel take only `desktop_shader:` and `mobile_shader:`.
  - The 1280x720 box shrinks to the pill's width.
    A shader that reads `gl_FragCoord` (dithering) has its canvas sized to the box from the controller through `element.style`, and restored after a morph.
  - Image heroes run the preparation once per address and cache it. Heroes with no image set `data-drawn` on their first draw.
  - `isolate` on the root keeps the code's intent, so the phone visual draws behind the copy. The docs page hides it under its panel.
  - Pixel faces (dithering) are never bundled. The docs tell the host to define `--font-pixel-circle` and `--font-pixel-square`.
- **halo-* over Poetry's form parts** (adds to the halo rule):
  - **halo-select:** Poetry's select with `align_item_with_trigger: true`.
    - Its chrome is dropped by `trigger_class:` and its list styled through `content_class:`.
    - CSS does the crossfades, and a controller on `poetry:select:change` only flashes and spells the label.
  - **halo-toast:** the halo card as the content of Poetry's toast, with the toast's chrome dropped by `class:`.
    - The words sit in the toast's own title and description, hidden by one scoped `:has()` rule.
    - The glyph lines are aria-hidden. There is no controller, because delivery is Poetry's toaster.
  - **halo-segmented:** Poetry's single toggle group with a measured thumb.
    - The pressed item's `::before` shows the thumb's look until `data-placed`, and the first placement has no transition.
    - A re-press is pressed again through the group's `setValue`.
  - **halo-switch:** Poetry's switch restyled by data-slot in unlayered item css, CSS only, with the thumb on a `linear()` spring. The `::after` insets give a 44 px hit area.
  - **halo-tabs:** Poetry's tabs inside a `relative isolate` root.
    - `:underline` sits over `:line`, with Poetry's `::after` line off.
    - `:pill` sits over `:default`, with the capsule drawn on the list's own `::before` at z -1.
    - One aria-hidden indicator follows the tabs.
      It is placed from `--<prefix>-left`, `-top`, `-width` and `-height`,
      which a controller writes on connect, on `poetry:tabs:change`, on a ResizeObserver and on a morph.
    - Until `data-placed`, the chosen trigger's `::before` and `::after` draw the indicator's look.
    - It uses the same measure-and-place recipe as halo-segmented.
- **Sample text in demos keeps the original's characters.** An em dash in a `-demo` heading stays an em dash.
- **cult-ui halo-toggle-group** is halo-segmented's source line for line. Skip it with no worker as "same UI as cult-ui-halo-segmented".
- **Plural docs and demo names:** hero-color-panel's page is `hero-color-panels`,
  and its demo source is `hero-color-panels-demo.json`, which items.json does not list under the item.
  Look for the plural before calling a demo missing.


- **cult-ui illustration-* family** (graph, fluid-rendering, cursor, comment-bubble, card-grid, globe-vercel): not one shape.
  - SVG members copy `cult-ui-illustration-graph` and the "Illustration family shape" in its notes. That shape extends the gateway shape:
    - options in the order width, height, label, colours, words, data, then `show_*`;
    - words drawn in SVG text are options (`labels:`, `x_axis_labels:`), and the text drops `font-family` for the root's `font-sans` (style `base "block max-w-full font-sans"`);
    - filter, mask and gradient ids come from one memoized `poetry_instance_id`, `maskType` becomes the `mask-type` attribute, and nothing is set through `style=`;
    - the demo is `flex w-full min-w-0 items-center justify-center p-6` round the `-demo`'s frame, and passes `class: "h-auto"` to the helper.
  - HTML members:
    - **cursor:** one cursor per helper, its colour one custom property on the root (as collab-avatar), a CSS delayed reveal with no timer,
      and a time-based float paused off screen, in a hidden tab and under reduced motion.
    - **comment-bubble:** collab-toolbar's device glyphs, `<code>` in the body taking the chip look from one scoped rule, and a `cursor` slot.
  - card-grid composes the three gateway ports through their helpers and names them under `registryDependencies:`.
  - globe-vercel is its own: an SVG computed on the server with SMIL.
- **A demo laid out by a seeded random:** replay the seed once in a script, check the result against the live page, and write it as a data list in the demo. Do not port the random.
- **SMIL accent and replay** (globe-vercel, adds to the SMIL rule):
  - An accent the demo changes at runtime is the `color` presentation attribute on one group, with stops and strokes in `currentColor`. That needs no `style=`, and a controller changes one attribute.
  - Replay is `svg.setCurrentTime(0)`, not a remount.
  - The reduced-motion still moment is read from the animations' own `dur`.
- **A video that plays on hover:**
  - Its demo passes `muted: true`, because Chrome refuses unmuted `play()` before a click.
  - A domain-restricted Vimeo video answers 401 off its site, and Vimeo's iframe logs console errors that fail `loads`. The demo plays a public-domain file instead.
  - Vimeo works through its player iframe and postMessage commands, with no SDK script.
- **Reduced motion removes the transition, not the rest layout.** A demo frame that grows on hover still rests at the original's size, and grows at once.
- **The CSS build drops `translate` from a rule that also sets `transform`.** Carry the extra offset on another property (hover-video-player puts its 4 px on `bottom`).
- **Springs with no bounce:** `script/port_tools/spring_from_duration.rb` returns NaN at bounce 0.
  Use the critically damped branch instead (`script/port_tools/spring_critical.rb`): 0.3 s gives 947/61.6 (301 ms), and 0.42 s gives 483/44 (421 ms).
- **cult-ui hero-* family:** hero-static-radial-gradient joins with color-panel's shape.
  Its probe wraps `drawArrays` in a counter to prove that nothing draws while idle (also under `data-motion="full"`) and that a resize draws once.
- **A dialog on desktop and a drawer on a phone** (intro-disclosure):
  - Render both. The controller picks one by `matchMedia` each time it opens, and `force_variant:` pins one.
  - `command="--open"` opens it from any button.
  - Events from two instances reach only the nearest toast trigger, so one window-level trigger serves both.


- **cult-ui metal-button (npm metal-fx):**
  - Credit the registry's install, 2.0.11, as an npm `sources:` entry with `LICENSE-metal-fx` (its NOTICE, then MIT), plus Paper's notice.
    The live page runs ^1.0.4, so judge the ring against 2.0.11's dist and the layout against the page.
  - Rendering: one WebGL2 context for the page (a detached canvas). It draws each preset and scheme in use once a frame and copies the result into a 2D canvas per button, with one frame loop.
  - The layers sit inside Poetry's button, under its label: the button is `isolate` with negative z-index layers,
    and `[&>[data-slot=label]]:rounded-[inherit]` passes the radius through the `display: contents` label span.
  - `theme: :auto` follows Poetry's `.dark` class. Keep the focus ring, which the package's normalize clears.
  - Page controls are `data-cult-ui-metal-button-for` with `-preset` or `-pause`, and their words come from the server.
  - Copy `cult-ui-metal-button` for any later metal-fx item (text, badge).
- **cult-ui marketing-* family** (hero-analytics, feature-code): `registry:block` partials shaped on `cult-ui-circuit-board`, with sample lists at the partial's top and ids from the block recipe.
  - Hover is a small controller that sets CSS custom properties, with keyboard steps added.
  - A light-only original's greys become tokens.
  - A key named `icon:` in sample data is read as a Lucide name by `check`: call it `glyph:`.
- **A floating, always-visible copy button in a code surface with no header** (marketing-feature-code):
  - Keep CodeBlock's own copy (`copy: true`, no title).
  - Its scoped css shows the button at all times at the original's place and size, since Poetry shows it only on hover.
  - `actions` with `copy: false` stays the rule when there is a header bar.
- **A scroll the original advances every frame and every interval** (lightboard):
  - Port it time-based at the 60 Hz rate, `60 + min(60, 1000 / interval)` columns a second.
  - The extra steps cap at one a frame, because the original checks its interval once a frame.
- **Page buttons that drive several instances** (lightboard): `commandfor` names one element, so use `data-<name>-for="id1 id2"` with `-command`.
  The first board named owns the step and writes it to the rest.
- **Autoplay and loop over Poetry's Carousel** (loading-carousel):
  - Pass `show_controls: false` and draw previous/next as Poetry Buttons over the slide.
  - A controller glides `scrollLeft` with snapping held off during the glide.
  - The current bar's WAAPI fill is the timer, so the fill and the change never disagree.
  - The current index is read from the scroll position, so swipes and arrow keys update the bars.
  - The wrap glides back to the first slide.
- **An original that shuffles at random on mount** (logo-carousel): deal the items in their listed order, round robin, so every load is the same. Unlike a seeded random, there is no seed to replay.
- **A device mockup that is a bitmap** (mac-screen): the frame picture and the screen content are both image options (`frame_src:`, `src:`), because images are never bundled.
  - The screen box's inline percentages become arbitrary-value classes.
  - Use trait `device-frame`.
  - The docs say the frame is the host's own asset.
  - Only the apple-* originals drawn in CSS are CSS.
- **cult-ui minimal-card, a card restyle:** copy intentui-card.
  - Undo Poetry's card border, `py-6` and `gap-6`, and the header's `px-6`.
  - Image rings are `::before`/`::after` on `card-media`, and a white ring is `--background`.
  - Dark rules key on `:is(.dark *, .dark)`.
- **A value the code sets that the page's animation overrides**
  (kanban-board's done card at opacity 0.5, shown at 1 because the entrance animates opacity to 1): follow the code.
  Say so in the notes, and name the one css rule that gives the page's look.
- **Kanban:** Poetry has no kanban.
  - The board is its own named scroll region, with columns at least 150 px.
  - Every card is a tab stop. ArrowLeft/ArrowRight move it between columns and announce the move in a polite live region.
  - A `move` event carries the card and both column ids.


- **cult-ui neumorph-* family:** copy `cult-ui-neumorph-button` and the "Neumorph family shape" in its notes.
  - A button is Poetry's button as the root (`root_attributes.except("data-component")` with `identity:`).
  - Colours are per-intent custom properties in `@layer base`, keyed `[data-slot="<item>"][data-intent="..."]`
    (`--<item>-bg`, `-fg`, `-border`, `-edge`, `-glow`, with `-hover`, `-active` and `-disabled` where the item changes them).
  - Shadows are composed from those properties into one property applied with `shadow-(--<item>-shadow)`.
  - They are `own-colors`, the same in both schemes, with Tailwind palette colours as oklch.
  - An eyebrow is its own `div`, not Poetry's badge, whose size, type and border it would only undo.
- **cult-ui organic-* family:** copy `cult-ui-organic-card` and the "Organic family shape" in its notes.
  - The surface is one property `--<item>-surface` on the root. Its default is in the item css, and the component writes `style=` only for another colour.
  - The body is `bg-(--<item>-surface)` and every SVG path is `fill-(--<item>-surface)` (a class, so the property resolves).
  - The band is an inline SVG (`viewBox="0 0 670 111"`, `preserveAspectRatio="none"`, aria-hidden).
    - Its hover is a CSS `d: path(...)` transition in the item css, on `:hover` with `:focus-visible` (organic-card) or `:focus` (organic-card-small).
    - A bounce-0 spring becomes `linear()`.
  - A demo surface the original fixes under token text is `light-dark(#f0eee9, var(--card))`, so dark text stays readable. A light-only original keeps its stone colours in both schemes.
  - organic-button carries surface and label as two properties per `variant_color:`, with the caps' paths verbatim.
- **cult-ui pixel-heading-* family:** copy `cult-ui-pixel-heading-character` and the "Pixel heading family shape" in its notes.
  - Faces are `data-face` (`square`, `grid`, `circle`, `triangle`, `line`, plus `sans` and `mono` for isolated units). Item css maps each to `var(--font-pixel-<face>)`, never `font-pixel-*` utilities.
  - The demo loads Geist Pixel in a nonce-carrying `tag.style`:
    `@font-face` from `cdn.jsdelivr.net/npm/geist@1.10.0/dist/fonts/geist-pixel/GeistPixel-<Face>.woff2` (OFL-1.1, CORS open).
    - The five properties are set on the demo root's id with the original's mono fallbacks.
    - The docs tell a host to define them, as hero-dithering's do.
  - Leaving freezes the faces where the run stopped, as the original's page does.
  - The timer holds still under reduced motion, off screen and in a hidden tab, and key steps still work.
  - The configurator binds as the bg family's. Mode and font buttons are commands that wear `aria-pressed`, and `heading_level:` swaps the element at runtime.
- **A filter list the browser rejects** (organic-card-small: a `drop-shadow` with a fourth length): the page draws nothing (computed `filter: none`).
  Read the computed value, port no shadow and say so.
- **Poetry's dialog holding a whole flow** (onboarding; family-drawer's rule for the dialog):
  - The required `with_title` header is hidden by `dialog:has([data-slot="<item>"]) > [data-slot="dialog-header"] { display: none }`.
  - The controller points `aria-labelledby` at the shown step's title.
- **A React-node prop beside text** (organic-button's `icon`): the node is a `renders_one` slot that replaces the default glyph, and `label:` or the block is the text, as in Poetry's button.
- **Configurator presets** (mock-browser-window's Quick Presets): one `--configure` command whose value is a query string (`variant=safari&header_style=minimal`).
  - The controller sets each option and moves the bound controls:
    a select by its value, a field by its value, a switch by `click()` (Poetry's switch has no value a script can set).
  - Every look is a data attribute on the root, so the item renders right with no JavaScript.
- **A demo link to a page the pilot lacks** (organic-card's `/north`): Turbo prefetches it on hover and the 404 fails the probe.
  The probe first adds `<meta name="turbo-prefetch" content="false">`, or the demo links point at its own id (organic-button).
- **An auto width that springs** (morph-surface's `collapsed_width: "auto"`):
  - `interpolate-size: allow-keywords` on the root lets a CSS `linear()` transition run between auto and a fixed width.
  - A speed option divides the stiffness.
  - The controller works out the spring and writes the custom properties with `style.setProperty`, which a CSP allows.
- **`mask-b-from-50%`** compiles in the pilot host (Tailwind 4.3.3): keep it a class.


- **The plan's order misses `-demo` dependencies** (shift-card): the plan reads only an item's own registryDependencies.
  At triage, read the `-demo` source's imports too;
  a cult-ui component imported there that is not landed or in the batch is a `hold - needs <item>`.
- **A `tag:` option is the root element itself** (pixel-paragraph-words):
  never wrap it in a div, because a `span` must sit inline in a host's sentence and a div inside a host's `<p>` closes it.
  To change the element at runtime:
  - build the new element, copy every attribute onto it and move the child nodes into it;
  - call `this.element.replaceWith(next)`. Stimulus connects a fresh controller on the new element, and that controller reads the same values.
- **A popover that opens above its trigger** (prompt-library): Poetry's popover flips just as the original's does, so the demo keeps the original's wrapper.
  Give the probe room with `document.body.style.paddingTop`, never with padding in the demo, which shows as a blank band in the registry screenshot.
- **A YouTube embed in a demo** (side-panel): from the pilot's 127.0.0.1 address, headless Chrome shows "This video is unavailable".
  The same `youtube-nocookie.com/embed/...` iframe plays from a public origin, and loads, saved and the probe pass, so keep it.
- **A fixed-width card centred in a grid** (security-checkpoint's 300 px card in a `place-items-center` root):
  - At a phone's width the auto track takes the card's width, and the card is cut off on the right.
  - Put `grid-cols-[minmax(0,1fr)]` on the root so the card's `max-w-full` holds.
- **A surface that stays light in the dark scheme** (shadow-card's white card on the demo's peach panel):
  - There is no light-scheme scope class to pin tokens to, so write the original's white and greys as hex in the demo.
  - Tokens would turn the card dark on a panel that stays peach.


- **cult-ui svg-* family** (svg-shapes, svg-shapes-animated, svg-bands, and squiggle-arrow by the same idiom): copy `cult-ui-svg-shapes`.
  - One helper. The drawing is chosen by styles (`shape:` and `flip:`, or `variant:` and `direction:`).
  - A Ruby table in `shapes.rb`, `{ name => { title:, view_box:, extra:, draw: [[tag, attributes], ...] } }`,
    generated from the original's file with the paths verbatim. Computed shapes are Ruby builders, checked against the original's output.
  - The original's class sets are kept. Each sibling carries its own table, with no registryDependencies.
  - `role="img"`, with the `<title>` id from `poetry_instance_id`.
  - An SVG with width and height attributes takes `max-w-full` without `h-auto`. `h-auto` re-derives the height from the viewBox and draws larger than the original's letterboxed box.
  - Strokes in viewBox units read as hairlines, as on the page.
- **A stroke draw on entering view** (svg-shapes-animated):
  - Elements wear `pathLength="1"`, and the dash goes from `0 1` to `1 1` (0.72 s, `cubic-bezier(0.22,1,0.36,1)`, 9 ms apart).
  - The server renders the shapes drawn. The controller arms them and draws them once 25% is in view, with one observer per SVG.
  - Many instances replay through one document-level attribute.
- **A long unbroken label in a tile** (svg-bands' `path: zigzag_sawtooth_band_path(10)`): `wrap-anywhere`, not `break-words`.
  `break-words` does not lower the label's min-content width, so a flex or grid tile overflows.
- **`hsl(var(--token))` in cult-ui code** (stripe-bg-guides' glow): it is invalid over oklch tokens. It computes to nothing, on cult-ui.com too.
  Write `var(--token)`, and keep the effect visible as the code means it.
- **Per-letter text entrances** (text-animate):
  - The server renders the heading finished, in `data-state="playing"`, with the text once in an sr-only span and the letters aria-hidden.
  - The controller writes `--i` and `--w` with `style.setProperty`, and the css delays each letter by `calc()`. Springs are `linear()` from spring_easing.
  - Replay sets `data-state` to idle, forces a reflow, and sets it back.
- **cult-ui illustration-* family, tab-like switchers** (tabs-illustration-vercel):
  - When each description sits between the buttons, use plain buttons with `aria-expanded` and `aria-controls`, not Poetry's Tabs,
    because a tablist holds only tabs.
  - An auto-advance drains a bar on a CSS keyframe whose `animationend` advances the feature, so the bar and the switch cannot drift.
- **Tailwind classes carried in an original's data** (terminal-animation's line colours): a host's Tailwind build never sees them.
  - Take CSS colours, write them into a nonce-carrying `<style>` block scoped to the instance, and raise on a class.
  - A real `tablist` of tab buttons is Poetry's Tabs, restyled by data-slot.


- **cult-ui texture-* family** (texture-button, texture-card): copy `cult-ui-texture-button` and the "Texture family shape" in its notes.
  - A card that holds the buttons composes the port through `demoDependencies`.
  - Give every inline SVG in a button a size class (`size-[1em]` for `width="1em"` logos, `size-5` for the card's),
    and turn a `div` inside a button into a `span`.
  - texture-overlay is not in this family: it copies `cult-ui-bg-image-texture`.
- **cult-ui.com shots in light**: the site keeps its dark theme whatever scheme is emulated, because the theme is stored.
  - Set `localStorage.theme = "light"` and reload
    (`bundle exec ruby script/port_tools/cult-ui/look.rb ITEM --width=390`; `--dark` for the site's default).
  - Its dark shot is the plain default.
- **A cult-ui demo card with `mx-auto max-w-*` and no width** (typewriter's message card):
  - The docs preview centres it in a flex row, so it is as wide as its content (320 px from `md:min-w-80`, 212 on a phone).
  - In the port, give the demo root `flex w-full min-w-0 justify-center`, or the card fills its max width.
- **The site's `shadow-inner-shadow`** (in cult-ui demos, not in any registry item): it computes to
  `0 1px 0 0 rgb(0 0 0/0.02) inset, 0 0 0 1px rgb(0 0 0/0.02) inset, 0 0 0 1px rgb(255 255 255/0.25)`,
  a 1 px white ring that shows on a dark page. Write it as that arbitrary shadow.
- **cult-ui's indigo**: cult-ui.com redefines Tailwind's indigo scale at hue 264, so an `indigo-*` the page shows is not Tailwind's default. Use the page's value (texture-button's accent).
- **cult-ui vote-tally**: skip with no worker as "same UI as cult-ui-feature-voting" (the same primitive renamed).
  Its demo's compact example is a layout the landed port lacks (see "Fixes for landed ports" in batch 14).
- **shadcn's Label in a cult-ui demo** (texture-card): it is inline there and sits in its parent's 24 px line; Poetry's label is a 14 px box.
  Pass `class: "inline"` to keep the form's rows; without it the card came out 40 px shorter.
- **A picsum.photos demo** (three-d-carousel): the photos are random on every load, as on the page. The saved step passes, since the text holds, but `screenshot.webp` changes from run to run.
- **Poetry's ScrollArea with no visible bar** (toolbar-expandable): it cannot hide its scrollbar or hand over its viewport.
  Scope `scrollbar-width: none` to the port's root and find the viewport by `data-slot`. Gap.


- **cult-ui wizard-expandable** (toolbar-expandable plus a wizard): copy `cult-ui-wizard-expandable` for a stepped form.
  - A validation callback the original takes from its demo (`canNavigateToStep`, `onNavigateBlocked`) becomes the step's own fields' constraint validation:
    `required`, `type`, `pattern`, and `aria-required` for a select.
  - A rule with no attribute (at least three words) is a data attribute that the controller turns into `setCustomValidity`, with words from the server.
  - Moves dispatch a cancelable `:navigate`. A refused move dispatches `:blocked` and focuses the first invalid field.
  - A summary step fills from a generic echo binding (`-echo="<field id>"`), with no demo JavaScript.
- **An icon inside shadcn's Button with `h-*`/`w-*` classes** (youtube-video-player's play icon, `h-6 w-6 md:h-8 md:w-8`):
  - The button's `[&_svg:not([class*='size-'])]:size-4` beats them, so the original renders 16 px. Port `size-4`.
  - Poetry's button puts the same rule in the theme layer, where utilities win,
    so carrying the `h-*`/`w-*` classes over draws the icon larger than the page does.
- **An expand-to-overlay holding an iframe** (youtube-video-player): an iframe reloads when it moves in the DOM. Copy `cult-ui-youtube-video-player`:
  - lift the same card into the top layer with `popover="manual"`, holding its place in the page with its measured height;
  - glide the box with WAAPI;
  - the backdrop is a second manual popover named from `t()`;
  - focus goes to Minimize, then back to Maximize;
  - the probe counts the iframe's `load` events.
- **A demo grid on viewport breakpoints** (`md:grid-cols-2 lg:grid-cols-3`):
  - In the pilot's 624 px frame at 1280 it gives 176 px cards that clip their content.
  - Count columns by the demo's own width with `@container` and `@lg:`/`@3xl:` variants, which gives three across at 800 px as on the page.
- **Sampling cult-ui.com at a phone width**: Ferrum's `window_size: [390, ...]` opens a 500 px page.
  - Use `page.resize(width: 390, height: ...)` instead.
  - The docs page's Preview/Code switcher is a `tablist`, so scope `[role=tab]` and `[role=tabpanel]` queries to the item.
- **A per-layout look in a port's Style** (feature-voting `:compact`): Poetry's Style does not merge conflicting classes.
  Keep borders and radii in per-layout elements,
  and give the root's gap per layout as `data-[layout=compact]:gap-1` beside the base `gap-2`, keyed on the root's `data-layout`.

## Shadcn primitives and free blocks (@creative-tim)

Settled by n10-creative-tim-00 against the originals' own view pages
(`https://www.creative-tim.com/ui/view/<item>`, light by default; the
docs pages default to dark under a sticky header).

- **Its look is Poetry's default theme.** The `ui` items are a mid-2025
  copy of the stock new-york-v4 primitives, and the tokens on the
  library's pages are Poetry's (stock neutral, `--radius: .625rem`). No
  token map is needed: every colour class is already a token. `bg-surface`
  belongs to the docs frame (`meta.container`), never to an item.
- **A ui primitive is a twin of Poetry's component only when Poetry's look is the original's.**
  Compare with stock (twin diff) AND with Poetry's own Style dictionary and `themes/default.css` rules:
  Poetry's default theme departs from new-york-v4 in places, so a primitive that is stock line for line can still differ.
  Met so far, each ported as a one-rule (or, for the drawer, one-stylesheet) restyle scoped `.creative-tim-<item>` and titled "Creative Tim <Component>":
  - progress: track `h-2 bg-primary/20` (Poetry `h-1.5 bg-muted`);
  - badge: destructive solid `bg-destructive text-white dark:bg-destructive/60` (Poetry a 10% tint);
  - drawer: backdrop `bg-black/50` unblurred, `bg-background`, `rounded-t-lg` bottom panels, square side panels, an 8 px handle on every bottom panel,
    `p-4` header and footer, semibold title (Poetry: black/10 with blur, xl corners, 6 px handle on request, medium title);
  - and two older-stock lines: slider thumb `bg-background` (dark-filled in dark; Poetry `bg-white`), tabs trigger `text-foreground` in light (Poetry `text-foreground/60`).
- **Too faint to port** (name the line, skip):
  - card and alert-dialog header gap 2 for Poetry's 1.5;
  - alert destructive description 90%;
  - dialog close a bare X at 70% for Poetry's ghost icon-sm;
  - breadcrumb ellipsis box size-9 for 5 (no ellipsis on the original's page);
  - context-menu sub-trigger chevron foreground for muted;
  - avatar fallback colour and Poetry's hairline `after:border`.
  - Tools: `script/port_tools/twin_diff.rb` (against stock) and
    `script/port_tools/poetry_diff.rb` (against Poetry's theme).
- **Shapes.**
  - `components/examples/*` (card-ecommerce, card-blog, card-plain, ...):
    fixed content with no props, so a block with its sample data in a
    hash at the top of the partial.
  - `registry:block` (contact-sections, footers, ...): a block partial,
    sample arrays at its top; forms through `Poetry::Ui::FormBuilder`
    posting to a route the host adapts, links to routes, never `#`.
- **Composed, not written:** Poetry's card, badge, button, fields,
  checkbox, label, link and `poetry_icon` (the lucide names), as they
  are. `registryDependencies` stays empty while the primitives are
  twins. Written: the section layout. The original's `container` is the
  docs site's own (1400 px, `px-4`, `lg:px-8`): write it out as
  `mx-auto w-full max-w-350 px-4 lg:px-8`.
- **Poetry's card in the library's arrangements.**
  - Padding all round (`p-6 lg:p-12`) with an h3 and a form as the
    card's children: `class: "p-6 lg:p-12"`,
    `content_class: "flex flex-col gap-6 px-0"`, which keeps the gap the
    two children had.
  - A picture heading the card at full width: the body cell with
    `content_class: "relative order-first px-0"`, and what the original
    had as CardContent moves into the footer
    (`with_footer(class: "flex-col items-stretch gap-[inherit]")`).
- **Colours in content.** Yellow and amber stars and warm placeholders
  take `warning`. The library's amber-400 is exactly the dark scheme's
  `--warning` (the light one is amber-700), so a bright amber in the
  light scheme puts `dark` on that element alone: stars
  `dark fill-warning text-warning`; a warm picture well is `bg-warning`
  under a `dark` overlay `from-warning to-transparent`. Never `dark` on a
  row that also holds muted text.
- **Motion:** none in these items; transitions are Poetry's components'.
- **Traps met.**
  - A label whose className adds `text-sm` lost `leading-none` in the
    original's class merge (20 px lines); Poetry's theme rule keeps it,
    so add `leading-5`.
  - The original's fit-content card (`mx-auto` in a grid track) is
    narrower or wider with the host's font: compare offsets, not widths.
  - At 390 the pilot host's demo frame adds 24 px a side; the original's
    view page has 16 px.
- A block's item.yml takes:
  - `type: registry:block`;
  - a real title (the partial's `poetry:block` title, never the registry's "Checkout 01");
  - and a description and docs naming the posted field names and what the host points where.
- Poetry's card `with_title` and `with_description` (and the dialog's title) drop a `class:` silently: a title's own size or clamp goes on a span inside the slot.
- Brand marks (Twitter, YouTube, Instagram, GitHub, LinkedIn) are not in Poetry's lucide set:
  draw them as inline SVGs from lucide-static 0.469 exactly as lucide does, never a stand-in icon.
- A link the original leaves `#` points at the profile creative-tim.com itself links, or a route.
- A delete action is the record's URL with `data: { turbo_method: :delete }`, never a GET link to `/delete`.
- The form builder's `label:` accepts HTML, so a label holding a link needs no hand-built label; click it in a probe through `js("...click()")`, since a pointer click can land on the link.
- The view pages render dark under the headless shooter: compare structure and spacing there, colours against the port's own dark screenshot.
- The dialog's `with_footer` drops `class:` too (add it to the card and dialog title line). A gap above the footer goes on the form or content above it as padding.
- Keep Poetry's card rhythm (`gap-6 py-6`, headers and content `px-6`) wherever the original's Card keeps its own.
  - Zero it with `py-0 gap-0` only when the original zeroes it, as with a picture flush at the top.
  - Never zero it and pad each child instead, because the 24 px under a bordered header and at the card's bottom are lost.
- An avatar row (avatar, name, tick, handle) never goes inside `with_title`, whose heading would read the whole row.
  - It opens the content cell as a `flex items-center gap-4` row, with the name and handle as paragraphs.
  - An icon that lucide ships (badge-check) goes through `poetry_icon` with a `label:`; only brand marks are inline SVGs.
- Colour swatches that are product data (`bg-black`, `bg-white`, `bg-gray-200`) give the item the `own-colors` trait.
- The card's media slot adds `mb-2`, so an avatar or picture there that sits tight on the title takes `-mb-2`.
- When cards are nested, the outer card's title is `title_tag: :h2` so the inner h3 titles do not skip a level.
- An icon inside the original's Badge renders at 12 px whatever its own `h-4 w-4`, because the badge's `[&>svg]:size-3` wins. Give `poetry_icon` `size-3` there.
- Under "A ui primitive is a twin ... Met so far", add: toggle-group:
  - always joined (the original has no `spacing`; docs and demo pass `spacing: 0`);
  - each segment at the toggle's own padding per size (Poetry pads `px-3` at `spacing: 0`);
  - equal `flex-1 shrink-0 min-w-0` segments
    (the item's `min-w-0` drops the toggle's `min-w-9` in the original's class merge, so a default icon segment is 33 px, not 36);
  - and the outline group's `shadow-xs`.
- Under "Too faint to port", add:
  - the sidebar trigger `size-7` (28 px) for Poetry's icon-sm (32 px);
  - a sub-button icon tinted sidebar-accent-foreground;
  - and the floating panel's border drawn as a ring.
  - The original's outline menu button wraps its oklch tokens in `hsl()`, an invalid value, so it draws no ring:
    the original's own defect, not a line to port.
- A block whose content is taller than the saved step's windows drops the original's `min-h-screen`,
  because a window-tall root inside the padded frame grows every report until it hits the cap.
  - Its docs must not say the block fills the window.
- toggle and toggle-group have no page (docs 404, view 500): judge them on their lines.
- **Copy:** a block with a form: `creative-tim-contact-sections-01`. A
  card example: `creative-tim-card-ecommerce`.

## A design system ported from its package (@astryx)

- **The original is the package, not the registry item.** Each registry item re-exports one line.
  - Read the code in `meta/astryx` at v0.7.22: `packages/core/src/<Component>/` and the item's `package_source`.
  - Shared state styles are in `utils/interactionOverlay.stylex.ts` and `utils/focusOutline.stylex.ts`; tokens are in `theme/tokens.stylex.ts`.
  - Styles are StyleX beside the markup.
  - Name the package path at v0.7.22 in the item's docs or its CSS comment, and list the files read in the notes.
- **Shapes:**
  - Where Poetry ships the component, the item is a restyle: `type: registry:style`, no `files/`, `restyles: <component>`, its `css` scoped to `.astryx-<item>`.
  - Where Poetry has none, the item is a component.
  - `astryx-component-theme` is the one wrapper: an example or template that wraps `<Theme theme={...}>` composes `astryx_component_theme(tokens: {...})`.
  - `example-*` and `showcase-*` items are demo material, never ports.
  - `template-*` items become blocks over the landed ports.
  - A hook is carried inside the port that needs it.
- **Token map.** It lives in code as `TOKEN_MAP` in astryx-component-theme.

  | In the original | In the port |
  |---|---|
  | `--color-accent` | `--primary` (fills) and `--ring` (focus ring); `--color-on-accent` is `--primary-foreground` |
  | `--color-neutral` (secondary fill) | `--secondary`; its text is `--secondary-foreground` |
  | `--color-text-primary`, `-icon-primary` | `--foreground` (and `--card-`, `--popover-`, `--secondary-foreground` in a theme) |
  | `--color-text-secondary`, `-icon-secondary` | `--muted-foreground` |
  | `--color-background-body` and `-surface`; `-card`; `-popover`; `-muted` | `--background`; `--card`; `--popover`; `--muted` |
  | `--color-border`; `--color-border-control` | `--border`; `--input` |
  | `--color-error` with `--color-on-error` | `--destructive` with `var(--background)` on it: white in light, near-black on the light red in dark (6.8:1), as the original's pair |
  | `--color-success`, `-warning`, `-info` | `--success`, `--warning`, `--info` (a theme also writes their `-strong` text companions) |
  | `--color-overlay-hover`, `-pressed` | A `background-image` gradient layer of `color-mix(in oklab, var(--foreground) 5%/10%, transparent)` over the fill |
  | `--radius-element`, `-container`, `-inner` (8, 12, 4 px) | `var(--radius-md)`, `var(--radius-xl)`, `var(--radius-sm)`; `--radius-full` stays 9999px |
  | `--spacing-N`; `--size-element-sm/md/lg` | `calc(var(--spacing) * N)`; `calc(var(--spacing) * 7/8/9)` |
  | label 14/20 medium; body 14/20; large 17/24 semibold; supporting 12/20 | `text-sm font-medium`; `text-sm`; `1.0625rem/1.5rem` 600 (kept, Poetry has no step); `text-xs/5` |
  | focus ring 2px accent at 3px | `outline: 2px solid var(--ring); outline-offset: 3px` on `:focus-visible`, replacing Poetry's ring shadow; a destructive control's ring is `var(--destructive)` |

  The font is the host's.
- **The cascade.** Put a restyle's look in `@layer base`, as `astryx-component-button` does.
  - It beats Poetry's `cn-*` theme rules on specificity,
    and a host's utilities on the element (`w-full`, `shadow-md` for the original's elevation, a height) still win.
  - Rules that must beat the composed component's own utility classes (`transition-all`, `outline-none`, `disabled:opacity-50`) go outside the layer.
  - A composed Button used as another component's trigger is reset wholesale outside the layer,
    naming every property it replaces (`astryx-component-collapsible`).
    - That list includes three themes' traps: eight themes paint `aria-expanded:bg-muted` on a ghost button and nudge a pressed one `translate-y-px`,
      and sera uppercases buttons.
- **Motion.** CSS transitions only: `--duration-fast` 175ms on `cubic-bezier(0.24, 1, 0.4, 1)`, and 0s under reduced motion.
  - A press is `:active` with the 10% overlay, and a `scale(0.98)` on buttons (none under reduced motion).
  - Hover paints only under `(hover: hover)` and never on a disabled control. A disclosure row has no hover, only the press.
  - The original's touch-press controller (`data-astryx-press`, a release fade) and its opt-in `animatedLayout` are left out and said in the notes.
- **States and icons.**
  - Disabled is `opacity: 0.5` with the default cursor. Loading hides the label (`color: transparent`, so the width holds) and centres the spinner in the variant's text colour, undimmed.
  - Icons are `poetry_icon` (Lucide) in the content. The original's glyphs share Lucide's paths but draw at stroke 1.5, so set `stroke-width: 1.5px` where the glyph shows at size.
  - A chevron box pinned to the large type is 17px. Where the chevron sits picks its turn: last turns 180deg, first turns 90deg and is mirrored right to left.
  - A trigger label takes `text-box-trim: trim-both; text-box-edge: cap alphabetic`, the original's Capsize trim. Firefox lacks it and shows taller rows.
- **Defaults that differ.** Where the original's default differs from Poetry's option default, the docs tell the host what to pass. Collapsible opens by default, so pass `open: true`.
- **Traps met:**
  - The docs site wears its own monochrome theme and defaults to dark in a headless browser.
    - Shoot the original with the light scheme emulated
      (`bundle exec ruby script/port_tools/astryx/shoot_scheme.rb URL OUT.png WIDTH light`)
      and compare geometry, states and which token does each job, not the palette.
  - Poetry's `loading:` sets native `disabled`, so a busy button leaves the tab order. Gap.
  - `with_trailing` is `aria-hidden`, so a count or badge that names the button goes in the content block.
  - Poetry's radius is one knob, so a theme's container radius moves control corners. Gap.
  - Poetry's tokens have only a `.dark` scope. Gap.
  - Runtime token values go in a `<style>` block with the page's CSP nonce, never a `style` attribute. Values are allowlisted: no `;`, braces, quotes, angle brackets or `url(`.
- **Container padding contract.**
  - A container (the card restyle, a section's painted box) sets `--astryx-container-padding-inline-start`, `-inline-end`, `-block-start` and `-block-end`
    on its own element.
  - An element that bleeds to its container's edges takes `calc(-1 * var(--astryx-container-padding-..., 0px))` margins
    and resets the four for its descendants where the original does.
  - The original's public theme tokens (`--astryx-card-padding*`, `--astryx-section-padding*`) keep their names.
- **A restyle cannot be a demo dependency.** The rules recognise a demo dependency only by its helper or block partial.
  - Leave the restyle out of `demoDependencies` and use its scope class in the demo: the pilot host has it installed.
- **Strong lines.** `--input` equals `--border` in Poetry's default theme, so a strong border or rule is `color-mix(in oklab, var(--foreground) 20%, transparent)`.
- **Utilities on the element win over the base layer.**
  - Where Poetry styles the restyled element with its own utilities (the tooltip bubble, the separator), the restyle's rules for that element are unlayered.
  - Elsewhere the look stays in `@layer base`.
- **Icons.** The icon restyle's resting size and stroke sit in a `:where()` rule in the base layer, so any icon another component sizes keeps its size.
  - Size and colour are classes (`astryx-component-icon-sm`, `-primary`, `-blue`).
- **Layout and its parts.**
  - Layout publishes `data-height`, `data-has-header`/`-start`/`-end`/`-footer` and `data-default-has-dividers` on its root,
    and `--astryx-layout-padding-own-outer-x/-y`, `-content-width`, `-alignment-width` and `-flush-block-start/-end` on its inner column.
  - Each region sits in a `display: contents` wrapper with `data-area`.
  - The parts must take the root slots `astryx-component-layout-header`, `-footer` and `-content`, because layout's row rules expect those names.
  - No container yet publishes the original's `--layout-padding-outer-x/-y`.
  - The parts batch decides where the parts' fallback padding comes from, and that a nested layout must not read 0px.
- **A button with a tooltip loses the button restyle.**
  - Poetry's tooltip merges `data-slot="tooltip-trigger"` over a composed Button's `data-slot="button"`, so `astryx-component-button` never reaches it,
    and its docs advice ("a tooltip is poetry_tooltip with the button as its trigger") loses the look.
  - Until the restyle also matches that slot, a port whose buttons carry tooltips styles them itself (banner's chevron and dismiss).
- **Composing Poetry's tooltip.**
  - Put the bubble in the tooltip restyle with `content_class: "astryx-component-tooltip"` and name `astryx-component-tooltip` under `registryDependencies`
    (a component that puts a restyle's class in its own markup depends on it; only demos use scope classes).
  - Behaviour the tooltip lacks (open only when cut, pin on click) is a controller
    that drops the tooltip's own opening actions from the trigger's wiring and calls its controller.
  - The tooltip's root is a div, so such a component cannot sit inside a `<p>`.
  - Copy `astryx-component-text` (gate) and `astryx-component-info-tip` (pin).
- **Text and Heading.**
  - The type scale is `astryx-component-text`: its class plus data attributes
    (`data-type`, `-size`, `-color`, `-weight`, `-display`, `-max-lines`, `-word-break`, `-text-wrap`, `-justify`, `-capsize`, `-strikethrough`, `-tabular-numbers`)
    in the base layer, so any element with the class takes the look.
  - `astryx-component-heading` subclasses its component and adds `data-level`.
  - An item that sets the original's Text or Heading composes these helpers.
- **Status colours.**
  - Solid status fills (badge) are `var(--info-strong, var(--info))` and the like, with `var(--background)` on them; error is `--destructive`.
  - Muted status tints (banner) are the status token at 20% (25% in dark) over `--card`, with the `-strong` token as text;
    error's text is `oklch(from var(--destructive) calc(l * 0.85) c h)` in light.
  - Poetry's light `--warning` is orange, so warning reads brown or peach where the original is yellow: that is the token.
- **Runtime values.**
  - A computed value (grid tracks, layout width) goes in a nonce'd `<style>` before or inside the element,
    scoped by an attribute, and built only from numbers, scale steps and fixed words.
  - `style_nonce` must return nil when the view has no request (the landed layout port's copy raises in a bare view context).
- **Platform display.** Where the original shows Apple glyphs after load (kbd), render its server state (Ctrl, Alt)
  and write the Apple text into the controller's values, so the controller only flips text and name on an Apple platform.
- **Forms.** `astryx-component-form-layout` publishes `data-default-optionality` and `data-default-entry-error-behavior` on its root
  for the field ports to read; in horizontal labels it subgrids each direct-child vertical `poetry_field`.
- **Names and twins.**
  - `restyles:` takes Poetry's hyphenated component name (`aspect-ratio`).
  - `component-grid-span` re-exports the Grid module: skip it as a twin of `astryx-component-grid`, whose span is `grid.span(columns:, rows:) { ... }`.
- **Twins of this batch.**
  - `component-dialog-header`, `component-field-label` and `component-input-group-text` re-export the Dialog, Field and InputGroup modules:
    skip them as twins of `astryx-component-dialog` (its header slots), `astryx-component-field` (its label) and `astryx-component-input-group` (`group.text`).
  - `component-link-provider` re-exports Link: skip it (a router seam, nothing to port).
- **Buttons with tooltips now take the look.**
  - `astryx-component-button` matches `:is([data-slot="button"], :where([data-slot="tooltip-trigger"][data-variant]))`, keeping each rule's specificity.
  - Replace the bullet "A button with a tooltip loses the button restyle":
    any rule keyed on a member button (button-group, input-group joins) matches the same way,
    and banner's own styling of its two buttons is now redundant.
- **A restyle's fix proves no dependents.** No item names a restyle under `registryDependencies`, so `--refresh` proves the restyle alone; prove by hand the items whose demos wear its scope class.
- **Fields.**
  - `astryx_component_field(id:, label:, ...) { |field| ... **field.control_attributes }` renders Poetry's field root (`data-slot="field"`, `data-orientation`)
    with its own label, description, control column and status, so form layout lays it out;
    optional/required marks hide by `@scope` against the layout's published default, but `aria-required` needs `required: true`.
  - `astryx_component_field_status(type:, message:, variant:)` attached reads `--astryx-component-field-status-overlap` (the field sets 14/16/18px by control size)
    and the field paints a `--background` cover because Poetry's inputs are see-through.
- **Input group.** `astryx_component_input_group` composes the field (`group: true`, detached status) with `group.text` and `group.input_attributes`.
  - Its joins are its own CSS (members overlap by the border width), not Poetry's button group,
    whose theme drops the next member's border and rounds ends with `!important`.
  - A status colours no member; `data-status` sits on the row for a theme.
- **Button group.** Poetry's theme rounds a group's last member with an `!important` corner, so corner rules on grouped members are `!important` too. `size:` stays on each button, as documented.
- **Dialog.** Scope a dialog restyle as `[data-slot="dialog"] > [data-slot="dialog-content"]` so the command dialog stays out.
  - Width, max height, fullscreen, dividers and padding steps are classes through `content_class:`; purposes map to `dismissible:` and `show_close_button:`.
  - The shadow and the overlay are the original's own, deeper in the dark scheme.
  - The panel publishes `--astryx-container-padding-*` for the Layout parts when they land.
- **Accent text is `--primary`.** In Poetry's default theme that is near-black, so an accent link at rest reads like body text until its hover underline; that is the token.
- **Option names.**
  - Never name an option after a `Kernel` method (`loop:` shadows `Kernel#loop`): the carousel takes `looping:`.
  - Boolean `has*`/`is*` props drop the prefix (`buttons:`, `edge_fade:`, `inline:`).
- **Calendar.** Pass `outside_days: :disabled` for the original's look; Poetry's weekday heads are two letters at most.
- **Twins of this batch.**
  - `component-chat-composer-input` and `component-chat-send-button` re-export the Chat module: skip them as twins of `astryx-component-chat-composer` (its default input and its Send/Stop).
  - `component-avatar-status-dot` is the avatar's `status:`, `status_label:` and `status_icon:`.
  - `component-avatar-group-overflow` is `group.overflow(count:, text:, button:, label:)`.
  - `component-bottom-sheet-switcher` is deprecated in the source (one drawer per step replaces it): skip it.
  - `component-chat-composer-token-element` is the composer field's inline token. Poetry's composer field holds no inline tokens (a gap), so skip it with that gap as the reason.
- **The original's Button defaults to secondary.**
  - Where an example writes a bare `<Button>` (a trigger, an Apply, a Close), the demo passes `variant: :secondary`.
  - Only an explicit `variant="primary"` keeps Poetry's default.
- **Neutral on muted.**
  - Poetry's `--secondary` is opaque and equals `--muted` in the default theme.
  - The original's `--color-neutral` is a 10% tint that darkens whatever it sits on.
  - A surface with a muted fill tints the neutral fills inside it: `color-mix(in oklab, var(--secondary), var(--foreground) 6%)`,
    for a default token and a secondary badge (copy the composer drawer).
- **Control edges.**
  - A control's resting edge is `--color-border-control` (#878D95, the 3:1 edge).
    Map it to `color-mix(in oklab, var(--foreground) 45%, var(--background))`, not to the 20% strong line, which stands for `--color-border-emphasized`.
  - `--input`, where the theme port writes this token, equals `--border` without the theme.
  - Copy `astryx-component-checkbox-input`. Radio, switch and text inputs take the same edge.
- **Stimulus event names.** A community controller's events carry its identifier, `community--astryx-component-<name>:<event>` (the token's remove event), never the bare item name.
- **Avatar and group.**
  - `astryx_component_avatar(name:, alt:, src:, fallback_src:, size:, shape:, status:, tooltip:, href:, button:, grouped:)`. `size:` is xsm to xl, or pixels.
  - A grouped avatar carries `data-astryx-component-avatar-item` and reads `--astryx-component-avatar-group-overlap`.
  - The group writes avatars with `group.avatar` and ends with `group.overflow`. An item that stacks avatars composes the group.
- **Chat composer.**
  - `astryx_component_chat_composer` publishes `--astryx-chat-composer-radius`, which the drawer reads to tuck under it.
  - Its status bar is `status_type:`, `status_message:` and `status_position:` (the field port's names).
  - Its slots are `drawer`, `header_actions`, `header_context`, `footer_actions` and `send_actions`, plus `with_menu`.
  - Its root carries the button and icon restyle classes, so its own buttons take the look.
- **Drawer restyles.** Poetry's drawer drops `content_class:`, so heights and padding steps are classes on the drawer root,
  scoped to `[data-swipe-direction="down"]` so the other edges stay Poetry's (copy `astryx-component-bottom-sheet`).
- **Alert dialog.**
  - Its Cancel and action carry `alert-dialog-cancel` and `alert-dialog-action` slots, so the restyle draws the Button look on them itself until the button restyle matches those slots.
  - Pass `with_cancel(variant: :ghost)` and `with_action(variant: :destructive)` for the original's pair.
  - The action closes on activation. A host that must hold the dialog open gives the action its own `data: { action: }` and `loading: true`.
- **Item.**
  - `astryx_component_item` puts start, label, description and end on Poetry's item media, title, description and actions parts. The marker borrows the header part.
  - It publishes `--astryx-item-label-color`, `--astryx-item-description-color` and `--astryx-item-inset-inline` for the list ports.
  - A link row's anchor covers the label and description column only, as the original's does; `button:` covers the whole row.
- **Twins of this batch.** `component-list-item` re-exports the List module: skip it as a twin of `astryx-component-list`, whose rows are `list.item(...)` over the item port.
- **Probes poll.**
  - `script/probe`'s `expect` runs its block once. A state that arrives after a delay (a tooltip, a scroll, a pill) is polled with a deadline: copy `soon` from `astryx-component-list`'s probe.
  - A state that must not happen keeps a short fixed hold (`stays` in the same file), since polling for "shut" proves nothing.
- **Popover.**
  - Poetry moves the open panel to the end of body, so the panel takes `content_class: "astryx-component-popover astryx-component-button"`.
  - A `poetry--core--popover#close` action on a control inside the panel never binds, so a demo puts none there.
  - Pass `align: :start` for the original's placement.
  - The trigger carries `data-slot="popover-trigger"`, which the button restyle does not match yet. The popover restyle draws the trigger's four variants itself.
- **Chat message.**
  - `astryx_component_chat_message(sender:, name:, density:)` has avatar and metadata slots.
  - It is an `<article>` round Poetry's message, named by its sender, with `data-sender` and `data-density` for the bubble, metadata and message-list ports.
  - A visible name moves the avatar down to the bubble through `[data-chat-name]`.
- **Chat layout.**
  - `astryx_component_chat_layout` composes Poetry's message scroller with `jump_button: false`. It lays the dock (pill, frosted layer, composer) over the scroller's bottom.
  - Its controller measures the dock and the scrollbar into CSS variables, reads the distance for the 100px threshold, and calls the scroller's `scrollToEnd`.
  - The pill is `astryx_component_chat_layout_scroll_button(visible:, label:, expanded:, button_attributes:)`.
    - Its state is `data-active`, `data-expanded` and `inert` on the root, flipped by a controller with no new markup.
- **List.**
  - `astryx_component_list(density:, dividers:, edge:, header:, list_style:, start:)` with `list.item(task:, ...)` and `with_heading`.
  - Rows are the item port as `<li>`, with the marker in the item's marker part. A port that lists rows composes it.
- **Dictation.**
  - Poetry's composer has `dictation: true`, `dictation_lang:` and `dictate_label:`.
  - `astryx-component-chat-dictation-button` restyles its microphone (`composer-dictate`), with the ghost look written in,
    because the button restyle does not match that slot.
  - Poetry renders the microphone before the host's footer content.
  - Push it beside Send only when it sits right before Send (`:has(+ [data-slot="composer-action"])`).
  - Never use `order`, which splits drawn order from Tab order.
- **Popover:** replace the trigger line. Once the button fix lands, the button restyle matches `popover-trigger`, so the trigger wears `astryx-component-button` beside `astryx-component-popover`.
- **Alert dialog:** its Cancel and action take the look from `astryx-component-button`. A block that wraps an alert dialog wears both classes and names both under `registryDependencies`.
- **Neutral on muted:**
  - Add `:not([class*="astryx-component-badge-"])` to the badge branch. A hue badge is a secondary badge with a hue class, and the tint rule's higher specificity turns it grey.
  - The filled chat bubble now carries this rule, so content that puts badges in a bubble adds nothing.
- **Hover on disclosure rows:** "a disclosure row has no hover" yields to the source. ChatToolCalls' `callRowClickable` paints `--color-overlay-hover` under `(hover: hover)`.
- **Dropdown menu:**
  - The port is `restyles: dropdown-menu`, scoped to `.astryx-component-dropdown-menu`.
  - Checkbox and radio rows draw the original's 24px CheckboxIndicator box and RadioIndicator circle, not the bare check.
  - Until the button matches `dropdown-menu-trigger`, the restyle draws the trigger's four variants itself.
  - Row descriptions are host markup that wears the restyle's classes.
- **Typeahead:**
  - `astryx_component_typeahead(id:, name:, label:, items: [...])` is the field port plus Poetry's autocomplete controller,
    wired onto the port's own rows, because autocomplete's rows take a label only.
  - `component-typeahead-item` is a twin.
  - It has no async source: `items:` is the whole list.
- **Chat:**
  - `astryx_component_chat_message_bubble(variant:, name:, group:, width:)` goes inside `astryx_component_chat_message`,
    and takes the sender and density from it.
    - `width:` reaches Poetry's `w-fit` bubble only through a style block.
  - `astryx_component_chat_message_metadata(timestamp:, status:) { footer }`.
  - `astryx_component_chat_system_message(variant:) { text }`.
  - `astryx_component_chat_message_list { |list| list.message(sender:, ...) }`. The builder passes the list's density to each message.
    - `older_url:` is a lazy Turbo frame answered with `frame: turbo_frame_request_id`.
    - Bottom alignment is `justify-content: flex-end` on an inner column that is `flex: 1 0 auto`.
  - `astryx_component_chat_tool_calls(calls: [...])` is Poetry's collapsible with the port's own button (`compose: true`), not trace. Trace has no group header, counts or complete state.
  - `astryx_component_chat_tokenized_text(text:, tokens: [...])` renders `poetry_badge` inside an `astryx-component-badge` root. A custom token is `custom: true` with a block, or a `render:` proc.
- **Check indicator:** `astryx_component_check_indicator(state:, size:, disabled:)` draws both sizes at the icon's sm,
  and renders nothing when the state is unchecked.
  - Disabled is the muted foreground at 50%.
- **Navigation set.** AppShell, SideNav, TopNav and MobileNav share React context in the original. The ports cut the cycle:
  - `astryx_component_side_nav` with `header`, `top_content`, `footer` and `footer_icons` slots,
    and `nav.section`, `nav.item` (a block nests rows), `nav.heading` (a block gives it a menu) and `nav.collapse_button`.
    - Its zones carry `-header`, `-top`, `-content`, `-footer` and `-footer-icons` data-slots.
    - A component, not a sidebar restyle: Poetry's sidebar is a whole page frame.
    - `component-side-nav-item`, `-section`, `-heading` and `-collapse-button` are twins.
  - `astryx_component_top_nav(label:)` with `with_heading(heading:, heading_href:, superheading:, subheading:) { logo }`,
    `with_start_content`, `with_center_content`, `with_end_content`, and `nav.item(label:, href:, selected:, disabled:, icon_only:) { icon }`.
    - A component, not a navigation_menu restyle: Poetry's navigation menu is a menu list.
    - `component-top-nav-item` and `component-top-nav-heading` are twins.
  - `astryx-component-mobile-nav` is `restyles: sheet`, put on through `content_class: "astryx-component-mobile-nav"`: the 320px panel and the 48px header. The toggle is the sheet's trigger.
  - `astryx_component_app_shell(variant:, height:, content_padding:, breakpoint:, mobile_nav:) { main }`
    with `shell.with_top_nav`, `shell.with_side_nav` and `shell.with_banner`. It is the layout port.
    - Below the breakpoint, media queries give the phone form, with no flash.
    - The controller moves the real nav nodes into the drawer on open and back on close.
      - It leaves an inert copy in the bar with ids and wiring scrubbed, so the side nav's controller keeps finding its groups.
    - The token map sends body and surface both to `--background`. The wash is `--muted` and the surface `--background` in light, `--background` and `--card` in dark.
    - The phone CSS repeats once per breakpoint, because a media query cannot read a variable.
- **Side nav's flyout.** A rail parent's children render a second time inside its flyout, so a host `id:` on a nested row repeats.
- **Button triggers.**
  - `astryx-component-button` now matches the dropdown-menu, collapsible, hover-card and date-picker triggers, as well as the tooltip and popover ones.
  - A dropdown trigger takes its look from the button restyle alone, so a wrapper of one wears both classes.
  - The dialog, sheet and drawer triggers are plain `data-slot="button"` and always matched.
- **Page radius.** The original's `--radius-page` (28px) is `var(--radius-4xl)` (26px), the scale's nearest step.
- **Probe steps.** A `href="#"` row in a steps file triggers a full Turbo visit, so the steps cancel that link's navigation before the next action.
- **Accent-muted** is `--primary` at 20% (25% in dark): the checked checkbox-list row, as in the calendar and item ports.
- **Twins of this batch.**
  - `component-base-typeahead` re-exports the Typeahead module: skip it as a twin of `astryx-component-typeahead`.
  - `component-checkbox-list-item` re-exports CheckboxList: skip it as a twin of `astryx-component-checkbox-list`, whose rows are `list.item(...)`.
- **Checkbox indicator.** `astryx_component_checkbox_indicator(state:, size: :sm | :md, disabled:)`: sm is 20px and md 24px, as in the source;
  the box is the checkbox-input port's.
  - A row tints the box on hover through a `data-astryx-indicator-scope` marker on the owner.
- **Checkbox list.** `astryx_component_checkbox_list(id:, label:, name:, value: [...], ...) { |list| list.item(label:, value:, description:, ...) }`.
  - Each row's `<label for>` covers the row, so a click anywhere toggles it with no controller,
    and `name:` posts `name[]` after a blank `name[]`, as `collection_check_boxes` does.
- **Citation.** `astryx_component_citation(number:, source: { title:, url:, src:, icon: }, variant: :label | :number)`.
  - The number variant is `poetry_citation` in a `display: contents` wrapper, restyled to the 20px circle unlayered;
    the label pill is the port's own markup.
- **Clickable card.** `astryx_component_clickable_card(label:, href:, ...)`: a wrapper wearing `astryx-component-card` around `poetry_card`,
  and one empty cover `<a>` or `<button>` named by `label:`, whose `::after` covers the card.
  - Nested controls sit at `z-index: 1`.
- **Code.** `astryx_component_code(color:, size:) { text }` is inline `<code>`; `--text-code-size` is the base 14px. The original's docs panel is the muted token, so its fill does not show there.
- **Selector:**
  - `astryx_component_selector(id:, label:, options: [...])` is the field port around its own listbox, not Poetry's select.
    - Options are strings or hashes of `value:`, `label:`, `description:`, `icon:` and `disabled:`, plus `{ type: :divider }` and `{ type: :section, title:, options: }`.
    - The list opens over the trigger with the chosen row on the trigger's line. Focus stays on the trigger, a combobox that names the highlighted row through `aria-activedescendant`.
  - Poetry's select moves focus into the list and copies only the option's text, and its popper cannot lay a panel over the anchor.
  - `component-selector-option` is a twin.
- **Complex selector:**
  - `astryx_component_complex_selector(id:, name:, label:, value:, trigger_label:) { |selector| ... }` is the field port's trigger opening `poetry_popover` in the popover restyle, around host content.
  - A host control chooses through `selector.choice_attributes(value:, label:)`, or a footer button through `apply_attributes`.
  - Because of the popover close-action rule above, the port binds its own listeners on the panel and calls the popover's controller.
  - Grid arrows live in its controller.
- **Segmented control:**
  - `astryx_component_segmented_control(label:, value:, size:, layout:, disabled:, disabled_message:) { |control| control.item(value:, label:, icon:, label_hidden:, disabled:) }`
    is a thin component over `poetry_toggle_group(type: :single)` plus a controller.
  - The controller makes the arrows select and keeps the value on a re-press.
  - A disabled group is aria-disabled, not native disabled, so it keeps a Tab stop for its tooltip.
  - `component-segmented-control-item` is a twin.
- **Tooltip on a composite trigger.** Poetry's tooltip opens on `focus`, which does not bubble.
  - A trigger whose children take focus (a radiogroup, a checkbox group) rewrites the action to `focusin` and `focusout`,
    as checkbox-list's `FOCUS_ACTIONS` does.
- **Collapsible group.**
  - `astryx_component_collapsible_group(type:, value:, dividers:, density:, chevron_position:) { |group| group.collapsible(value:, label:, disabled:, label_size:) { panel } }`
    renders `poetry_collapsible` in the collapsible restyle.
  - The root is `display: contents` unless it has dividers.
  - In single mode, a 58-line controller closes this group's other collapsibles on `poetry:state-change`.
  - It is a component, not an accordion restyle, because the original coordinates Collapsibles anywhere inside it, such as each in a Section card.
- **Breadcrumbs:**
  - `restyles: breadcrumb`. The "/" separator is drawn in CSS over Poetry's chevron, so a host passes nothing, and `-supporting` is the 12px size.
  - A menu crumb is a block item holding `poetry_dropdown_menu` in the dropdown-menu restyle, its trigger reset to crumb text outside the layer.
  - Icon and click crumbs are block items whose own element carries `data-slot="breadcrumb-link"`.
  - `component-breadcrumb-item` is a twin.
- **Context menu:**
  - `restyles: context-menu` is the dropdown-menu restyle's CSS on the `context-menu-*` slots (Poetry builds both with one menu builder), put on the panel through `content_class:`.
  - The touch bottom sheet is a Poetry gap.
  - `component-context-menu-item` is a twin.
- **Hover card.** `restyles: hover-card` through `content_class:`.
  - The docs tell the host to pass `side: :top`, `open_delay: 300` and `close_delay: 200`: Poetry's close delay is an option, not a gap.
  - A text trigger takes `astryx-component-hover-card-text` (the dashed underline) and a link `astryx-component-hover-card-link` (solid).
  - The root is a div, so a trigger in running text sits in `astryx_component_text(as: :div)` and the restyle sets the root inline-block.
  - `hook-use-hover-card` is a twin.
- **Status dot:**
  - `astryx_component_status_dot(variant:, label:, pulsing:, tooltip:) { icon }` is an 8px `span role="img"`, separate from the avatar's `status:` dot.
  - With `tooltip:`, it is not a tab stop, as in the original, so the tooltip opens on hover only.
- **Twins of this batch.** `component-icon-button` is `<Button isIconOnly>`: skip it as a twin of `astryx-component-button`,
  whose `size: :icon-sm`, `:icon` and `:icon-lg` with `label:` draw the original's squares.
- **Checkbox input:**
  - `value:` and `unchecked_value:` reach Poetry's checkbox, so boxes sharing `name: "topics[]"` with `unchecked_value: nil` post one entry for each checked box.
  - `labelled_by:` renders the box alone, named by another element. Checkbox-list's rows call it that way.
- **Twins of this batch.**
  - `component-dropdown-menu-checkbox-item` and `component-dropdown-menu-divider` re-export DropdownMenu:
    skip them as twins of `astryx-component-dropdown-menu` (`with_checkbox_item` and `with_separator`).
  - `component-command-palette-input`, `-list`, `-item`, `-group`, `-empty` and `-footer` re-export CommandPalette:
    skip them as twins of `astryx-component-command-palette`.
  - `component-drawer-header` re-exports Drawer: skip it as a twin of `astryx-component-drawer`.
- **Code block:**
  - `restyles: code-block`. The fill is `--muted` (the source's default `--color-syntax-background`); the docs site's white is its own theme.
  - Syntax hues stay the original's defaults under `own-colors`, as host-settable `--astryx-component-code-block-*` properties on the block.
    - Keywords are the default theme's accent blue, not `--primary`: "accent text is `--primary`" holds for links, not syntax.
  - Copy is drawn by the restyle (its `code-block-copy-button` slot is not the button restyle's).
  - The language label is text in `with_title`; maxHeight is a `content_class:` max height; `-fit` and `-section` classes give the fit width and the section container.
- **Command palette:**
  - `astryx_component_command_palette(inline:, open:, label:, input_label:, placeholder:, list_label:, value:, filter:, content_class:, id:) { |palette| ... }`
    is a thin component: `poetry_dialog` (or a div with `inline: true`) around `poetry_command`, plus the key-hint footer in kbd keys.
  - Items, groups, empty and loading are the command's own slots; `with_input_end` and `with_footer` are the port's.
  - The panel is `--background`, as the dialog restyle's. It is not a `command` restyle, because Poetry's command dialog has no footer seat.
- **Timestamp:**
  - `astryx_component_timestamp(value:, time_format:, timezone_id:, auto_threshold:, now:, tooltip:, tooltip_entries:, timezone_shown:, live:, type:, size:, color:, weight:, href:, target:, rel:)`
    writes the finished English text on the server.
  - `time_format:` replaces `format:` (`Kernel#format`). `now:` fixes the clock relative words are reckoned against, so a demo's hidden card rows read the same on every render.
  - A relative time, or one with entries, sits in the hover-card restyle as its trigger.
- **Comment pin.** `astryx_component_comment_pin(label:, participants: [{ id:, name:, src: }], size:, thread_count:, unread_count:, highlighted:, disabled:)`
  is one stateless button in Poetry's tooltip, whose wrapper is `display: contents` so host placement classes reach the pin.
  - A disabled pin withholds the host's actions.
  - A host finds an enabled pin by a data attribute, since the tooltip owns its id.
- **Drawer:**
  - `restyles: drawer` on `[data-swipe-direction="left"]` and `"right"` only, beside the bottom sheet's down edge.
  - `direction: :right` is the original's `side: end`, and `modal: false` is `hasScrim={false}`.
  - The close button and DrawerHeader's end content are host markup in an `astryx-component-drawer-end` corner wrapper in the body, because Poetry's drawer renders neither.
- **Trap: hover cards on the docs site.** The site's lazy hover cards paint the whole page blank in headless Chrome (timestamp),
  so a card's look comes from the source, and the port's card is checked in a `script/probe --steps` picture.
- **Drawer header.**
  - The drawer restyle carries DrawerHeader's divider as the class `astryx-component-drawer-header-divider` on the drawer
    (a 1px `--border` rule across the panel, the body one padding below),
    and its startContent as host markup in a `div.astryx-component-drawer-start` corner in the body, room kept by `--astryx-component-drawer-start-space`.
  - The start corner's top is on the header's padding line:
    DrawerHeader's start slot cancels the row's offset and does not bleed up as the close button does.
- **Typed date and time inputs:**
  - `astryx_component_date_input(id:, name:, label:, value:, date_format:, min:, max:, clear:, size:, disabled:, disabled_message:, loading:, status:, ...)`
    is the field port around the typeahead's box with a leading calendar button (`poetry_popover`'s trigger, the box its anchor)
    and `poetry_calendar` in the calendar restyle.
    - A click in the input or ArrowDown opens it with focus kept in the input;
      Enter or blur commits and rewrites the text in `date_format:` (`:date_long` by default; never `format:`).
    - `name:` posts ISO from a hidden field.
    - The reader is English only.
  - `astryx_component_time_input(id:, name:, label:, value:, hour_format:, seconds:, increment:, min:, max:, clear:, ...)`
    is the same box with a decorative clock.
    - It commits on each keystroke that reads as an allowed time and rewrites on blur in the locale's hour cycle.
    - ArrowUp in an empty field starts at the browser's clock.
    - `name:` posts HH:MM.
  - Both boxes take the source's 8px part gap and the fixed 28/32/36px rows (`inputRowSizeStyles`) over the typeahead's box.
  - The box-alone seat, the same for both:
    - `labelled_by:` renders the box with no label, description or message of its own (a rejection still sets aria-invalid, the edge and the glyph);
    - `described_by:` adds ids;
    - each commit and clear dispatches `community--astryx-component-<name>:change` with `{ value }`;
    - each rejection that starts, changes or ends dispatches `:entry-error` with `{ error }` (`{ kind, text, value }` or null).
    - A host's script writes the time box's time value; date-input's `calendar_label:` names its dialog.
  - `astryx_component_date_time_input(...)` composes both boxes alone in a wrapping row (8px gap, each `flex: 1 1 196px`) inside the field port,
    one hidden field posting `YYYY-MM-DDTHH:MM`.
    - A committed date with no time takes the browser's clock, pulled inside min's or max's day.
    - Clearing the date clears both.
    - `loading:` dims both boxes (the source's isEffectivelyDisabled includes loading here, unlike DateInput's).
  - Left out in all three: the native and touch presentations (the OS pickers, the bottom sheet, the wheels), `timeOptionInterval`, `numberOfMonths` and constraint functions.
- **A composite in the same batch as its parts.** Port the parts in two checkouts side by side,
  then move the first one finished into the other's checkout (its item folder, `tmp/ports/<name>` and `tmp/upstream/<name>`),
  remove its pilot install from the checkout it left, and prove it in its new checkout before the composite's worker starts there.
- **Trap: the TimeInput docs page in headless Chrome** scrolls the preview out of the window after an invalid entry is committed, so a picture of that state must scroll the field back into view first.
- **Shooting a typed state.** `script/port_tools/astryx/shoot_state.rb` adds `type:`, `key:` (tab, enter, escape, up, down), `wait:` and `dump:` steps
  to the earlier batch's click, hover and focus steps.
- **Twins of this batch.**
  - `component-dropdown-menu-group`, `-item`, `-radio-group`, `-radio-item` and `-sub-menu` re-export DropdownMenu:
    skip them as twins of `astryx-component-dropdown-menu`
    (`with_group` + `with_label`, `with_item`, `with_radio_group(value:, aria: { label: })`, `with_radio_item`, `with_sub(content_class:)`).
  - SubMenu's `hasSpinner` (lazy children) and `onOpenChange` have no server meaning.
- **Empty state.** `restyles: empty`, scoped to `.astryx-component-empty-state`;
  the compact look is `astryx-component-empty-state-compact` on the `poetry_empty` itself.
  - Poetry's header holds media, title and description, so the header's gap is 0 and the media takes a 16px (compact 8px) bottom margin;
    the text block is 360px.
  - `title_tag:` is headingLevel.
- **File input:**
  - `astryx_component_file_input(id:, name:, label:, mode: :input | :dropzone, accept:, multiple:, max_size:, max_files:, placeholder:,
    disabled:, disabled_message:, loading:, status:, status_message:, status_variant:, width:, ...)`
    is the field port around its own one-line box, not `poetry_file_input`,
    whose input variant is the browser's control and whose dropzone draws chips.
  - A visually hidden button is the Tab stop and the name; the native input inside the box posts (`name[]` when multiple). Dropped files are written into it.
  - Rejections follow the original's order (type, size, count) and words as the error status; a host `status:` wins.
  - The controller imports `acceptMatcher` from `@poetry/controllers/behaviors/file_drop` and the announce helper, not the file-drop behaviour whole:
    that behaviour takes drops in input mode and appends.
  - Change and clear dispatch `community--astryx-component-file-input:change` with `{ files, names }`.
- **Date range input:**
  - `astryx_component_date_range_input(id:, name:, label:, value:, presets: [{ label:, start:, end: }], min:, max:, min_range_span:, max_range_span:, number_of_months:, clear:, size:, status:, ...)`
    is date-input's box with a `<button>` trigger.
    - The trigger text follows formatRangeDisplay: no years within today's year.
  - The dialog holds the preset column beside two `poetry_calendar` months in range mode, linked by the port's controller,
    which writes each calendar's month and range value attributes and calls `monthValueChanged()`.
    - A change to Poetry's calendar can break the linking, and the probe catches it.
  - `name:` posts `name[start]` and `name[end]`.
  - The seat is date-input's: `labelled_by:`, `described_by:` and `calendar_label:`; `:change` carries `{ value: { start, end } | null }`;
    a host's script writes the value attribute ("start/end"). There is no `:entry-error`.
  - A demo pins today with `today:` and reckons its presets from it.
- **Trap: lazy popovers on the docs site.** DateRangeInput's popover, like the hover cards, paints the docs page blank in headless Chrome once open.
  - Take its structure from `script/port_tools/astryx/shoot_state.rb`'s `dump:` step and its look from the source.
- **Layout parts.** `astryx_component_layout_header(divider:, padding:, padding_block_end:, height:, label:, role:)`,
  `astryx_component_layout_footer(divider:, padding:, height:, label:, role:)`,
  `astryx_component_layout_content(padding:, scrollable:, label:, role:)`
  and `astryx_component_layout_panel(width:, divider:, padding:, scrollable:, label:, role:)` sit in the layout's regions,
  with root slots `astryx-component-layout-header`, `-footer`, `-content` and `-panel`.
  - What the original reads from context, they read from the nearest layout in CSS: `data-has-*` on the root and `data-area` on the region wrapper,
    through child combinators (root > inner > middle > area > part), so a nested layout reads its own.
  - Outer edges read `var(--astryx-layout-padding-own-outer-x, var(--astryx-layout-padding-outer-x, calc(var(--spacing) * 4)))` (and `-y`),
    inner edges `var(--astryx-layout-padding-inner-x, ...)` (and `-y`).
  - Each part publishes the four `--astryx-container-padding-*` it applies.
  - A padding step is a class or `data-padding` value setting a private variable that the chain reads first.
  - `height:` and `width:` copy the layout's allowlisted length in a nonce'd `<style>`.
- **The dividers' default is a server context.**
  - `astryx_component_layout` pushes `default_has_dividers:` onto a fiber-local stack for the length of its render.
  - A header or footer with `divider:` unset reads `Community::AstryxComponentLayout::Component.dividers_default`
    and writes `data-divider="true"` exactly when it draws the rule, so the layout's flush rule and the rule agree.
  - A part rendered outside its layout's render (a Turbo Stream replacing the header alone) passes `divider:` itself.
  - A layout inside a dialog still sees the outer default (the original resets it there).
- **Scroll region.** The content and panel ports carry a small controller (the original's useScrollRegionProps).
  - While the region overflows, it is a group named "Content" or `label:`, and a keyboard stop when nothing inside takes focus.
  - A host `role:` keeps only its own name.
  - It writes again after a Turbo morph.
- **Lightbox.** `astryx_component_lightbox(media: [{ src:, alt:, caption:, type: }], index:, zoom:, auto_play:, open:) { |lightbox| ... }`
  is its own `<dialog>` opened with `showModal()`, because `poetry_dialog` cannot be a full-viewport transparent stage.
  - Host buttons open it through `lightbox.trigger_attributes(index)`.
  - It dispatches `community--astryx-component-lightbox:open-change` `{ open }` and `:index-change` `{ index }`.
  - Previous and Next are `aria-disabled` at the ends and never wrap. Escape closes it even when zoomed.
  - The chrome is dark in both schemes, as the original's `data-astryx-media="dark"`.
  - The demo opens a gallery from plain image buttons until Thumbnail lands.
- **Twins and skips of this batch.**
  - `component-internationalization-provider` renders nothing: skip it. A host's locale is `I18n.locale`, its catalogs and overrides `config/locales`, its direction the `dir` attribute.
  - `component-layer-provider` mounts the toast viewport and declares a viewport inset: skip it. The viewport is `poetry_toaster(position:, limit:)`; the inset is a Poetry gap.
  - `component-input-group-text`, `component-list-item` and `component-link-provider` are skipped as libraries.md already says.
- **Trap: the layout parts' docs previews** zero the layout's outer padding, so their headers sit flush with the rules. Take paddings from the source.
- **Composites in this library are told apart from twins by their parent's docs.** A part is a twin only when its parent already draws it;
  the landed layout's docs named its parts as unported, and they were real components.
- **Twins and skips of this batch.**
  - `component-mobile-nav-toggle` is a ghost icon-only button named "Open navigation": skip it as a twin of `astryx-component-mobile-nav`
    (`sheet.with_trigger(variant: :ghost, size: :icon, label: "Open navigation") { poetry_icon(name: :menu) }`)
    and `astryx-component-app-shell` (its phone-form toggle).
  - `component-media-theme` is a `display: contents` wrapper flipping `color-scheme` and the text-primary and accent tokens:
    skip it as a twin of `astryx_component_theme(mode: :dark | :light, tokens: { ... })`.
    - `mode: :auto` (sampling the backdrop) is left out;
      a light surface on a dark page is a Poetry gap (Poetry's tokens have only a `.dark` scope).
  - `component-nav-heading-menu` and `component-nav-heading-menu-item` re-export NavMenu:
    skip them as twins of the top nav's `with_heading_menu(size:)`, the side nav's `nav.heading(..., menu_size:) { |menu| ... }`
    and the dropdown restyle's `with_item` rows.
  - `component-metadata-list-item`, when it comes, is a twin of `astryx-component-metadata-list`, whose `list.item(label:, icon:) { value }` takes everything MetadataListItem does.
- **Heading menus.** Replace "`nav.heading` (a block gives it a menu)" in the side nav bullet and extend the top nav bullet:
  - Top nav: `nav.with_heading_menu(size: :sm | :md | :lg) { |menu| menu.with_item(href:) { ... } }` beside `with_heading`, whose block stays the logo.
    - A 28px chevron after the name, named "<heading>, Open menu", is the dropdown's composed trigger,
      and its `::after` stretches over the heading so a click anywhere opens the menu;
      with `heading_href:` and the other line addresses the logo and lines stay links above that area.
    - The popper's anchor target is moved from the chevron to the heading's div, so the panel opens under the whole heading.
  - Side nav: `nav.heading(..., menu_size: :md) { |menu| ... }`, the whole heading still the button.
  - Both:
    - the size is a `content_class:` panel class setting the minimum width
      (160/200/240px plus the panel's padding, never below `--anchor-width`, capped at the window) and the row padding (4/8, 8/8, 12/12).
    - The md rows are 36px, not the dropdown restyle's 32px.
    - Both pass `loop: true`, since NavHeadingMenu's arrows wrap.
    - The panel opens under the heading, not over it with a copy of the heading (that copy would be a second control inside Poetry's `role="menu"`).
- **Nav icon.** `astryx_component_nav_icon(icon:) { markup }`: a 32px `bg-primary` circle, its glyph `poetry_icon` at 16px and stroke 1.5, no role or name.
  - Its root slot `astryx-component-nav-icon` is the one the top nav's logo edge rule keys on, so it goes in `with_heading`'s block.
- **One button, a menu and a tooltip.** Poetry's dropdown menu and tooltip each find their composed trigger by their own `data-slot`, so one element cannot be both.
  - Copy `astryx-component-more-menu`:
    - the `<button>` is the menu's trigger,
    - an inline-flex span round it is the tooltip's,
    - and a small controller passes the tooltip's openers on only while the menu is shut, and focus only when `:focus-visible`.
  - `astryx_component_more_menu(label:, variant:, size:, icon:, disabled:, side:, align:, open:, modal:) { |menu| ... }` yields the dropdown builder.
- **Toolbar.** `astryx_component_toolbar(label:, size:, gap:, orientation:, variant:, dividers:)` with `with_start_content`, `with_center_content` and `with_end_content`
  is a component inside the section port, not a toolbar restyle: Poetry's toolbar renders only its typed slots.
  - Its own roving controller (one stop among all host controls, disabled passed over, the caret guard for inputs),
    because Poetry's roving controller moves only over its own collection items and skips a nested group's.
  - A segmented control inside takes focus without being chosen, as the original's: SegmentedControl selects on focus only when focus moves within the group.
- **Number input.** `astryx_component_number_input(id:, name:, label:, value:, min:, max:, step:, steppers:, units:, value_format:, clear:, start_icon:, integer_only:, wheel:, size:, status:, ...)`
  is the field port around its own box with a controller, as date-input is, not `poetry_number_field`:
  - Poetry's field has no seat for units, clear or a start icon, commits each keystroke where the original keeps a draft until Enter or blur,
    and its parser (private to its controller) reads "1,23" as 123, which the original refuses.
  - The controller carries the original's number reader.
  - The seat is date-input's (`labelled_by:`, `described_by:`, `:change`, `:entry-error`).
- **Multi selector.** `astryx_component_multi_selector(id:, name:, label:, options:, value:, ...)` is the selector port's pattern (field port, own listbox, `aria-activedescendant`),
  but its list opens 4px under the trigger at its start, at least as wide, chosen rows first on each opening, not over the trigger as the single selector's.
  - It posts `name[]` after a blank `name[]`; `:change` carries `{ value }`, plus `change: { type: "create", query }` on a creation.
  - The original's hover hold is ported: without it a resting pointer steals the keyboard's highlight from a reopened list.
  - Its docs-page popover is another lazy popover that paints the page blank in headless Chrome.
- **Metadata list.** `astryx_component_metadata_list(columns:, label_position:, label_width:, orientation:, max_items:, title:, label:) { |list| list.item(label:, icon:) { value } }`
  with `with_heading` composes Poetry's metadata list.
  - With labels at the start, Poetry's item `<div>` is `display: contents`, so every `<dt>` and `<dd>` is a cell of the list's own grid and the labels share one track.
  - Columns and label width are a track template in a nonce'd `<style>`; collapsed rows render `hidden`, flipped by a small controller.
- **Words.** The original's English for every message key is `packages/core/locales/en.json`, `"@astryx.<area>.<key>": { "defaultMessage": ... }`.
  - A port's default words come from there (TextInput's messageless error is "Invalid value"), never a guess.
- **Table.** `astryx_component_table(rows:, label:, density:, dividers:, striped:, hover:, vertical_align:, text_overflow:, id_key:) { |table|
  table.column(key:, header:, width: table.proportional(n) | table.pixel(n), align:) { |row| } }` over Poetry's table parts, the look in `@layer base`;
  without `rows:` the parts compose by hand.
  - `table.custom_row` and `table.row_attributes` are the seams the hook items (sorting, selection, pagination and the rest) extend:
    a hook port adds behaviour through them, never a second table.
- **Tree list.** `astryx_component_tree_list(items:, label:, density:, variant:)` is its own `ul role="tree"` with nested `role="group"` lists,
  not Poetry's tree (a flat treegrid of text-only rows).
  - `button: true` on an item dispatches `community--astryx-component-tree-list:activate` with `{ id }`.
- **Pagination.** `astryx_component_pagination(page:, total_pages: | total_items:, page_size:, variant:, path:, ...)`
  composes the button, tooltip, icon, text, number-input (`labelled_by:`) and selector ports; with `path:` every page control is a link.
  - Its page window follows the source's `generatePageRange`, not Poetry's pagination, which draws a different window and is links only.
- **Overflow list.** `list.item { }`, `list.with_overflow { list.overflow_count("+%{count} more") }` and `list.row_attributes(index)`
  for a menu row that shows only while its item is hidden.
  - The controller measures in place (no hidden copy of host markup) and sets `data-disabled` on hidden menu rows,
    because Poetry's menu seeds open focus and typeahead past `hidden` rows.
- **Progress bar.** A thin component over Poetry's progress, the look unlayered on its `progress-*` slots (it must beat `gap-3`, `transition-all` and the status fills).
  - Fractional values ride over Poetry's whole-number value as `aria:` overrides and a nonce'd `!important` width.
  - Marks are `role="img"` tooltip triggers outside the progressbar, coloured by whether they sit on the fill.
- **Radio indicator and radio list.**
  - `astryx_component_radio_indicator(state: :checked | :unchecked, size:, disabled:)` copies the checkbox indicator.
  - `astryx_component_radio_list` copies the checkbox list: native radios over the indicator, a `<label for>` covering the row,
    `community--astryx-component-radio-list:change` with `{ value }`.
- **Twins of this batch.**
  - `component-metadata-list-item` is `list.item(label:, icon:) { value }` of `astryx-component-metadata-list`.
  - `component-radio-list-item` re-exports RadioList: skip it as a twin of `astryx-component-radio-list` (`list.item(...)`).
  - `component-table-header`, `-body`, `-footer`, `-row`, `-header-cell` and `-cell` re-export Table: skip them as twins of `astryx-component-table`
    (`table.header`, `table.body`, `table.footer`, `table.row`, `table.header_cell`, `table.cell`).
  - `component-table-selection-toolbar` is not a twin: it is its own item beside `hook-use-table-selection`.
  - The 21 `hook-use-table-*` items extend the table through its seams.
- **Overlay.** `astryx_component_overlay(show_on:, open:, scrim:, position:, align:) { base }` with `overlay.with_overlay { }` (a slot named `content` would clash with the block).
  - One `data-reveal` on the container drives the CSS; `hover_or_focus` is `hover`, since the source's hover reveal also opens on `:focus-within`.
  - Hidden is `clip-path: inset(50%)` plus opacity 0, never `display: none`, so a hidden scrim's control stays reachable by Tab.
  - The scrim's content wears `astryx_component_theme(mode:)` for MediaTheme.
  - A later item that puts content over a picture composes this component, not its own scrim.
- **Rich text.**
  - `astryx_component_richtext_rich_text_editor(label:, value:, name:, ...)` is a component with a Stimulus controller that drives Lexical 0.52.0.
  - Lexical is loaded as ES modules from jsDelivr (`library:` repoints it, and `"%{package}"` uses importmap pins), the way mapcn-map loads its library.
  - The value is Lexical's serialized JSON.
    `Community::AstryxComponentRichtextRichTextEditor::Document.new(json)` (`to_html`, `text`, `empty?`, `valid?`, `SCOPE`) draws it on the server in the editor's theme classes.
  - `astryx-component-richtext-rich-text-view` composes `Document` and the editor's stylesheet.
- **Rich text task items.** A check-list or task item stays a list item that holds (on the server) or owns with `aria-owns` (live) a real checkbox with `tabindex="-1"`, named by its text,
  as the original's `internal/TaskCheckboxPlugin.tsx` does.
  - Lexical's own `<li role="checkbox">` fails axe inside a list.
- **Markdown.** `astryx_component_markdown(text:, ...)` parses with its own Ruby `Parser`, because Poetry's markdown needs a gem the pilot host lacks.
  - Its headings carry the original's ids.
  - `Community::AstryxComponentMarkdown::Component.outline(text)` returns `[{ id:, label:, level: }]` for `astryx_component_outline(items:)`.
- **Outline.** `astryx_component_outline(items:, label:, density:, active_id:, offset:, scroll_on_click:, from:, scroll_container:)` places its bar with CSS anchor positioning,
  so the server draws it in place.
  - `from:` lists only headings that have an id and text, as useOutlineFromDOM does.
- **Tokenizer.** Poetry's autocomplete chooses one value, so a multi-value field keeps its own listbox controller beside Poetry's popper.
  - Copy `astryx-component-tokenizer`, which copies the multi-selector.
  - Tokens are `astryx_component_token`.
  - The field catches the token's cancelable remove event, so focus returns to the input first.
- **Resize handle.** `astryx_component_resize_handle(controls: "<id>", ...)` sizes one existing element in pixels, carries useResizable,
  and saves to `localStorage["astryx-resizable:<id>"]`.
  - `poetry_resizable` shares its own panels in percentages and cannot.
- **Scrollable area.** The viewport always carries its role and `aria-label`, and is a tab stop whenever a requested axis overflows, even while it holds controls (useScrollableArea).
  - The layout parts follow a different hook (useScrollRegionProps) and their own port's rule. Do not copy one rule into the other.
- **Twins of this batch.**
  - `component-richtext-rich-text-editor-toolbar` is `editor.with_toolbar(label:, size:, link:)` (with `heading_levels:` and `new_tab_links:` on the editor).
  - `component-richtext-rich-text-editor-auto-link-plugin` is `auto_link: true`.
  - Skip both as twins of `astryx-component-richtext-rich-text-editor`.
- **Parts that are re-exports.** Check every prop and behaviour of a part against its landed parent's call.
  - A part that adds something becomes a fix to the parent, done in one checkout and reviewed under the parent's name. The part then skips as a twin, naming the call.
  - A behaviour in doubt is a probe check first (segmented-control-item's Tab stop failed that check).
- **Twins of this batch.**
  - `component-side-nav-item` and `-section` are twins of `astryx-component-side-nav`: `nav.item(...)` and `nav.section(...)`.
  - `component-side-nav-heading` is drawn by `nav.heading(heading:, href:, superheading:, superheading_href:, subheading:, subheading_href:, icon:, nav_icon:, end_content:, menu_size:)`.
  - `component-side-nav-collapse-button` is drawn by `nav.collapse_button(label:, size:) { icon }` inside the nav.
    Outside it, use `poetry_button(**Community::AstryxComponentSideNav::Component.collapse_button_options(controls:, label:, size:, collapsed:))`.
  - `component-selector-option` is the selector's option hash (`layout: :stacked | :inline`, `end_content:`) plus `value_layout: :label | :stacked | :inline`.
  - `component-segmented-control-item` is `control.item(value:, label:, icon:, label_hidden:, disabled:)`.
- **Track and skeleton fill.** The original's `--color-track` and `--color-skeleton` (`light-dark(#CCD3DB, #5A5E66)`) are `color-mix(in oklab, var(--foreground) 20%, var(--background))`,
  and 35% under `.dark`.
- **Slider.**
  - `astryx_component_slider` wraps `poetry_slider(thumb_alignment: :edge)` in the field port.
  - The value bubble is the thumb's `::after` reading `aria-valuetext`, so it is CSS only and follows every move.
  - Poetry's slider focuses its thumb by script on pointerdown, which Chrome counts as `:focus-visible`. The port marks press focus itself, so the ring and bubble show only for keyboard focus.
- **Selectable card.**
  - `astryx_component_selectable_card(label:, type: :checkbox | :radio, name:, value:, selected:, disabled:, variant:, elevation:, padding:)`
    stretches its real input transparent over the card, and the selected look reads `:checked`.
  - `variant:` takes any lowercase word, so a theme's own variant can set `--selectable-card-ring-color`.
  - The group item seats cards through `type:` and `name:`, and decides whether a disabled checked radio posts.
- **Skeleton.**
  - `restyles: skeleton`, with the stepped fade unlayered to beat `animate-pulse`.
  - The stagger is `astryx-component-skeleton-index-0` to `-23`, the radius is `-radius-none|0|1|2|3|4|rounded`, and each skeleton passes `"aria-hidden": "true"`.
- **A field with an end lane.** The box keeps the lane's room on every row.
  - A token below the first row may use that room, and a token's value is cut with an ellipsis, never dropped.
  - Probe this at 390px (power-search).
- **Composite value editors.** Render each editor control with its own landed port on the server into `<template>`s,
  and have the controller copy them in, so the browser never builds a control (power-search).
- **Roving focus and disabled items.** Poetry's toggle-group roving focus skips `data-disabled` items.
  - A disabled item that must keep the Tab stop, or start an arrow move, needs the port's own controller (segmented-control).
- **Stepper.** `astryx_component_stepper(active_step:, orientation:, label:, density:, indicator_position:, minimum_step_width:, collapsed_variant:, clickable:) { |stepper|
  stepper.step(label:, description:, status:, indicator:, icon:, disabled:, optional:, href:, end_content:, density:, index:) { content } }`.
  - `component-step` is a twin of `stepper.step(...)`.
  - The narrow form is a container query from the step count × `minimum_step_width` in a nonce'd `<style>`, with no measuring.
  - `clickable: true` dispatches a cancelable `community--astryx-component-stepper:step-click` with `{ index }`.
  - The unfilled bar is `--border`, because the source paints `--color-border` there, not `--color-track`.
- **Tab list.** `astryx_component_tab_list(value:, size:, layout:, divider:, full_bleed:, role:, overflow:, label:) { |list|
  list.tab(value:, label:, label_hidden:, href:, panel_id:, icon:, selected_icon:, disabled:) { end content }; list.menu(label:, options:) }`.
  - `component-tab` and `component-tab-menu` are twins of these calls.
  - It is its own markup, because `poetry_tabs` takes a title string only.
  - A disabled tab is not dimmed, as in the source.
  - In `role: :tablist` the controller shows and hides the `aria-controls` panels.
- **Stack item.** `astryx_component_stack_item(size: :static | :fill, cross_align_self:, scrollable:, as:, label:, role:)` is its own component and works in any stack.
  - Its scroll region is the layout parts' (useScrollRegionProps).
  - A caller `role:` gets no group and no stop.
- **Selectable card group.**
  `astryx_component_selectable_card_group(id:, label:, name:, type: :single | :multiple, value:, description:, label_hidden:, disabled:, orientation:) { |group| group.card(value:, label:, ...) { } }`.
  - It copies radio-list over the landed card.
  - The chosen radio posts natively under `name:`, and a disabled group's radios carry `form=""`.
- **Switch.** `astryx_component_switch(...)` is checkbox-input's shape around `poetry_switch`, the track and thumb restyled unlayered over its `cn-*` utilities.
  - `--color-background-gray`, the off track, is the foreground at 20% in light and 12% in dark.
  - Poetry's switch is a button, so Enter toggles it as well as Space.
- **Syntax theme.** `astryx_component_syntax_theme(theme: :one_dark_pro | ... | { name:, tokens: { keyword: "#..", string: ["#light", "#dark"] } }) { code blocks }`
  writes the code-block restyle's `--astryx-component-code-block-*` properties.
  - They go unlayered on `[data-slot="code-block"]` inside its wrapper. A theme over a restyle that declares its own properties on the element must target the element, because inherited values lose.
- **Providers that render a wrapper.** A provider whose wrapper sets tokens that no landed port sets is a component (syntax-theme), not a skip.
  - Only a provider that renders nothing, or whose tokens a landed port already writes (media-theme), is skipped.
- **Table cell.** TableCell's `contextMenuActions` is filled by the table plugins (sortable, row expansion). The hook ports bring it, not the cell twin.
- **Side nav.** An outside collapse button (`collapse_button_options(controls:)`) is hidden while its nav is not collapsible,
  and in an app shell's phone form (CSS per breakpoint, plus the nav's controller for a button outside the shell).
- **Selector.** An option hash takes `value_icon: false`: the row keeps its icon and the trigger shows none, for the renderOption-only icons of SelectorOption examples.
- **Toast.**
  - `restyles: toast`, scoped on the toaster: `poetry_toaster(class: "astryx-component-toast astryx-component-button", position: :"bottom-right", limit: 5, hotkey: "F6")`,
    or on a wrapper for toasts at rest.
  - info is `:default` and `:info`: the inverted card, `--foreground` with `--background` text, no icon.
  - error is `:destructive`. In light it is deepened to `oklch(from var(--destructive) calc(l * 0.8) c h)` for the original's error-inverted; in dark it is the plain token with the page's dark text.
  - success, warning and loading keep the inverted card with Poetry's icon.
  - The restyle draws the `toast-action`, `toast-close` and `toast-trigger` buttons itself.
  - Errors pass `duration: 0`.
- **Thumbnail.**
  - `astryx_component_thumbnail(src:, alt:, label:, loading:, disabled:, show_remove_on:, button:, href:, open_attributes:, removable:)`.
  - `open_attributes: lightbox.trigger_attributes(i)` opens a lightbox with no script.
  - `removable:` dispatches a cancelable `:remove` and, uncancelled, takes the thumbnail away (the token's pattern).
  - A label's tooltip also opens on keyboard focus inside it.
- **Text area.**
  - `astryx_component_text_area(..., rows:, max_length:, html_max_length:)` is text-input's field and box with its own `<textarea>`,
    because `poetry_textarea` cannot carry readonly, aria-disabled, maxlength or the field's aria, and grows with its content.
  - The counter sits inside the box at its bottom end. 80% only times the polite "N characters remaining".
  - Past the limit the counter turns the error colour with the warning mark, and the textarea is `aria-invalid` with no error edge.
- **Timer.**
  - `astryx_component_timer(start_time:, time_format: :elapsed | :clock, type:, size:, color:, weight:, now:, live:)` is a `<time>` wearing the text port's class.
  - A demo's timers pass `now:`, `start_time:` and `live: false`. The probe clones a live `<template>`.
- **Clock values in demos.** An example that starts from `Date.now() - N` takes N as written. A picture of the running page shows N plus the seconds since load.
- **Table header cell.** Its keyboard-focus cut-heading tooltip (`useCutTextOnKeyboardFocus`) opens only on focus inside the cell,
  which only a sortable header's control gives, so the sortable hook port carries it.
- **Table selection toolbar.** Hold it until `hook-use-table-selection-state` lands.
  - It is `astryx_component_toolbar(size: :sm, variant: :muted, label: "Bulk actions")` with end content:
    the "{count} selected" count, announced politely, and a ghost "Unselect All" button.
  - It renders nothing while nothing is selected.
- **Selectable card.** Replace the group's `form=""` extension: the card takes `detached: true` (it renders `form=""`), and `group.card` sets it and refuses it from the host.
- **Templates are blocks.** Copy `astryx-template-ai-chat`.
  - **Files.** `type: registry:block`: one partial, `app/views/blocks/_astryx_template_<name>.html.erb`, with no component, examples or showcases.
    - It opens with its `poetry:block` comment, then the "Adapted from" comment naming the template's page.tsx.
    - Then comes one `<% %>` block of sample data the host edits in place: the words, the documents, the rows as plain hashes, the toast words and the URLs.
  - **Locals** are only what a page needs to render the block twice: `id:`, which prefixes every DOM id and saved key.
  - **Composition.** Compose the landed ports through their helpers, and never redraw one.
    - A restyle goes on by its scope class on the block's root, or by `content_class:` where Poetry moves a panel to body.
    - `registryDependencies` names every helper called and every restyle class worn.
    - Repeated markup is a lambda in the data block.
    - A builder a port yields (the more menu's) is filled inside a lambda, because `poetry:check` reads `menu.with_group` written in the template as a slot of the port.
  - **The page's CSS** goes in `css:`, scoped to the block's class.
    - Its container query keeps the original's breakpoint, measured on the block itself (`container-type: inline-size`, the container name prefixed by the item name).
  - **Height.** The page's `100dvh` root is `h-full`.
    - The demo frames the block at a fixed height (`h-[640px] overflow-hidden rounded-xl border`), and renders once what a page owns, such as `poetry_toaster`.
  - **Landmarks** are a section's: no `role="main"`, and a visually hidden h1 becomes an h2. The docs say to put the block inside the page's main.
  - **The controller** handles only what changes in the browser, and reads its words from server-written values.
  - **Demo actions** keep the original's toasts and words:
    - a form posts to a URL local at the top, and while it is nil the controller shows the demo toast;
    - a button carries a `data-action` the host replaces;
    - a menu row carries a plain data attribute read from `poetry:menu:select`, never a `data-action`, which replaces the row's wiring;
    - toasts are `<template>`s in the block, stamped with `poetry:toaster:stamp`, and a repeat of one kind replaces it (`uniqueID`).
  - **Fixed values stay fixed**, e.g. `Time.zone.parse` with `time_format: :time`.
- **A popper in a modal dialog.** A dropdown menu, tooltip or popover inside a modal `poetry_dialog` portals behind it,
  so its root names the dialog with `data-poetry-portal-container`.
  - A controller also holds back the dialog's `cancel` for the Escape that just closed the menu.
  - The template and the top nav both do this.
- **Top nav menus.** Replace the "Navigation set" line "`component-top-nav-item` and `component-top-nav-heading` are twins", and drop "its opening on hover" from the heading menu's left-outs.
  - The calls:
    - `nav.menu(label:, items: [{ title:, description:, icon:, href:, close_on_select: }], delay: 150, hide_delay: 200)` is Poetry's dropdown in the dropdown restyle, non-modal;
    - `nav.mega_menu(label:, delay: 150, hide_delay: 250) { |menu| menu.item(title:, description:, icon:, href:);
      menu.with_featured { menu.featured_card(title:, description:, image:, image_alt:, link_label:, link_href:) { } } }`
      is Poetry's popover anchored to the whole nav, a `role="group"` inside;
    - `with_heading(..., end_content:)`, whose menu now opens on hover and is non-modal;
    - `nav.item(..., body:)`, the original's `children`.
  - The six TopNav parts are twins of these calls.
  - The top nav's controller carries useMenuHover: the show and hide delays, no reopen within 300ms, a click within 500ms confirming a hover-open,
    pickCloses by pointer type, focus back to the trigger, and `:open-change` with `{ open }`.
  - Another hover-opened menu copies it.
- **Transfer list.**
  - `astryx_component_transfer_list(id:, name:, label:, options: [{ value:, label:, description:, group:, transfer_disabled:, disabled_message: }],
    value:, search:, select_all:, clear:, disabled:, row_attributes:, ...) { |option| row content }`.
  - Both panels draw every row on the server, and a move flips `hidden`.
  - `:change` carries `{ value }`, and a `--value` command sets the value.
  - Inside the complex selector, a control with `selector.apply_attributes` commits through the selector's choose event, as comma-joined values (`trigger_label: "%{count} selected"`).
  - Reorder waits for hook-create-reorderable.
    `row_attributes:` and each row's `data-astryx-component-transfer-list-row` and `-side` are its seat.
  - TransferListSelector composes this with the complex selector.
- **Toggle button.**
  - `restyles: toggle`, scoped `.astryx-component-toggle-button`: the button restyle's ghost, with pressed as the 10% foreground.
  - The label is `span.astryx-component-toggle-button-label` with `data-text`, which keeps the semibold width.
  - The icons wear `-icon` and `-pressed-icon`. Icon-only is a toggle with no label span.
  - Its selectors also match `[data-slot="tooltip-trigger"][aria-pressed]`, above the button restyle's specificity.
- **A demo import that imports the item.** An example that uses a later item which itself imports this one
  (ToggleButtonGroup in toggle-button's label example) is left out of the demo.
  - It does not hold the item, because that would be a cycle.
- **No preview on the page.** TransferList and TransferListSelector have none, so their look comes from the source.
- **A restyle's fix proves its dependents.** Replace "A restyle's fix proves no dependents":
  blocks and components now name restyles under `registryDependencies`, so `--refresh` of `astryx-component-button` proves about 24 items (26 minutes).
  - Still prove by hand the items whose demos only wear the scope class (toggle-button).
- **Template pictures.** Every template source draws grey placeholder SVG data URIs where the docs site shows photos.
  - Keep them as the data block's image locals; a port's screenshot then shows grey frames, which the review accepts.
- **The template preview shows the page's first screen only.** Brief what is below the fold from the source.
- **Field errors in the browser.** The field ports draw a status only on the server.
  - A template that validates in the browser renders each checked field a second time, with its error, in a `<template>`,
    and its controller copies the error parts onto the live field (checkout-wizard `#lay`, contact-form `graft()`).
  - This holds until the field ports grow a status seam.
- **A view switch read by CSS.** A panel that follows a landed control's choice reads its checked state with `:has()`, with no controller (course-detail's Self-paced/Cohort).
- **Charts in templates.** Use poetry-charts.
  - Series colours are the original's data values under `own-colors`, since `--chart-1..5` are all blue in Poetry's default theme.
  - A sparkline that runs from zero is `poetry_line_chart`, because `poetry_sparkline` scales to its own range.
- **Chat layout.** Replace the template's override line: `list_density:` (default `:balanced`, the original's ChatMessageList) and `list_gap:` set the rows.
  - `density:` sets only the dock's padding, the frosted layer and spacious's column.
  - The controller scrolls to the end after any dock resize while following.
- **Toggle button group.**
  - `astryx_component_toggle_button_group(label:, type: :single | :multiple, value:, size:, orientation:, disabled:) { |group| group.toggle(value:, label:, icon:, pressed_icon:, ...) }`
    is a `role="group"` of `poetry_toggle`s in the toggle-button restyle.
  - A single value clears on a re-press, and every toggle is a Tab stop.
  - `:change` carries `{ value }`.
  - The toggle-button demo can now take its left-out label example.
- **Transfer list selector.** `astryx_component_transfer_list_selector(id:, name:, label:, options:, value:, commit: :immediate | :staged, ...)`
  is the complex selector around the transfer list.
  - Its immediate commit writes the list's `applied` value and the trigger's text until the seat below lands.
- **Button triggers.** `astryx-component-button` now matches `toast-trigger` too, through `:where([data-slot="toast-trigger"][data-variant]:not([aria-pressed]))`,
  and every trigger match carries `:not([aria-pressed])` (date-picker's excepted, which cannot hold a toggle).
  - The toast restyle no longer draws its trigger: a `poetry_toast_trigger` needs `astryx-component-button` on it or an ancestor.
  - Replace the Toast bullet's "The restyle draws the `toast-action`, `toast-close` and `toast-trigger` buttons itself" with `toast-action` and `toast-close` only.
- **Headings in templates.** Settle one rule. Course-detail, contact-form and centered-hero keep the visible h1. Ai-chat-landing made its visible h1 an h2, and classic-gallery reads its h1 as level 2.
- **Field status seam** (replaces "Field errors in the browser"):
  - `astryx_component_field(..., live_status: true)` is the opt-in seam, passed through by text-input, selector and radio-list.
  - A host's controller writes `data-community--astryx-component-field-status-value` ("error", "warning", "success" or "") and `-message-value` on the field's root.
  - The field then stamps its message box and the control's glyph from server-rendered `<template>`s, flips `data-status`, aria-invalid, aria-describedby and the edge, and announces the message.
  - A template that validates in the browser renders each field once (checkout-wizard, contact-form).
  - The seam does not yet reach text-area, the date and time inputs, number-input, multi-selector, typeahead, tokenizer, file-input, checkbox-list,
    complex-selector, input-group, slider, selectable-card-group, power-search or the rich-text editor.
- **Selector value from outside.** Use a `--value` command (the trigger takes `command`, with `commandfor` set to the selector's `id:`)
  or write `data-community--astryx-component-selector-value-value`.
  - Setting it updates the hidden field, the label and the chosen row, and dispatches nothing, as transfer-list's does.
  - The attribute follows every choice a person makes.
- **Complex selector, transfer list.** Replace the transfer-list-selector bullet's "Its immediate commit writes the list's `applied` value and the trigger's text until the seat below lands":
  - the complex selector's choose takes `{ value, label, close: false }` to commit without closing;
  - a transfer list inside the panel takes a choose carrying its own comma-joined values as its applied value;
  - transfer-list-selector commits through that, with no reach into either port.
- **Containers publish the layout insets.** Replace "No container yet publishes the original's `--layout-padding-outer-x/-y`" in "Layout and its parts":
  - card, section, dialog, alert-dialog, bottom-sheet and drawer set `--astryx-layout-padding-outer-x/-y` and `-inner-x/-y` from their own inline-start and block-start padding,
    and clear the own pair to `initial`;
  - a section publishes them from `padding:` only, not from its per-edge options;
  - a bottom sheet keeps its whole padding, not the 0px past its grab band.
- **Avatar.** The initials (or silhouette) are hidden while a photo, or `fallback_src:`'s photo, is not `hidden`. A port that layers a see-through photo adds nothing.
- **Lightbox.** Replace "The demo opens a gallery from plain image buttons until Thumbnail lands": the demo opens from `astryx_component_thumbnail(open_attributes: lightbox.trigger_attributes(i))`.
- **Form layout.** A horizontal row sets `align-items: start`, so a taller neighbour never moves a label. A template adds nothing.
- **Number input. `astryx_component_number_input(...) { |field| field.with_start_content("X") }` (or a block) puts any content in the start icon's 16px seat, muted and `aria-hidden`;
  `start_icon:` stays for a Lucide name. A template that draws axis letters uses it (canvas-editor), never CSS `content:`.**
- **Dashboards in templates** (copy astryx-template-dashboard-alert-rail):
  - each piece a filter changes is drawn once per state, with `data-<block>-when-<filter>="v1 v2"`, and flipped with the `hidden` ATTRIBUTE, never the property, which SVG lacks;
  - one `#choose` action hears `poetry:toggle-group:change` and `community--astryx-component-selector:change`;
  - a chart whose data a filter swaps is `poetry_*_chart(live: true, fit: true, animation_duration: 0)`, fed `poetry-chart:update` from server-written columns;
  - a live chart takes no `tick_formatter`, so the controller marks which category labels show and appends units after each `poetry--charts--live:updated` or `fit:fitted`;
  - a filter that changes only a line of text changes only that line (comparison, composition).
- **Panels that fold.** A template's end panel renders once in the layout's end slot,
  and a container query at the original's breakpoint folds it under the content by restyling the layout's row (alert-rail, detail-page).
  - Content that moves to a different place in the reading order when narrow (scorecard's narrative, documentation's outline) renders twice, one copy `display: none` by the container query.
  - Do that only when the copy holds no ids and no controls. Never use `order`.
- **Charts, more workarounds.** They extend "Charts in templates"; each is a Poetry gap in its review:
  - a horizontal bar chart draws no value axis: an HTML or SVG tick row laid on the gridlines (cohort-funnel, progress);
  - reference marks fail on horizontal and fit charts: an SVG overlay (progress);
  - `poetry_pie_chart` has no start angle: a CSS mirror plus mirrored tooltip anchors (progress);
  - `poetry_area_chart` always starts at zero: an offset series with a transparent ceiling (composition);
  - a tooltip has no seat for custom lines: the controller writes `chart-tooltip-name` and `-value` on show.
- **Code blocks before script.** A template whose original shows copy buttons only once script runs hides the code-block restyle's copy buttons until its controller connects
  (documentation-technical, documentation-design).
- **Field status seam** (replace its last line, "The seam does not yet reach ..."):
  - `live_status:` now also reaches text-area, number-input, date-input, time-input, date-time-input, multi-selector, checkbox-list, typeahead, tokenizer and file-input.
  - It does not yet reach checkbox-input, complex-selector, input-group, slider, selectable-card-group, power-search or the rich-text editor.
- **The seam meets a control's own rejection** (number-input, time-input, date-input, date-time-input and file-input):
  - The control's controller alone writes its input's aria-invalid and aria-describedby.
    It reads the host's status from the field root's two values with a MutationObserver.
  - The field still stamps the box, the glyph templates and the edge.
  - What shows follows the source's useEntryErrorReport. The rejection replaces a host warning, a success or an error with no message.
  - A host error with a message wins, by each source's precedence:
    - NumberInput and TimeInput: `always`;
    - DateInput: `withCallback`, which in a port means `live_status: true`;
    - FileInput: `status ?? validationError`, so any host status wins.
  - The edge stays red while either the host error or the rejection holds. Copy number-input's `#host()` and `#described()`.
- **Tooltip-variant status glyph.** It is drawn in the status colour at rest, on hover and on press.
  - Its size is the one the source passes to useInputStatusIcon: md (20px) by default; sm (16px) for Selector, MultiSelector and ComplexSelector.
  - Copy the unlayered rules from number-input (md) or multi-selector (sm). A control box's own button colour beats a rule without the `-box` class.
- **Selector value from outside** (add): a value written to the attribute before the controller connects also shows. `connect()` applies it through the same path, with no event.
- **Code block** (replace "Copy is drawn by the restyle ..."):
  - An opt-in controller on the element wearing the scope class gives Copy the original's name, tooltip and post-click words: `data-controller="community--astryx-component-code-block"`.
  - The host passes `copied` and `failed` values, and one `parts` `<template>` holding `poetry_tooltip` (whose text is "Copy code") and `poetry_icon(name: :x)`.
  - Without the controller, Copy is Poetry's.
- **Overlays.** dialog, alert-dialog, bottom-sheet and drawer clear `--astryx-component-section-propagated` on the panel root, as the original's overlayPaddingReset does.
- **Icon buttons in templates.** The original's Button shows a tooltip only when the page passes `tooltip`, and IconButton adds none.
  - A template's icon-only buttons get a tooltip (canvas-editor's `tip_button`) only where its source passes one.
- **Wizards** (copy astryx-template-form-wizard and its "For the family" notes):
  - every step's panel and field is drawn once;
  - one rule set drives Next, the stepper's error status and the review;
  - there is no submit button, and Back on the first step is aria-disabled.
  - Until the stepper has a seam, a step's status or look changes by copying from server-rendered stepper copies in `<template>`s.
    Copy form-wizard's `#blockStep` for status, or form-wizard-inline's `#paint` for the spinner, check or error.
- **A template built on a fix of the same batch.** Move the fixed ports whole into the template's checkout:
  - copy the item, `tmp/ports`, `tmp/probes` and `tmp/upstream`;
  - restore the source checkout's item and pilot files to HEAD, and its `config/poetry_components.yml` and `config/controllers_manifest.json` only when no other item changed there;
  - name the moved ports in the template's first prove.
- **An inline dialog.** A template whose source renders `<Dialog isInline>` draws the panel in place, in its own CSS:
  the dialog port's surface, corner, shadow and header metrics, with no borrowed `dialog*` slots.
  - `poetry_dialog` has no inline form, which is a Poetry gap.
  - DialogHeader's close keeps its "Close" tooltip, and the docs say how to make the block a modal (form-wizard-dialog).
- **Phone pictures.** At a 390 window the pilot frames a demo about 300px wide, narrower than the original preview's 420 to 500px. Compare layout, not where text truncates.
- **Previews the templates page lacks.** `template-login` and `template-messaging-shell` have no preview on the templates page.
  - Shoot them at `https://astryx.atmeta.com/playground?template=<name>`, whose preview is an iframe.
  - A 2200px window gives a pane wider than 1024px.
  - `script/port_tools/astryx/shoot_play.rb` clicks inside the frame.
- **Standalone auth pages.** `--color-background-body` is the app shell's wash, `bg-muted dark:bg-background`, with the card on its card token (login, login-card, login-split).
- **A button that goes busy in the browser.** Poetry's busy markup is server-only.
  - A template copies it from a `poetry_button(loading: true)` model in a `<template>` and takes it back after (login-card's `#setBusy`).
  - Copy login-card. Its siblings and its "For the family" notes cover the frame, the field failure and the toasts.
- **An `order` the original has.** A phone form that draws a control-holding panel first with the original's own `order: -1` (payment-form's summary) keeps it and says so:
  the original splits drawn and Tab order there too.
  - A copy with no ids and no controls still renders twice instead (login-split's cover).
- **Drag in templates.** This library drags on pointer events: 5px of travel, or a 500ms touch hold cancelled by 10px of movement,
  then a floating inert clone and a landing slot.
  - Move to rows are the keyboard path.
  - The probe dispatches PointerEvents.
  - Copy `astryx-template-kanban-board`, not cult-ui's native drag.
- **Toggles inside an overflow list.** Until the toggle group port seats host content, a template draws the group's root itself,
  wired to `community--astryx-component-toggle-button-group`, with `poetry_toggle`s in the toggle-button restyle as the list's items (library).
- **A width-dependent count.** An overflow count that differs between the phone and desktop frames fails the `saved` step.
  - Draw "+N" from a data attribute with the same words as the button's `aria-label` (library).
- **Fields in a narrow column.** Until `astryx-component-field` shrinks its control column, a template whose field can show a status in a narrow card
  carries `[data-slot="astryx-component-field-control"] { min-width: 0; }` scoped to its class
  (login-card, login-sso; earlier form-two-column, ide, canvas-editor and checkout-wizard).
  - Without it, the status glyph pushes the field past its neighbours at 390.
- **A block on the app shell.** The app shell renders its own `<main>` and skip link, so a block on it is a page's whole body.
  - A panel that becomes a drawer below a width moves one holder into `poetry_drawer` and back on the dialog's `close` (messaging-shell).
- **Table hooks come with the template.** The plan never ports `hook-use-table-*`.
  - A template that sorts, selects or expands rows carries the hook through `astryx_component_table`'s seams (a heading as markup, `table.custom_row`, `table.row_attributes`)
    in its own self-contained controller methods.
  - Copy table-collapsible for sort and expansion, and table for selection and the selection-toolbar stand-in
    (`astryx_component_toolbar(size: :sm, variant: :muted, label: "Bulk actions")`, shown only with a selection).
  - The heading is named by its Sort button and `aria-sort` is written by the controller, because the table port cannot put attributes on a `<th>`.
- **A row holding an open menu or disclosure** turns grey, because Poetry's `has-aria-expanded:bg-muted/50` beats the table's layered row fill.
  - Until the table fix, a template repeats the table's fill outside the layer (table-collapsible, table).
- **Phone bar on the app shell.** The source's TopNav mobile bar is one nowrap row:
  the heading yields first (`flex: 0 1 auto; min-width: 0`, its text cut with an ellipsis), and the end content and the toggle keep their width.
  - A fluid search there narrows instead (shell-nav).
  - Until the app-shell fix, a template carries the rule in a `@media (width < 768px)` block in `@layer base`.
- **Hidden-until-hover row controls** follow useContainerReveal: `position: absolute` and opacity 0 at rest, still in the tab order;
  shown on `:hover` under `(hover: hover)`, `:focus-within`, `(pointer: coarse)`, and while the row's menu trigger is `aria-expanded` (`:has()`, no script).
  - Keep the hidden control inside the row's box, or it widens the scroller (shell-side-nav).
- **One confirm for many rows.** A template whose rows each open an alert dialog with the row's name (useImperativeAlertDialog) renders one `poetry_alert_dialog`.
  - The controller writes the title and opens it a tick after `poetry:menu:closed`, so focus returns to the row's trigger (shell-side-nav, table).
- **A dialog template's navigation that changes form when narrow** (side nav to a tab strip) renders both with distinct ids, one `display: none` by the container query.
  - The panels render once (settings-dialog, settings).
  - The "renders twice only with no ids and no controls" rule is for content copies, not for two different navigations.
- **Table** (replaces "Table hooks come with the template" and "A row holding an open menu or disclosure"):
  - **Sort:** `astryx_component_table` sorts with `table.column(..., sortable:, sort_value:)` and `sort:`, `allow_unsorted:` and `multi_sort:`.
    The server sorts the first paint, and `aria-sort` sits on the `<th>`.
  - **Selection:** `selection: true`, `selected:`, `selectable:`, `selection_highlight:` and `row_label:`.
  - **Expansion:** `table.expanded_row(predicate) { }` and `expanded:`.
  - **Attributes:** `header_attributes:` reaches a `<th>`, and every body `<td>` carries `data-column-key`.
  - **Events and commands:** the root dispatches `community--astryx-component-table:sort-change`, `:selection-change` and `:expansion-change`,
    and answers `commandfor` commands: `--clear-selection`, `--select-all`, `--expand-all`, `--collapse-all`, `--sort` and `--resort`.
  - **Row fill:** it beats Poetry's open-disclosure tint.
  - **What a template does:** it uses these and never draws a sort heading, box column or chevron column.
    Still the template's own: grouped rows, tree rows, sticky columns, filtering, row status and column resize.
- **Table selection toolbar** (replaces the hold bullet):
  `astryx_component_table_selection_toolbar(table:, selected_count:, label:, clear_label:, count_label:) { |toolbar| toolbar.with_start_content { } }`.
  - It reads the table from outside: the table's `selection-change` heard on the document and matched by id, and `data-selected-count` on connect.
  - Unselect All is a `commandfor` button.
  - A template with a bulk bar composes it.
- **Tree rows on the table** (table-tree):
  - Every entry goes in depth first, with closed rows `hidden`.
  - The tree cell comes through `row_attributes`.
  - Folders sort first through a `"0 "`/`"1 "` prefix on `sort_value:`.
  - After `sort-change`, each folder's entries go back under it in the order the table chose. Unsorted is `data-row-order`.
- **Rows a filter hides** (page): `hidden`, then re-stripe with `:nth-child(even of :not([hidden]))`.
  - Until select-all skips hidden rows, a page whose selection must ignore them moves them to a hidden holder table (filter).
- **Columns that come and go** (comparison):
  - Declare every column, and keep off-screen cells in a hidden store that the controller moves in and out.
  - Set the width floor per visible count in a nonce'd style, and the group rows' `colspan` to the visible count.
- **`--color-background-blue`**, the selected-folder and best-in-row wash, is `--info` at 20%. It is not accent-muted, which is grey in Poetry's default theme (tree, comparison).
- **`SizeProvider`** (`@astryxdesign/core/SizeContext`) is a context with no markup: pass the size to each control (tree).
- **A fix that later items in the same batch build on.**
  - Run the fix alone in one checkout.
  - Once it is reviewed, copy it whole into the other checkouts, keeping the source's copy:
    its item folder and its `tmp/ports`, `tmp/probes` and `tmp/upstream` folders.
  - In each target, the orchestrator starts `script/prove --refresh --jobs 1 <fix>` detached and notes its PID.
  - The template worker is launched at once and waits on that PID before `port_start`. It never names the fix in its own proves.
- **Prove a fix with many dependents with `--jobs 1`.**
  - With several demos in the browser at once, ai-chat's stack item had not measured its overflow before axe ran, and failed scrollable-region-focusable twice.
  - One demo at a time passed every step in the same 15 minutes.
- **Template comments are not the code.** A template page's header comment, or a state it declares, can describe what the v0.7.22 code does not do:
  - table-tree's `aria-level`;
  - table-page's checklist and numeric filters;
  - table-grouped's filter bar, whose `powerSearchFilters` and `search` are never applied.
  Briefs and ports follow the code and the running original. A port adds no behaviour the original lacks, even when its docs line promises it.
- **Many groupings of the same rows** (table-grouped): draw each row once, and move rows into the chosen grouping's order.
  - Drawing each grouping once (the dashboards rule) cost 2.9MB for five groupings of 30 rich rows, and timed out the shots step.
- **An original that drops its nav on a phone with no toggle** passes `mobile_nav: false` to the app shell, and hides the centre links below 768px (theme-showcase).
- **Previews the templates page lacks:** add `template-theme-showcase` (`script/port_tools/astryx/shoot_play.rb theme-showcase`).
- **Field status seam** (extend "The seam does not yet reach ..."): `live_status:` now also reaches checkbox-input.
  - Its root carries the field's controller and templates itself, since the port draws its own row.
  - No error edge is painted, as the original's.
- **Field:** the control column has `min-width: 0` in the port. Replace "Fields in a narrow column": a template no longer carries `[data-slot="astryx-component-field-control"] { min-width: 0; }`.
- **Number input** (add): the root's `-min-value`, `-max-value` and `-disabled-value` are live seams;
  writing one moves `aria-valuemin`/`-max`, the steppers, the clamp and the whole disabled look.
  - `fraction_digits:` keeps fixed decimals ("$19.00").
  - `width:` sizes the field (a length or pixels) through a nonce'd style.
- **File input** (add): `data-community--astryx-component-file-input-placeholder-value` rewrites the prompt while no file is chosen.
- **Checkbox list** (add): `label_lines:` and `description_lines:` on the list are row defaults; a row's own value wins.
- **Text input** (add): `input_attributes:` puts a host's attributes on the `<input>` (role, aria-autocomplete, -controls, -expanded, -activedescendant).
  - The port's own keys win; `aria-describedby`, class, `data-controller` and `data-action` join.
- **Dropdown menu** (add): a sized trigger's panel takes `astryx-component-dropdown-menu-sm` or `-lg` through `content_class:`, and so does every `with_sub`.
  - A plain rule between groups is `with_separator(class: "astryx-component-dropdown-menu-plain-divider")`.
  - more-menu's `size:` sets the panel class itself and takes `content_class:`.
- **Command palette** (add): with `id:`, its root is `<id>-palette` and answers `command` events `--open`, `--close` and `--toggle`.
  - `<button command="--open" commandfor="<id>-palette">` needs no script, and a controller dispatches the event with its source.
  - Never reach Poetry's dialog controller.
- **Side nav** (replace the resize-handle stand-in pattern): `resizable: true | { default_width:, min_width:, max_width:, auto_save_id: }` composes the resize handle inside the nav,
  with id `<nav id>-handle`.
  - The width is saved only with `auto_save_id:`, as the original's.
  - The handle hides in the rail; Enter, a double-click or a drag under 160px makes the rail; the drawer form takes the drawer's width.
  - Templates never compose a handle over a side nav.
- **App shell** (replace "Phone bar on the app shell"): the app shell carries the mobile bar's nowrap row, and a template adds nothing.
- **Top nav** (add): `nav.mega_menu(content_class:)` classes the panel that is moved to body; a block sizes its grid and featured card on that class, never through `:has()`.
- **Quick proof:** `ruby script/port_tools/quick_prove.rb NAME...` runs every `script/prove` step on the named items alone and writes no record.
  - Use it to iterate on a port with many dependents.
- **Table** (extends the batch-25 "Table" bullet; replaces "Rows a filter hides" and "Columns that come and go"):
  - Heading seats: `table.column(..., header_before:, header_after:, header_overlay:, header_below:)`:
    - a funnel trigger wears `astryx-component-table-heading-control`. The Sort button is named only by `aria-labelledby`.
  - `row_status: ->(row) { { color:, label: } }` draws the leading status column (`__rowStatus`) before the boxes.
  - `group_by:` (a key or a hash of groupings), `grouping:`, `group_order:`, `collapsed_groups:`, `table.group_header { |group, count, collapsed| }`:
    - `--toggle-group`, `--expand-groups`, `--collapse-groups`, `--group-by`
    - `:group-change`.
  - `sticky_columns: { start: [keys], end: [keys] }`, the edge shadow `--astryx-component-table-pin-shadow` (foreground 12% light, background 75% dark).
  - `row_filter: true` and `--filter` with the keys shown (`""` all); `:filter-change` `{ shown, count }`; `with_empty_state` shows when nothing is left.
  - `hidden_columns:` and `--hide-columns`; `:columns-change`; widths, floors, pinned offsets and `table.cell(colspan: :all)` follow.
  - Select-all and its mixed state read the rows shown:
    - its press (and `--select-all`) changes only the rows shown and keeps a hidden row's choice, as onSelectAll does
    - `--clear-selection` empties the selection. `--resort` dispatches `sort-change`. Stripes and the last-row rule skip hidden rows.
  - A template must not write `hidden` on rows of a `row_filter:` or `group_by:` table, nor move rows between groups.
- **Selector:**
  - Option `icon:` takes markup; `html_safe?` tells it from a Lucide name.
    Markup there must hold no tab stop, so an avatar passes `tooltip: false`.
  - `value_content:` is renderValue (follows every choice, `--value` and the value attribute).
  - `row_content:` is renderOption.
- **Multi selector:** `value_format:` (`%{count}`, `%{labels}`, `%{first}`, `%{rest}`) and
  `value_format_one:`, refilled on each choice.
- **Complex selector:** `choice_attributes(value:, label:, value_content:)`.
- **Tokenizer:** items take `color:` (the token's 11).
  - A script writes `data-community--astryx-component-tokenizer-value-value`
    (ids, or `{id,label,color}`) or sends `--value`, with no event.
- **Power search:** the same for its filters (`-value-value`, `--value`).
  - `-result-count-value` or `--result-count` sets the count.
  - `is_value_only_match_allowed: true` per operator allows value-only matches.
- **Stepper:** a script writes `data-astryx-component-stepper-status`, `-indicator` or `-disabled` on a step (or sends `--status`/`--indicator`):
  - `stepper.glyph(name) { }` declares a page's own glyphs. Replaces "Wizards"' "Until the stepper has a seam ..." line.
- **Tab list:** `controlled: true`: a press only dispatches `:change`; the page moves the value with `--value` or the value attribute.
- **Toggle button group:** `<%= group.toggle(...) %>` placed inside host markup (an overflow list's items) seats the toggle; replaces "Toggles inside an overflow list".
- **Overflow list:** `list.overflow_count(...)` draws its words from an attribute and names its button unless the host's `aria-label` does; replaces "A width-dependent count".
- **Progress bar:** a width class on the helper sizes it (its full width is in `@layer base`); a `min-w-*` still loses to its 48px minimum.
- **Selectable card:** at `padding: 0` its content fills the card.
- **Code block:** markdown's code blocks carry the opt-in copy controller (`copy_label:`, `copied_label:`, `copy_failed_label:`).
- **Overlays:** mobile-nav and lightbox clear `--astryx-component-section-propagated` too.
- **Copies between checkouts:** a template that adopts a fix made in another checkout gets the fixed port copied whole once it is reviewed.
  - In the target: `script/build_registry <port>` and `bin/rails g poetry:add ./public/r/<port>.json --force`, with no prove of the copy's dependents there.
  - Its final `--install` prove names only the ports edited there.
- **Copy:**
  - A restyle of a control: `astryx-component-button`.
  - A restyle whose trigger is a composed Button: `astryx-component-collapsible`.
  - A component with no Poetry equivalent: `astryx-component-theme` for options and safety. Its `<template>` refusal fixture is for the theme alone.

## Logos (@svgl)

676 items, each one product's logo as React SVG components. Settled by batch n10-svgl-00 (1password, github, nuxt-ui by hand, then checked against the generator).
Every item is written by `script/port_tools/svgl/generate.rb`, not by a worker:
`ruby script/port_tools/svgl/generate.rb CHECKOUT ITEM...` writes the whole folder, `--report` lists what it cannot carry.
A worker gets only an item the generator refuses.

- **Logos are portable**: every mark, colour and product name stays as svgl has it. The docs end "The logo is its owner's trademark."
- **Shape:** one component per item, no JavaScript, no css, no probe.
  - `svgl_<item>(size: 40, wordmark: false, theme: :auto, label: "<Product>", decorative: false, class:)`.
  - The root is a `span` (style `inline-flex max-w-full shrink-0 items-center`) with `role="img"` and `aria-label` = label, or `aria-hidden="true"` when decorative.
  - It holds one literal `<svg>` per drawing, each guarded in the template.
  - `size:` is the height in px; each svg's `width` is `width_for(<viewBox width>, <viewBox height>)`, so the proportions are the viewBox's.
  - The svgs carry `h-auto max-w-full`, so a wide wordmark shrinks with a narrow parent instead of widening the page.
  - `wordmark:` exists only when the item has both forms; `theme:` only when a form has light and dark drawings.
  - `own-colors` is the only trait. Title `<Product> logo` (the product's name from svgl's API, not the registry's slug).
- **Which file is which:** never from the file name (Light/Dark, Black/White, Icon/Logo, `LightWordmark`, `DarkLogo`, one file in both roles all occur).
  - svgl's API (`https://api.svgl.app`, which the generator fetches once into `tmp/port_tools/svgl/`) names each file: `route` is the **logo**, `wordmark` the **wordmark**.
  - Each is one URL (scheme `any`) or `{ light, dark }`.
  - A file is matched to its role by its name with case and punctuation stripped (`Icon1passwordLight` is `1password-light.svg`); all 676 match.
  - Two entries share a file (pycharm, jetbrains-pycharm): the entry whose title slugs to the item wins.
  - Light and dark naming one file, or a form with only one of the two, is `any`.
- **Light and dark:** `light` is the drawing for a light background (svgl shows it in light), `dark` the one for a dark background.
  - Under `theme: :auto` both are rendered, the light one `dark:hidden` and the dark one `hidden dark:block` (the classes kept literal in `SCHEME_CLASSES`).
  - `theme: :light`/`:dark` renders only that one, with no scheme class.
  - Poetry's dark variant is the `.dark` class, so a `dark` panel inside a light page draws the dark drawing too.
- **JSX to SVG** (the generator's rules, each refused when it does not hold):
  - `{...props}`, the original's `aria-*` and `role` dropped (the root names it).
  - Editor leftovers dropped with what is inside them:
    - `<metadata>`;
    - `sodipodi:*`/`rdf:*` elements;
    - `inkscape*`/`sodipodi*`/`sketch*` attributes;
    - `xmlns*` namespaces other than `xmlns` and `xmlns:xlink`.
  - An empty `<script />` (google-maps, litecoin) is dropped.
  - SVG's own camelCase attributes stay (`viewBox`, `gradientUnits`, `gradientTransform`, `preserveAspectRatio`, `stdDeviation`, `filterUnits`, `maskUnits`,
    `clipPathUnits`, `patternContentUnits`, `baseProfile`).
  - Presentation attributes are kebab-cased (`fillRule` to `fill-rule`, the attribute `clipPath` to `clip-path`, `stopColor`, `strokeWidth`, `colorInterpolationFilters`, `maskType`, ...).
  - Element names stay (`<clipPath>`, `<linearGradient>`).
  - `xmlnsXlink` is `xmlns:xlink`, `xlinkHref` `xlink:href`, `xmlSpace` `xml:space`. Any other attribute or element refuses the item.
  - A style object becomes presentation attributes, replacing an attribute of the same name, never a `style=` attribute
    (a strict CSP blocks those, and `poetry check` warns on a colour in one).
    - A key given twice keeps the last, as the object does (vite's `fill: "#863bff", fill: "color(display-p3 ...)"` is the p3 colour).
    - `mixBlendMode` becomes a Tailwind class (`mix-blend-soft-light`), `isolation: isolate` `isolate`.
    - On the root svg, box styles (width, height, display, flex, margins, max sizes) are dropped: the port sizes it.
    - Styles with no effect on a drawing are dropped at their inert values
      (`lineHeight`, `textAlign: start`, `whiteSpace: normal`, `fontVariant*: normal`, `transform: none`, Inkscape's font specification, ...).
  - **Ids:** every id becomes `<%= uid %>-<form>[-<scheme>]-<id>`, with `def uid = @uid ||= poetry_instance_id("<slot>")`,
    and every `url(#id)`, `href="#id"` and `xlink:href="#id"` follows.
    - Two logos on a page never share an id, and neither do the light and dark drawings of one: proven on 1password,
      where with the original's shared `id="a"` the visible dark drawing took the hidden light drawing's clip and drew unclipped.
    - A reference to an id the drawing lacks cannot stay (the load step fails a page naming an id that is not on it), so it is written as what the browser draws for it:
      - a missing paint server is `none` (alacritty's `stroke`);
      - a missing clip path is dropped, as if not given (paypal, openrouter, volta);
      - any other missing reference refuses the item.
  - Text, `<title>` and colours as they stand; an external `href`/`url()` or an `<image>` refuses the item.
- **Format:**
  - two-space indentation, one element per line;
  - the svg start tag as `data-slot`, `class`, `width`, `height`, the original's attributes in order, `aria-hidden="true" focusable="false"`;
  - childless elements self-closed.
  - Slots: the root's (Naming: `svgl-github`, `svgl1password`), then `-logo[-light|-dark]` and `-wordmark[-light|-dark]`.
  - Ruby is written tidy-clean (`[ "h-auto max-w-full", ... ]` with the spaces).
- **Demo:** two panels in a `flex w-full min-w-0 flex-col gap-4` column, each `flex min-w-0 flex-wrap items-center gap-6 rounded-xl border bg-background p-6 text-foreground`,
  the second with `dark` too, so the light screenshot shows both drawings.
  - Each panel: the logo, the logo at `size: 24`, and the wordmark when the item has both forms.
  - Preview: `default`, `small`, and `wordmark` when there is one.
- **Token map:** none.
  - The logo's colours are what the item is; only the demo's panels use tokens (`bg-background`, `text-foreground`, `border`).
  - A `currentColor` logo (langchain, zed, ...) takes the panel's `text-foreground`.
- **Motion:** none.
- **Traps met:**
  - The original's page shows each logo 40 px high in a 188 px card; the card narrows a wide wordmark on a desktop (nuxt-ui 158 px),
    the port draws it at its full width (206 px) and lets `max-w-full` shrink it only when the parent is narrower.
  - A square logo's width prints `40.0`: valid, left as is.
  - Without a `key:`, `poetry_instance_id` is random per render, so the ids change on every load; the saved step compares text, not ids, and passes.
- **Where a logo's colour comes from:** svgl.app's static SVG
  (the API's `route`/`wordmark` URL, fetched into `tmp/port_tools/svgl/static/<item>/` by `script/port_tools/svgl/fetch_static.rb`),
  not the registry's `.tsx`:
  svgl's converter dropped each SVG's `<style>` block, so shapes coloured by a class drew black, and in some it dropped the `<defs>` (gradients, clip paths, masks) as well.
  - `script/port_tools/svgl/generate.rb --colour LIST`:
    - pairs each listed drawing with its static by place in the tree (checked by geometry);
    - applies the stylesheet's class rules under the browser's precedence
      (the element's style beats a class rule, a class rule beats a presentation attribute, a group's class reaches its children by inheritance) as attributes;
    - and carries the lost `<defs>` through the generator's own rules.
  - The list is decided by rendering every drawing beside its static, with a colour metric that a black-for-colour swap cannot pass.
  - A drawing that renders as its static stays as it is: black (or `currentColor`) by design.
  - A static whose stylesheet changes with a scheme media query is refused, never guessed.
- **svgl's API has two broken URLs** (`https://svgl.applibrary/...` for soundcloud's and trpc's dark wordmarks): restore the slash.
- **An embedded PNG is carried** (replaces the section's last line and "an `<image>` refuses the item"):
  - An `<image>` whose href is a `data:image/png;base64` URI is written byte for byte.
  - developer-student-club and open-webui are nothing but their PNG, and powertoys draws its shadows with two.
  - A host whose content security policy refuses `data:` in `img-src` will not draw them.
- **Dark on dark is the original's:** a logo svgl serves as one drawing for both schemes keeps it (solidity black, disney navy on the dark panel; Open WebUI's PNG carries its own white disc).
- **Copy:** `svgl-github` (logo and wordmark, light and dark), `svgl-1password` (ids), `svgl-nuxt-ui` (one form, light and dark). But write with the generator.
- **The generator cannot write** `developer-student-club`, `open-webui` and `powertoys`: each embeds a PNG as a `data:` `<image>`.
  - A worker decides whether the drawing stands without it; the rule against bundled images says the PNG does not ship.

## One look over shadcn's primitives (@neobrutalism)

Settled by n10-neobrutalism-00 (button, accordion, saas-features) against
the originals on neobrutalism.dev.

- **Where the look is.** No registry item carries it. It lives in the site's `src/styling/globals.css` (ekmas/neobrutalism-components).
  - The `/r/styling/<palette>.json` items are theme files and are never ported.
  - Upstream removed dark mode on 2026-09-08; its last dark scheme is in globals.css at e55e9d09d2.
- **Carrier: tokens scoped by each item's class, not a theme.**
  - Each port's `css:` resolves host-settable `--neobrutalism-*` properties into private `--<name>-*` ones, with the same fallbacks in every port.
    It does so on the elements it paints (on a block's root).
  - A host repaints every port at once by setting the public names on `:root`, as the original's styling page does with its palettes.
  - Why not a theme:
    - Poetry's themes are whole-install cn-* stylesheets that Poetry ships, so a community item cannot add one, and no item may be invented to share one.
    - Mapping main onto `--primary` would paint the bright fills near-black under the default theme and repaint every primary button in the host.
  - Poetry gap: no community item can ship a theme or a token stylesheet that other items share. A neobrutalism Poetry theme would be the natural home for this map.
- **Token map.** Every item takes `own-colors`.

  | In the original | In the port (public name, fallback) |
  |---|---|
  | `--main` | `--neobrutalism-main`, `hsl(217 100% 66%)` |
  | `--main-foreground` | `--neobrutalism-main-foreground`, `oklch(0% 0 0)`. Text on any bright fill (main or a chart) uses it in both schemes, never `--foreground` |
  | `--background` (the page tint) | `--neobrutalism-background`, `light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))`, the last dark navy |
  | `--secondary-background` (white surfaces) | `--neobrutalism-secondary-background`, `var(--card)`, with `var(--foreground)` text |
  | `--border`, `--ring` and the shadow colour (the ink) | `--neobrutalism-border`, `var(--foreground)`: near-black in light, near-white in dark (black ink vanishes on Poetry's dark page) |
  | `border-2` | `--neobrutalism-border-width`, `2px`. The section rule `border-b-4` stays 4px |
  | `--border-radius` (`rounded-base`) | `--neobrutalism-border-radius`, `5px` |
  | `--box-shadow-x/y` (`shadow-shadow`, `translate-*-boxShadow*`) | `--neobrutalism-box-shadow-x` and `-y`, `4px`. The shadow is `x y 0 0 ink`, and reverse uses their negatives |
  | `--chart-1..5` | `--neobrutalism-chart-1..5`: `#5294ff #ff4d50 #facc00 #05e17a #7a83ff`, never Poetry's blue `--chart-N` |
  | `font-heading`, `font-base` | 700 and 500. The font family is the host's (the original's is DM Sans) |

- **Shapes.**
  - A `ui` primitive Poetry ships is a restyle: `type: registry:style`, `restyles: <component>`, scoped `.neobrutalism-<item>`, the look in `@layer base`.
    - Rules that must beat the component's own utilities go outside the layer:
      the transition, `outline-none`, the accordion trigger's `items-start` and transparent border, and a theme's `hover:underline`.
    - Every property the look depends on is set (radius, border, height, padding, size, weight, `text-transform`, `letter-spacing`, `translate`),
      so the look holds under lyra, sera, mira and the other Poetry themes.
  - `saas-*` sections are blocks: one partial with sample arrays at its top,
    and the look in the item's `css:` as a few scoped classes (`-box`, `-edge`, `-shadow`, `-fill-<token>`). A fill class sets its text colour too.
  - What a block builds on that has not landed is carried inline:
    - Poetry's `poetry_avatar`, `poetry_kbd`/`poetry_kbd_group` and `poetry_icon` with the look in the block's css;
    - the stars as inline SVGs of the sources' paths (the library's own MIT art), stroked with `vector-effect: non-scaling-stroke`.
  - Bar heights and similar data are literal arbitrary classes in the arrays, never a style attribute.
- **Button variants.** Poetry's list is closed:
  - default is `:default`;
  - neutral is `:secondary` and `:outline`, so Poetry composites that draw an outline button where the original draws neutral (the alert dialog's Cancel) take it;
  - noShadow and reverse are the classes `neobrutalism-button-no-shadow` and `neobrutalism-button-reverse` on the button;
  - ghost, link and destructive stay wholly Poetry's, sizes included, so the 24px ghost icon buttons inside Poetry's date picker and input groups keep their places;
  - the eight sizes match Poetry's by name: 32, 36, 40 and 44px, and squares.
  - The button matches astryx's trigger and alert-dialog slot list, so composed triggers keep the look.
- **Motion.**
  - Transitions are 150ms on `cubic-bezier(0.4,0,0.2,1)`, with no transition under reduced motion; the move itself still happens.
  - The hover slide (onto the shadow, and the reverse lift) applies only under `(hover: hover)`, never on a disabled control, and headless Chrome matches it, so probes can hover.
  - At rest a button sits at `translate: 0 0`, and an `:active` rule cancels the 1px press nudge that eight themes add.
  - The accordion keeps Poetry's 200ms height keyframes and chevron turn.
- **Defaults that differ.** The original's single accordion closes its open item: pass `collapsible: true`. Items sit 16px apart from outside: `class: "space-y-4"`.
- **Traps met.**
  - The original writes `border-2 border-b` on accordion items, which leaves a 1px foot: port it as measured.
    It beats the default theme's `last:border-b-0` on source order at equal specificity, since community CSS imports after the theme.
  - A ring drawn outside a trigger inside an `overflow-hidden` frame is clipped, so the original shows no keyboard focus on the accordion. Draw the ring inset.
  - `group-data-[size=sm]` on the original's avatar outranks an item's `text-[10px]`, so trust the page, which measures 12px.
  - Poetry's `rounded-*-sm` follows the theme radius, so the original's fixed 4px is `rounded-t-[0.25rem]`.
  - The site's docs pages put a sticky banner and header over the preview, and the 390 page lays out about 460px wide.
    - Shoot with `script/port_tools/neobrutalism/shoot.rb` (it hides fixed and sticky bars, takes `SELECTOR@N`, `hover:`, `click:`, `tab`, `shifttab` and `dump:` steps,
      and grows the window for tall sections).
    - Docs previews are `[role="tabpanel"]@N` (3 onwards are the examples in page order),
      and the SaaS sections are `https://www.neobrutalism.dev/templates/saas` with `#<section>`.
  - A window-keyed breakpoint (`min-[360px]:`) runs tighter in the 302px phone frame than on a real 390 page. That is the original's own query, not a fault to fix.
- **Twins:** every `n`-prefixed item (nbutton, ncard, ndialog, ninput, nlabel, nsheet, nskeleton, ntextarea, ntoggle, ntooltip)
  is served from the same file as its plain twin (`registry.json` lists one path for both).
  - Skip each as "twin of neobrutalism-<x>" with no worker.
- **Colours with no public name:** the original's raw colours (the destructive `bg-black text-white` of alert and bubble, the checkbox's invalid `red-500`)
  are private properties holding the original's value, `--<name>-destructive: oklch(0% 0 0)`.
  - No public `--neobrutalism-*` name is invented for them.
- **Outlines, not borders:** where the original draws `outline-2 outline-border` (avatar, avatar group count, checkbox), the port draws an outline too,
  so the box keeps its size and grouped avatars overlap on the outline.
  - Remove the theme's ring, border and `::after`.
- **Restyles that compose restyles:** a restyle applies inside its scope class,
  so a demo that shows landed restyles puts every scope class on its root (`neobrutalism-card neobrutalism-badge neobrutalism-button`).
  - A group restyle (button-group, later toggle-group and input-group) reaches the triggers inside Poetry's select, dropdown-menu and popover wrappers
    as well as its direct children.
  - It beats the button restyle's shadow, slide and press on specificity, with `!important` only where the original writes `!`.
- **Examples and demos:** each docs page's examples are in `src/examples/ui/<item>/*.tsx`.
  - The demo is built from the examples whose library imports have landed.
  - An example that needs an unlanded part (dropdown-menu, input, label, field, table, toggle-group) is left out and named in the notes, not held.
  - The one exception is a composed trigger, which may stand on Poetry's own popup.
- **`dark:` in the original's examples** follows the browser's colour scheme on the site, which has no dark mode.
  - The port's `dark:` follows Poetry's `.dark`, so an example's `dark:brightness-40` darkens the original's headless picture and not the port's light one.
- **Survey before briefs:** `bundle exec ruby script/port_tools/neobrutalism/survey.rb ITEM WIDTH`
  shoots every docs preview panel with the sticky bars hidden and prints each data-slot's computed fill, border, outline, radius, shadow, type, padding and gap.
- **Popup panels:** Poetry moves an open dropdown menu's or context menu's panel, and every submenu's panel, to the end of body.
  - The scope class reaches them only through `content_class:` (on the menu and on each `with_sub`) or on body.
  - The dialog's and alert dialog's `<dialog>` stays inside its root, so the demo root's class reaches the panel and its `::backdrop`.
  - Copy `neobrutalism-dropdown-menu` for a menu and `neobrutalism-dialog` for a modal.
- **Same UI as Poetry's:** an item whose source carries no classes (collapsible) is skipped as "same UI as Poetry's <Component>", with no worker,
  when its trigger is already in neobrutalism-button's slot list.
- **Charts:** a restyle of poetry-charts names `restyles: container` (the frame's shipped name);
  check_registry reaches it under `data-slot="chart"` since next-ten 86c84fa5.
  - Inside the scope neobrutalism-chart points Poetry's `--chart-1..5` at the palette;
    its private names end in `-color-N`, clear of the public `--neobrutalism-chart-N`.
  - A later chart item copies it.
- **A class an example puts on a part that takes none** (the alert dialog's black media): a modifier class on the panel through `content_class:` (`neobrutalism-alert-dialog-inverse`), in tokens.
- **An icon Poetry fixes in a component** (the carousel's chevrons): hide Poetry's svg and draw the original's icon as a 16px CSS mask in the text colour.
- **Survey for popups:** `script/port_tools/neobrutalism/open_shot.rb ITEM PANEL WIDTH OUT_BASE click:-|rclick:CSS [hover:CSS]`.
  It opens a docs preview's popup and writes the window's picture and every portal slot's computed look.
- **Popups, by component:**
  - poetry_select's open panel moves to body like the menus, so the scope reaches it only through `content_class:` on each select. Copy `neobrutalism-select`.
  - poetry_command_dialog keeps its `<dialog>` inside its `command-dialog` root like poetry_dialog.
    - Its rules sit under `[data-slot="command-dialog"]`, so neobrutalism-dialog never wins on that panel.
    - Copy `neobrutalism-command`.
- **Listbox focus on open:** Poetry focuses the first (or the chosen) option whenever a select's panel opens,
  while the original lights no row on a click open and lights the chosen row when it reopens.
  - Reset the plain `:focus` light, and light a row on `:focus-visible`, `[data-selected]:focus` and hover under `(hover: hover)`, as `neobrutalism-select` does.
- **Label and field stand-ins:** neobrutalism-label and neobrutalism-field have landed.
- **Popup demos at rest:** a popup restyle's demo is closed at rest; the probe and the dark and phone pictures show it open.
  - Where the original exports an inline form of the component (Command), the demo shows it inline as well, so the catalog screenshot shows the look.
- **Themes that force a corner:** six themes write `rounded-*!` on `cn-command-dialog`, so a square panel needs `!important`. Read each theme's rules for `!` before trusting the layer.
- **Popups, by component (add):**
  - poetry_hover_card's open panel moves to body, so it takes `content_class:` (copy `neobrutalism-hover-card`). Never give its trigger an `id:`: Poetry finds the panel from the generated trigger id.
  - poetry_drawer's `<dialog>` stays inside its root, so the root's class reaches the panel and its backdrop.
    - Its header and footer take no class, so per-drawer layout goes on the root as arbitrary variants.
    - The original shows a grab bar on every bottom panel, which the restyle draws as `::before` where Poetry renders no handle.
    - Copy `neobrutalism-drawer`.
- **App shells (new):** a sidebar item composes `poetry_sidebar` inside a bounded demo frame,
  with the container held `absolute` at the frame's height in place of the original's `static`.
  - A row that is a collapsible's, menu's or tooltip's trigger is matched by size and variant under any of those slots, so it beats neobrutalism-button.
  - The rail tooltip is a composed `poetry_tooltip(content_class: "neobrutalism-sidebar-tooltip")`.
  - Copy `neobrutalism-sidebar`.
- **Themes that hold text to one line:** every theme writes `whitespace-nowrap` on `cn-table-head` and `cn-table-cell`, and the original's cells wrap.
  - Set `white-space: normal`, as `neobrutalism-table` does.
  - Read each theme's `@apply` lines for wrapping before trusting a desktop picture.
- **A `ui` item with props and no Poetry twin** (image-card) is a component with options.
  - Its look is in the item's `css:` with the same private tokens and `own-colors`, and its required props are declared `required: true`.
  - Copy `neobrutalism-image-card`.
- **Provider re-exports** (direction) draw nothing and are skipped with no worker.
- **A restyle that reads no public property** (label) says so in its docs, in place of the repaint sentence.
- **Survey for popups (path):** `script/port_tools/neobrutalism/open_shot.rb` also takes a `type:TEXT` step.
  Its dump ends with `__focus` (the active element and whether it matches `:focus-visible`) and `__lit` (highlighted, selected and focus-visible elements).
- **Copy (add):**
  - a popup on body: `neobrutalism-hover-card`;
  - an edge panel: `neobrutalism-drawer`;
  - an app shell: `neobrutalism-sidebar`;
  - a table: `neobrutalism-table`;
  - a component with options: `neobrutalism-image-card`.
  - A demo that labels a control puts `neobrutalism-label` on its root and uses `poetry_label(for_id:)`.
  - A demo that uses Field parts puts `neobrutalism-field` on its root and composes Poetry's field family (`poetry_field`, `poetry_field_group`, `poetry_fieldset`, `poetry_field_separator`).
  - No stand-in is left. The original's choice card (a label wrapping a field) has no Poetry seam and stays out until one exists.
- **Forms (new):** the library's Form is a form-library adapter whose wiring is Poetry's form builder.
  - `neobrutalism-form` restyles the field as the builder renders it, put on the `form_with` itself.
  - It is self-contained: the form's label keeps the ink when invalid, where the field's turns red.
  - Its demo shows the invalid state server-side from an `ActiveModel::Model` record carrying an error, as `react-aria-css-form` does.
- **Motion in loops (new):** the 150ms transition rule is for state changes.
  - A loop (marquee) composes poetry-motion's component (`poetry_marquee`) and keeps its data-slots.
  - It runs at the original's pace through `duration:`.
  - Reduced motion and the pause control are poetry-motion's. The look is the item's css over its parts.
- **Popups, by component (add):**
  - poetry_menubar's panels, every menu's and every submenu's, move to body like the dropdown menu's. Pass `content_class:` on every `with_menu` and `with_sub`.
  - Poetry focuses the panel on a click open and lights no row, as the original does, so the dropdown menu's `:focus` light holds.
  - The menubar's separator is utilities (`h-px -mx-1 my-1`), so its rule sits outside the layer.
  - An open tooltip's panel moves to body too: a key inside it needs `content_class: "neobrutalism-kbd"`.
- **Keys (new):** `neobrutalism-kbd` is the library's key.
  - An item or block that shows `poetry_kbd` puts `neobrutalism-kbd` on its root and names it under `registryDependencies:`, not a kbd look of its own.
- **App templates (new):** a template of hash-routed pages (dashboard) is a block of its landing page only, inside the landed shell.
  - The other pages are left out, and their links stay anchors for a host's routes.
  - Figures are literals, printed once from the original's seeded data by a scratch script.
  - Where the catalog frame is narrower than the window the original was designed for, the page's column breakpoints key on the block's own width (a container query).
    The catalog picture then lays out as the original does at the same content width.
- **Charts in the original's pictures:** a headless picture catches mount-animated charts before their marks draw.
  - Read the chart source for the marks, and draw the finished state with `animate: false`.
- **Demo roots:** a capped demo column (`max-w-*`) also takes `mx-auto`, since the catalog frame is wider than the original's preview.
- **Review check:** before a verdict, compare the docs' repaint sentence with the public names the css reads (`grep -o 'var(--neobrutalism-[a-z0-9-]*'`).
- **Copy (add):**
  - a form: `neobrutalism-form`;
  - a menu bar: `neobrutalism-menubar`;
  - a group restyle over form parts: `neobrutalism-input-group`;
  - the field family: `neobrutalism-field`;
  - an app template: `neobrutalism-dashboard`;
  - a loop: `neobrutalism-marquee`;
  - a key: `neobrutalism-kbd`.
- **Stars (new):** s1 to s40 are the library's Stars, forty SVG shapes, one path each on a 200 by 200 viewBox. They are not sections and not pages.
  - Each is a component with options (`registry:component`): no css, no JavaScript, no probe, no `own-colors`.
    The svg is the root, `class:` and other attributes pass through Poetry's `root_attributes`, and the path is literal in the template.
  - The options are the original's props: `color:` (default `currentColor`), `size:` (wins over `width:`/`height:`), `stroke:`, `stroke_width:`, `path_class:`.
    `label:` names it; without it the star is `aria-hidden`.
  - A demo paints it in the library's colours
    by passing `var(--neobrutalism-main, hsl(217 100% 66%))` and `var(--neobrutalism-border, var(--foreground))` to `color:`/`stroke:`.
    poetry check accepts the fallback inside the string.
  - Copy `neobrutalism-s1`, and write s2 to s40 with a generator from it, never with workers.
- **Buttons Poetry re-slots (new):** a Poetry composite that renders Poetry's Button but overrides its data-slot is not reached by neobrutalism-button.
  - Examples are questionnaire-previous, -skip, -next and -submit, pagination-link, and message-scroller-button.
  - The composite's restyle draws the button look itself, value for value with neobrutalism-button's variant (default, noShadow, or the flat round neutral),
    at the original's size.
  - Find them with `grep -n 'slot' component.rb` before briefing.
- **Popups, by component (add):**
  - poetry_popover portals its open panel to body.
    - Pass `content_class:` with the popover's class and the scope classes of the restyles the panel holds (`neobrutalism-label neobrutalism-input`, `neobrutalism-field`).
    - Copy `neobrutalism-popover`.
  - poetry_navigation_menu keeps every panel inside the `<nav>`.
    - With `viewport: true` the panels are adopted into a positioner, popup and viewport shell that Poetry renders inside the nav.
    - The root's class reaches them, and there is no `content_class:`.
    - The original's shared popup is `viewport: true`.
    - The positioner takes `transition: none`, since the shots check refuses a panel that travels to its place.
    - Hover opens a panel. Copy `neobrutalism-navigation-menu`.
- **An example's own look (add):** an example's frame or row layout that the demo would otherwise paint with raw values
  becomes a modifier class in the item's namespace, named in the docs.
  - Examples: `neobrutalism-resizable-frame` and `-panel`, `neobrutalism-radio-group-rows`, `neobrutalism-navigation-menu-feature`.
- **A part with no class seam (add):** where Poetry gives a part no class and the restyle's rule must sit outside the layer,
  a per-instance custom property named for the port is the knob, as `--neobrutalism-message-scroller-gap` is.
  - The docs name it as that knob, never in the repaint sentence.
- **Copy (add):**
  - a popup on body holding form parts: `neobrutalism-popover`;
  - a navigation bar with panels: `neobrutalism-navigation-menu`;
  - a stepped composite whose buttons Poetry re-slots: `neobrutalism-questionnaire`;
  - a star (an svg component with options): `neobrutalism-s1`.
- **saas-shared (settled):** skip it, with no worker. Its parts are carried by each block that imports them, as neobrutalism-saas-features carries them:
  - SectionHeading and Eyebrow are markup plus the block's own `-eyebrow` class (paint-order stroke under fill, a 2.5px ink stroke, chart-3 fill);
  - DecorStar, SectionStars and StarSticker are the landed `neobrutalism_sN(...)` helpers with the block's classes and its 2px non-scaling ink stroke;
  - GRID_BACKGROUND is a class of the block.
- **A SaaS part a section renders with props** (email-capture) is a component with options (`registry:component`), not a block.
  - Its form posts to a required `url:` through `form_with`.
  - The original's client-only success state is a `submitted:` option the host renders after the post. Leave the client-side swap out and say so in the docs.
  - The scope classes of the restyles it composes sit on its own root (in `style.rb`), so a block that renders it needs none.
  - Copy `neobrutalism-saas-email-capture`.
- **Generated decoration** (the CTA's waves):
  - Port the original's generator to Ruby at the partial's top, with its exact 32-bit arithmetic, so a host can change the constants. Never write literal rows.
  - Dump the running original's elements before the brief (`script/port_tools/neobrutalism/cta_dump.rb`), and have the worker diff every row against the dump.
  - Colours are classes, never style attributes. Landed stars go inside `<symbol>`s.
  - Copy `neobrutalism-saas-cta`.
- **A block with a menu below a breakpoint** (navbar) uses a small controller of the item, not poetry_collapsible (see the gaps).
  - The controller flips `hidden`, `aria-expanded` and the button's name, closes on a panel link, and reapplies its state after a Turbo morph. The icon follows `aria-expanded` in css.
  - The probe branches on the menu button's visibility, and is run three times at 390 and three at desktop.
  - Copy `neobrutalism-saas-navbar`.
- **The "P" mark** of the navbar and the footer is each block's own classes (`-box`, `-fill-main`), the same values in both.
- **Restyles (add):**
  - **poetry_sheet:** its `<dialog>` stays in the root like the drawer's.
    Its close is Poetry's ghost Button re-slotted to `sheet-close`, drawn by the restyle as a bare 16px x. Copy `neobrutalism-sheet`.
  - **poetry_slider:** every demo slider takes `thumb_alignment: :edge` for the 20px thumb. Copy `neobrutalism-slider`.
  - **poetry_tabs:** the trigger rules sit outside the layer. A `neobrutalism-tabs-equal` modifier gives a set equal triggers. Copy `neobrutalism-tabs`.
  - **poetry_scroll_area:** inside `@supports selector(::-webkit-scrollbar)`, reset `scrollbar-width` and `scrollbar-color` to auto and draw the parts.
    The example's frame is the modifier `neobrutalism-scroll-area-frame`. Copy `neobrutalism-scroll-area`.
  - **poetry_skeleton:** the corner applies only where the use has no `rounded-*` class. Copy `neobrutalism-skeleton`.
- **Shooting SaaS sections:**
  - Use `script/port_tools/neobrutalism/shoot.rb` on `https://www.neobrutalism.dev/templates/saas`
    with selectors such as `header`, `section.bg-chart-3`, `section@9` (cta) and `footer`.
    It hides sticky bars except inside the selector, so the sticky navbar shows.
  - It also takes `type:TEXT` and `enter` steps, which shoot the email capture's submitted line.
  - `script/port_tools/neobrutalism/saas_ids.rb` lists the page's sections.
- **Stars in blocks (paint):** a landed star helper writes `fill="currentColor"` on its path, which beats a `fill:` inherited from the svg.
  - A block paints each star with a class that sets `color:` to its chart token.
  - It passes `path_class: "[vector-effect:non-scaling-stroke]"` and keeps the 2px ink stroke on `.<block>-star path`.
  - Copy `neobrutalism-saas-features` (fixed in this batch).
- **SaaS blocks with client state** (hero, product-tabs, pricing) take a small controller of the item in saas-navbar's shape: state on the server at rest, reapplied after a Turbo morph.
  - Switched texts carry both versions in the markup, computed from the sample array.
  - Data a bar or a meter shows is classes in the arrays (`col-start-N col-span-M`, `w-[64%]`, `h-[22%]`), switched by the controller.
  - Drag is native drag events. The probe dispatches them with one shared `DataTransfer` and reads the drop frame's computed style.
  - Copy `neobrutalism-saas-hero` (a board), `neobrutalism-saas-product-tabs` (autoplay tabs) or `neobrutalism-saas-pricing` (a switch).
- **poetry_tabs in a block:**
  - A trigger's rich markup passes as an html-safe `capture` for the title.
  - The list, trigger and panel are laid out by data-slot rules in the block's css, weighted over neobrutalism-tabs.
  - Autoplay moves through the tabs controller's `setValue`, and a person's pick (`poetry:tabs:change`) stops it.
  - Probe it under `script/probe --motion`.
- **Restyles (add):**
  - **poetry_toast:** the toaster takes the scope class; a toast at rest sits in a plain list.
    - The restyle draws three buttons Poetry re-slots:
      - `toast-action` (the flat noShadow);
      - `toast-close` (a bare 28px x);
      - `poetry_toast_trigger`'s `toast-trigger` (default and neutral, value for value with neobrutalism-button).
    - The collapsed stack comes from `--poetry-toast-index`, and it spreads on hover or focus-within.
    - A description-only toast is a title with `neobrutalism-toast-plain`.
    - Copy `neobrutalism-toast`.
  - **poetry_textarea:** `field-sizing: fixed`, an 80px minimum, vertical resize, and a red-500 invalid border as a private property. Copy `neobrutalism-textarea`.
- **Loops in SaaS blocks:** each row is a `poetry_marquee` (the second row of a pair takes `direction: :right`) at the original's `duration:`.
  - Keep the pause control, in flow under each row or in the band's corner.
  - The logo row does not pause on hover, as the original does not.
  - Copy `neobrutalism-saas-logos` (one row) or `neobrutalism-saas-testimonials` (two rows).
- **Same UI as Poetry's (add):** spinner. Its `size-4 animate-spin` loader is Poetry's Spinner with the same glyph path.
- **poetry_card slot order:** Poetry renders content before footer.
  - Where the original puts a footer between header and content (pricing), put the footer's markup in the content slot and the content's in the footer,
    so the page reads in the original's order.
- **Shooting SaaS sections (add):**
  - The sections are `section@0` (hero), `section@1` (logos), `section#features`, `section#product`, `section@4` (how-it-works), `section.bg-chart-3` (stats),
    `section#pricing`, `section@7` (testimonials), `section#faq` and `section@9` (cta).
  - `script/port_tools/neobrutalism/shoot_all.rb` shoots them with their states:
    pricing monthly, an FAQ item open, the product tabs' views and autoplay, the hero after moves and a new issue, and toasts open, three collapsed and hovered.
- **A page of sections** (saas-landing) is a block of one partial.
  - It renders each landed section block by its partial path, `render "blocks/neobrutalism_saas_<section>"`, in the original's order, and a component part by its helper.
  - It never copies a section's markup, arrays or css.
  - It names each section block under `registryDependencies:`. A component a section renders, such as email-capture, comes in through that section's own list.
  - It passes a local only where a partial reads `local_assigns`.
  - Its own css is only the page root: the tint, the text and weight 500. `min-h-screen` is dropped.
  - Copy `neobrutalism-saas-landing`.
- **Demos taller than the catalog's ceiling:** the saved step refuses a demo over 6000px.
  - A whole page runs 8600px at desktop and 12800px on the phone, so its demo frames the partial in a scroller of a window's height:
    `h-[800px] overflow-y-auto`, `tabindex="0"`, `role="region"` and a name.
  - The sticky bar then sticks to the frame, and anchors scroll it.
  - The partial itself has no frame.
- **In-page anchors and Turbo:** under Turbo 8.0.23 a same-page `#link` can become a visit that fetches the page again and resets client state.
  - A page of stateful blocks takes `data-turbo="false"` on its root until its navbar's links carry it (see the fix above).
- **One look for a control and its group's items:** Poetry's toggle-group items carry the Toggle style under `data-slot="toggle-group-item"`.
  - The toggle restyle matches both slots in one `:is()` list.
  - The group restyle draws no item look.
    - It adds the gap and orientation layout and the `spacing: 0` chain (8px padding, square inner corners, dropped left or top borders, the focused item raised).
    - That chain sits outside the layer, because the themes key their chains on the group.
  - It names `neobrutalism-toggle` under `registryDependencies:` because the original lists ntoggle, toggle's twin. Its items are direct children, so it has no wrapper to reach through.
  - Copy `neobrutalism-toggle` and `neobrutalism-toggle-group`.
- **Themes that pad by icon position:** seven themes pad a sized control through `:has(> svg:first-child)` and `:has(> svg:last-child)`, at specificity (0,2,1).
  - That beats a restyle rule of class plus slot, (0,2,0), in the same base layer.
  - Key every size's padding on `[data-size="..."]`.
  - The pilot runs only the default theme, which has no such rule, so no prove shows it: read the theme rules.
- **poetry_tooltip:**
  - Every tooltip passes `content_class: "neobrutalism-tooltip"`, adding `neobrutalism-kbd` when it holds a key, and `side_offset: 4`. Poetry's default is 0, because its arrow fills the gap.
  - The restyle hides `[data-slot="tooltip-arrow"]`.
  - The panel's fill, text and `max-width: none` sit outside the layer, since Poetry's own utilities on the panel (`bg-foreground text-background max-w-xs`) beat it.
  - A trigger round a disabled control is a composed span: `with_trigger(compose: true) { |wiring| tag.span(**wiring) { ... } }`.
  - Copy `neobrutalism-tooltip`.
- **Copy:** add "a restyle of one form control: `neobrutalism-checkbox` (switch, input and progress followed it)".
- **Copy:**
  - a restyle of a control: `neobrutalism-button`;
  - a restyle of a composite: `neobrutalism-accordion`;
  - a landing section: `neobrutalism-saas-features`.

## Glass controls over one WebGL2 engine (@liquid-glass)

Settled by n10-liquid-glass-00 (the core, button, checkbox) against the running originals on liquidglass.onemorethink.dev.

- **The core is the item every other one builds on.**
  - `liquid-glass-liquid-glass` carries the original's `engine.ts`, `dom-snapshot.ts` and `glass-layer.tsx`,
    plus the controls' second runtime (`runtime.ts`, `physics.ts`, `draw.ts`, `tokens.ts`, `useGlassCanvas`).
  - Every later item names it under `registryDependencies:` and carries only its own component file.
  - It never copies an engine file, even though the registry re-ships them in every item.
- **The engine is ported, never re-written.**
  - The modules under `files/app/javascript/controllers/community/liquid_glass_liquid_glass/` are the original's TypeScript
    with the types erased by Node's stripper (`script/port_tools/liquid-glass/strip_types.mjs`), so every line keeps its number.
  - The imports become bare specifiers (`controllers/community/liquid_glass_liquid_glass/<module>`), and the names follow the map below.
  - A port edit is one marked line that keeps the line count. Any helper it adds goes after the original's last line.
  - Rebuild them all with `bundle exec ruby script/port_tools/liquid-glass/build_modules.rb` (with `glass_layer.template.ts` beside it).
  - A carry runs it on the new upstream; it never hand-edits a module.
  - Port edits so far:
    - the runtime's scheme reads `.dark` on any ancestor;
    - the runtime's colours go through a 1x1 canvas (`cssHex`), so tokens work;
    - reduced motion is `motionPolicy()` from engine.js, where Poetry's `data-motion` decides and then the visitor's setting.
- **Shared modules a later item needs** (`glass-popup.tsx` for select, dropdown-menu, popover, menu and button-group;
  `glass-lens.tsx` for tabs; `glass-gather.ts` and `glass-wave-*.ts` for sweep, toast and action-button):
  - They go into the core as a fix, in the batch of their first user, through `script/port_tools/liquid-glass/build_modules.rb` (type-erased where they are plain TypeScript).
  - That fix launches first, in the same checkout as the item that needs it, which builds on it there.
  - An item never carries its own copy.
- **Names.**
  - The original's `data-glass-*` is `data-liquid-glass-*` (host, ready, tone, drop, fallback, skip, anchor, item, pick, tempo, in, letter, marquee, draw, spin).
  - `--glass-*` is `--liquid-glass-*` (bend, drop-x/-size/-out, surface, tint, swap and letter timings).
  - The `glass-measure` event is `liquid-glass-measure`, and keyframes `glass-<name>` are `community-liquid-glass-liquid-glass-<name>`.
- **Making an element glass (the seam).**
  - Ruby:
    - `data: Community::LiquidGlassLiquidGlass::Component.host_data(material:, tint:, blur:, swell:, pull:, ...)` on the root,
    - `class: ...Component.host_class(material:)` beside its classes (clear glass's fallback and tone text; empty for tinted),
    - and `tag.canvas(**...Component.canvas_attributes)` anywhere inside. In a component template that is `element_tag(:canvas, "", **...)`.
  - The controller `community--liquid-glass-liquid-glass` moves the canvas to be the host's first child, so it may sit inside Poetry's button label span.
  - A plain surface is `liquid_glass_liquid_glass(tint:, class:) { ... }`.
  - JS:
    - `mountGlassLayer(canvas, options)` (`update`, `pulse`, `nod`, `dispose`), `whenSettled`, `lightGlass`, `followGlass` and `swapContent`
      come from `.../glass_layer`, and everything engine.ts exports from `.../engine`.
    - A canvas control uses `createGlassCanvas(canvas, getSpec)` from `.../glass_canvas`, which returns `{ invalidate, dispose, stats, ready }`.
- **Shapes, by kind.**
  - **A glass button or pill control** (button, action-button, badge, button-group members) puts Poetry's button at its root, `variant: :ghost`,
    with `root_attributes.except("data-component")` merged through `Attributes.merged` (it joins `data-controller`),
    the core's `host_data`/`host_class`, and the canvas in the content block.
    It has its own size axis (sm/md/lg/xl: 32/40/48/64 px, 13/14/15/18 px semibold, padding 16/20/24/32, gap 6/8/8/10, icons 14/16/18/20)
    and `rounded-full` unless the class gives its own corners.
    - The button's undo list sits in the item's style:
      - `transition-none` (Poetry's `transition-all` lags every frame the engine writes to `scale` and `translate`),
      - `active:translate-y-0`, `normal-case tracking-normal`, `py-0`, `focus-visible:ring-0`, `disabled:opacity-40`,
      - and `disabled:pointer-events-auto` with `cursor-not-allowed`.
    - The focus mark is `focus-visible:outline-2 outline-offset-2 outline-solid outline-ring`. `outline-solid` is needed because Poetry's `outline-none` sets `--tw-outline-style: none`.
    - `href:` is the original's `asChild`, and Poetry's `loading:` is its pending Promise.
    - Icons are the item's own spans with `poetry_icon` (Lucide), so GlassSwap can target them.
    - GlassSwap is a small controller of the item that watches the label and icon spans and plays the core's `swapContent`.
  - **A canvas control of the second runtime** (checkbox, switch, slider) composes Poetry's control as the form participant and keyboard target.
    - The item's controller ports the original's hook (`useGlassCap` and the like) line for line through `createGlassCanvas`.
    - It follows the control's own state attribute (`aria-checked`) with one MutationObserver, which covers a click, the keyboard, a label click, a form reset and a morph.
    - Where Poetry's control takes no content (the checkbox), the canvas is its sibling in a `relative` box span. That span is the glass's host, and it carries the disabled dimming.
    - Poetry's control is the look until `ready` resolves true and the first frame draws. Then the item's css clears its fill, border, shadow and indicator, unlayered with `!important`.
    - Colours are custom properties the controller reads on each draw:
      - the fill defaults to `var(--primary)`;
      - the check is `var(--primary-foreground)`, or white once `color:` is given, as the original draws it.
    - The lens's surface is `surfaceColorOf(root)`, written to the canvas's `--liquid-glass-surface`, so no halo shows on any page.
- **Server first.**
  - Every item renders finished and readable without WebGL2.
  - The host wears the original's fallback look until the first frame,
    then `data-liquid-glass-ready` drops its background, border, shadow and backdrop filter.
  - Under reduced motion the glass still draws, with every spring at its target, as the original does.
  - A probe that checks hover, press or pull turns motion on with `Emulation.setEmulatedMedia` (prefers-reduced-motion no-preference).
  - The controller imports the layer only when a host connects with WebGL2.
  - The docs give the host a `pin_all_from ... preload: false` line, so the 320 KB (104 KB gzipped) of modules stays off pages without glass.
- **Token map.**

  | In the original | In the port |
  |---|---|
  | Clear glass's fallback `bg-white/60`, `dark:bg-white/10` | `bg-background/60`, `dark:bg-foreground/10` |
  | `border-black/10`, `dark:border-white/15` | `border-foreground/10`, `dark:border-foreground/15` |
  | `text-neutral-900`, `dark:text-white` | `text-foreground` |
  | Tone text (`data-[glass-tone=dark]:text-white`, light: neutral-900) | Tone dark: `--background` outside `.dark` and `--foreground` inside it. Tone light: the reverse |
  | The kit's focus ring `#3291FF` | `outline-ring`, an outline, because the ready rule drops box-shadows |
  | The docs stage `#ececee` / `rgb(18,19,21)` | `bg-muted` (lighter in both schemes; the glass reads the same relative to it) |
  | Hairlines `black/10`, `white/10` | `foreground/10` |

  The engine reads every colour through getComputedStyle and a 1x1 canvas, so tokens and oklch work. Tinted glass takes the host's own `bg-*` class.
- **Motion.**
  - The springs, the swell, the press and the pull are the engine's own, run unchanged.
  - CSS keyframes (swap, letters, draw, spin) are in the core's `css` and follow `data-motion` as well as the visitor's setting.
- **Shooting the original:**
  - `bundle exec ruby script/port_tools/liquid-glass/shoot_lg.rb URL OUT.png WIDTH light|dark '.bg-stage@N' [hover:CSS|press:CSS|click:CSS]`.
  - The site picks its theme from `localStorage["liquid-glass-theme"]`, which the script sets, and defaults to dark in a headless browser.
  - The docs previews are `.bg-stage`, in page order.
  - `NOWEBGL=1` shoots the fallback look.
- **Traps met:**
  - The registry's source moves fast (engine.ts went from 3195 to 3576 lines between the batch's fetch and `port_start`). Read the port's own `tmp/upstream` copy, not `sources/`.
  - The original's canvas controls (checkbox, switch, slider) draw nothing at all without WebGL2. The port keeps Poetry's control visible until `ready` resolves true and the first frame draws.
  - The runtime reads colours as hex only, and its scheme from `[data-theme]` or `html.dark`. Both are port edits in the core; never patch them in an item.
- **Glass draws only once it is in view** (the engine's IntersectionObserver),
  and the prove's full-page capture photographs hosts below the first window in their CSS look.
  - Keep a demo's glass inside the first 900 px window, tightening the original's gaps if needed (the button's rows are `gap-5`, not `gap-10`),
    and say so in the notes.
- **A demo's colours:**
  - Tinted glass in the demo takes tokens where one does the job
    (Save `bg-primary`, Delete `bg-destructive`, the size row `bg-success`, whose light value is the original's emerald-600).
  - Colours that are only sample content (the tint row's `#ff6b35` disc, Next's violet, Add's amber) stay the original's as arbitrary values,
    with no `own-colors` trait.
  - In the dark scheme the token rows follow the theme where the original keeps its colours: say so.
- **Themes:**
  - The pilot runs the default theme only, so the button's undo list is proven on the compiled utilities, not on a render under sera or luma.
  - The first later batch with a spare minute renders one glass button under sera (uppercase) and one under a theme with the press nudge.
- **The popup is in the core** (`glass_popup.js`, built by `script/port_tools/liquid-glass/build_modules.rb` with `glass_popup.template.ts`).
  - Its API:
    - `createGlassPopup({ opening: 'stretch' | 'morph' | 'grow', from:, tempo:, matchWidth: })`,
    - `mountGlassPopupAnchor(control, popup)`, `mountGlassPopupSurface(content, popup)` (mounted while the content is open),
    - `spellLabel`, `glassPopupText`, `SURFACE_CARD`, `OVER_CENTER` and `OVER_EDGE`.
  - A popup item over Poetry's dropdown menu copies `liquid-glass-dropdown-menu`:
    - the closing content holds a long transition, which the controller finishes when the glass's hold ends;
    - the controller writes `data-liquid-glass-popup` and `-skip` on the content;
    - the rows sit in one Poetry group (`role="none"`, `data-liquid-glass-list`);
    - the first ArrowDown after a pointer open goes to the first row.
  - A menu out of another control marks that control as the menu controller's `anchor` target
    and passes `with_trigger(compose: true)`'s wiring to one of its items (`liquid-glass-menu`, `liquid-glass-button-group`).
- **What an item builds on:**
  - Upstream's `registryDependencies` are always empty.
  - Read the item's imports and its docs page's examples (`https://liquidglass.onemorethink.dev/docs/<item>.md`) for the library's components it uses.
  - glass-sweep.ts is the sweep item's own module, not a shared one.
  - The registry's old address (`liquid-glass-interface.pages.dev`) redirects there too.
- **A glass host in Poetry's modal dialog draws.**
  - The `<dialog>` needs `data-liquid-glass-skip`, written by the item's controller because Poetry's dialog takes only classes. Otherwise every glass on the page pictures the pane.
  - An entrance animation on the dialog takes no `both` fill. A held opacity keeps it a backdrop root, and the no-WebGL frost then blurs nothing.
- **A surface that wears the card where Poetry takes only classes** (a submenu):
  - render a `liquid_glass_card` in a `<template>`,
  - and have the controller dress the surface in its classes, custom properties, data attributes and canvas (`liquid-glass-menu`'s `#wear`).
- **An item that needs only the engine's helpers** (`stepSpring`, `rubberBand`) imports the engine dynamically at connect:
  164 KB, 5 ms to evaluate, no WebGL context.
  - An item that needs only `motionPolicy` copies its four lines rather than load the engine.
- **A demo that uses another glass item only in its demo** names it under `demoDependencies:`, not `registryDependencies:`.
- **Shared modules, as they ended:**
  - The core holds `glass_gather.js`, `glass_wave_model.js`, `glass_wave_renderer.js`, `glass_sweep.js` (sweep, action-button, toast)
    and `glass_counter.js` with a counter controller and `Component.counter(value, id:, follow:, locales:, format:)` (slider, tabs' demo).
  - `glass-sweep.ts` is the core's, not the sweep item's (the section's line saying otherwise is wrong).
  - `glass-lens.tsx` has one user in the library and is the tabs' own module (`liquid_glass_tabs/glass_lens.js`, pinned `preload: false`).
- **New core modules are built from the core's own pinned upstream copy**
  (`tmp/upstream/liquid-glass-liquid-glass/` of the core's checkout), never from an item's fresher fetch.
  - `script/port_tools/liquid-glass/build_modules.rb` is the current builder (13 modules, templates for glass_layer, glass_popup and glass_counter);
  - the sweep's `data-sweep*` is `data-liquid-glass-sweep*`.
- **One checkout changes the core.**
  - Items that need the changed core elsewhere run on a byte-identical copy (check with `diff -r` before the report)
    and bring the pilot host's copy up before their first prove:
    `script/build_registry liquid-glass-liquid-glass`, then `bin/rails g poetry:add ./public/r/liquid-glass-liquid-glass.json --force`.
  - Prove the core with everything on it once, after its last change: 14 items took 739 s.
- **A callback that returns a promise** (`onConfirm`, `onAction`) is an event with `detail.waitUntil(promise)`:
  pending while it runs, success when it resolves, back to rest when it rejects, success at once with none (slide-to-confirm).
- **A demo with no page script drives the counter with invoker commands:** `poetry_button(command: "--set", commandfor: <counter id>, value:)`;
  a control that changes by keyboard sends its option's command itself (tabs).
- **A second-runtime control with a white knob** (switch) cannot take the bare `var(--primary)` fill:
  in the dark scheme the knob follows Poetry's own switch pair
  (`--liquid-glass-switch-knob: var(--primary-foreground)` when checked with the default fill), read by the controller on each draw.
- **The toast is a toaster, not a toast:**
  - `liquid_glass_toast` renders Poetry's toaster and its controller dresses any Poetry toast that lands there (flash, stream, template).
  - The original's toasts sit at the top right of the window, outside the docs preview: shoot the whole window.
- **Copy:**
  - a plain glass surface, or anything that only needs the layer: `liquid-glass-liquid-glass` (its demo and its probe: pixels, ready, disabled, scheme, morph, hover with motion, pulse);
  - a glass button or pill over Poetry's button: `liquid-glass-button` (sizes, undo list, GlassSwap, and a probe of hover, press, pull and swap with motion on);
  - a canvas control of the second runtime: `liquid-glass-checkbox` (the box span, ready, colours, and a probe reading the drawn fill at the box's centre).

## Compound components over shadcn's primitives (@kibo-ui)

Settled by n10-kibo-ui-00 (announcement, code-block, rating) against the running originals on kibo-ui.com. kibo-ui-contribution-graph landed earlier.

- **Shape: one component per item.** Each is a `registry:component` with the helper `kibo_ui_<item>`.
  No Kibo item is a restyle: each is a composite, even where its root is a shadcn primitive.
  The React compound (a root plus its exported parts) is ONE component:
  - Parts that hold the host's content are `renders_one` slots, named after the export with the prefix dropped: `AnnouncementTag` is `with_tag`, `AnnouncementTitle` is `with_title`.
  - Identical repeated children (`RatingButton` times five) become a count option (`max:`), with the child's props as root options (`size:`, `icon:`, a `star_class:` seam for the child's `className`).
  - Render-prop parts over a `data` list (CodeBlockFiles, CodeBlockBody) become a `data:` option of hashes (`option :data, ActiveModel::Type::Value.new`).
    Every entry renders on the server, and all but the shown one are `hidden`.
- **Compose Poetry's primitive, never redraw it.** A part imported from `@/components/ui/*` is Poetry's component,
  rendered with `render Poetry::Ui::X::Component.new(...)`: Badge, Select, Button, CodeBlock, Icon.
  - Where the item's root IS the primitive, pass `{ <its options> }.merge(root_attributes.except("data-component"))`.
    - That re-slots it to the item's slot and keeps the primitive's own `data-variant` and `data-component`
      (`kibo-ui-announcement`, as `cult-ui-copy-button` does with Button).
    - A restyle keyed on the primitive's slot, such as neobrutalism-badge, then no longer reaches it.
  - The primitive's prop passes through as the item's own axis, with Kibo's default:
    `style :variant, variants: Poetry::Ui::Badge::Component::VARIANTS, default: :outline`.
    - Classes that depend on the variant go in the item's own variant map.
    - Kibo's boolean flags (`themed`) are `variants: :boolean`.
    - A child's `group-[.flag]:` class is chosen in Ruby when the slot renders.
  - Restyle a composed part through its seams: `class:`, `trigger_class:`, `content_class:`. The item's `css:` reaches only internal slots that have no seam (the code block's lines).
- **Themes.** Kibo's `className` merge is plain utilities, and those beat the nine themes' `.cn-*` rules in `layer(base)` with no `!`.
  - Read the themes for geometry Kibo never sets: seven themes fix the badge at `h-5`, which needs `h-auto`.
  - Drop a Kibo class that only repeats the primitive's own type size, such as the tag's `text-xs`, so the theme's type scale holds.
- **Token map.** No `own-colors` on any item so far.

  | In the original | In the port |
  |---|---|
  | `bg-background`, `bg-secondary`, `border`, `text-muted-foreground`, `foreground/5`, `background/60`, `ring` | The same tokens |
  | blue-50 fill with a blue-500 bar (highlighted line, highlighted word) | `--info` at 6% in oklab in light and 10% in dark; the bar is `--info` |
  | emerald-50 and emerald-500 (added) | `--success` at 8% in light and 10% in dark, with the bar |
  | rose-50 and rose-500 (removed) | `--destructive` at 6% in light and 10% in dark, with the bar |
  | A docs example's tint pair per instance (`bg-rose-100 text-rose-700 dark:bg-rose-700`, emerald, orange, sky) | The primitive's status variant (`:destructive`, `:success`, `:warning`, `:info`) |
  | A demo's sample colour (`text-yellow-500`) | The original's value as an arbitrary class, in the demo only. `text-warning` is rust in light, not gold |

  For a docs example's tint pair, the status variant in dark is calmer than Kibo's solid -700: say so.
  The docs preview forces `--primary` to neutral `oklch(0.205 0 0)`, which is Poetry's default primary.
- **Controlled state** (`@radix-ui/react-use-controllable-state`):
  - `value`, `defaultValue` and `onValueChange` become one `value:` option, rendered on the server. The Stimulus value `value` is kept current by the controller.
  - The controller dispatches `community--kibo-ui-<item>:change` with `{ value }` only when a person's action changes the value.
    - A script or morph that writes the value attribute repaints with no event, as React's controlled prop does.
    - Repaint on `turbo:morph-element` when `event.target === this.element`.
  - Other callbacks become events with their arguments as detail: `onCopy` is `:copy` with `{ value, code }`, `onError` is `:error` with `{ value, error }`.
  - `name:` renders a hidden input target that the controller keeps current, for forms.
  - **Page controls:** `data-kibo-ui-<item>-for="<id>"` on any field binds it both ways.
    - The field's `input` sets the item, and a person's pick writes the field.
    - Never write back into the field that is being typed in. The docs say so.
    - Copy `kibo-ui-rating`.
  - **A composed Poetry Select:** follow `poetry:select:change` (detail `{ value, label, previous }`, bubbling from the select root).
    - Move the Select from outside through `data-poetry--core--select-value-value`; the identifier is `poetry--core--select`. Guard the echo.
    - It needs an `aria-label`.
    - `align: :center` matches shadcn's popper.
    - Copy `kibo-ui-code-block`.
- **Accessibility.** Kibo's widget roles come without their contracts: a `radiogroup` of plain buttons with no names, and no Tab stop at value 0. Give each role:
  - its children's roles and localized names (`t("community.kibo_ui_<item>.<key>", default:)`);
  - a roving Tab stop that also exists in the empty state;
  - the role's own arrow keys;
  - read-only as `aria-readonly` plus a `data-read-only` state.

  Say each departure in the notes.
- **npm dependencies:**
  - **shiki, @shikijs/transformers:** Poetry's CodeBlock, highlighted by rouge on the server (`dependencies: [rouge]`).
    Its GitHub light and dark palette is Kibo's default theme pair, so keep Poetry's `--syntax-*`.
    - Shiki notation comments (`[!code highlight|hl|error|warning|++|--]`, with `:N`) are read in Ruby and stripped from the shown and copied text. Copy `kibo-ui-code-block`'s `notation.rb`.
    - focus and word highlight have no CodeBlock seam and are left out.
    - A custom shiki theme is left out: Poetry declares `--syntax-*` on the code element, so values set on an ancestor lose.
  - **lowlight** (the editor's code blocks): the same CodeBlock wherever the server renders code. Inside the live editor it is whatever the runtime engine loads.
  - **react-icons/si** (Simple Icons): the pilot host does not bundle poetry-simple_icons and an item cannot add a gem.
    - Logos are generated inline from Poetry's vendored `gems/poetry-simple_icons/icons/brands.tsv`
      (copy `filename_icons.rb`; the generator is `script/port_tools/kibo-ui/gen_icons.rb`).
    - Credit them in the file.
    - No `sources:` entry: CC0 is not on the license allowlist.
  - **lucide-react:** `poetry_icon` with Lucide names. An `icon` prop becomes a Lucide-name option.
  - **motion** (comparison, deck, reel, theme-switcher, tree): poetry-motion where it ships the effect, else CSS keyframes (`references/motion.md`).
  - **@dnd-kit** (kanban, list, gantt): Poetry's drag is poetry-motion's `useDrag`
    (`@poetry/motion/behaviors/drag`: pointer capture, axis, bounds, a spring home), behind its `draggable` controller.
    - The sorting and landing are the item's controller, as `astryx-template-kanban-board` lands a pointer drag
      (5px of travel, a landing slot, "Move to" rows as the keyboard path).
    - Name it in the notes.
  - **date-fns** (calendar, gantt, mini-calendar): Ruby on the server (`kibo-ui-contribution-graph`).
  - **tiptap** (editor): load the engine at runtime as ES modules from jsDelivr, with a `library:` option, as `astryx-component-richtext-rich-text-editor` loads Lexical.
  - **jotai, lodash.throttle, tunnel-rat, @uidotdev/usehooks:** React plumbing; nothing comes along.
- **server.tsx:** the port is server-first anyway. The client form's async highlight and its plain fallback are not ported.
- **Shooting the original:** `bundle exec ruby script/port_tools/kibo-ui/shoot_kibo.rb ITEM OUT.png WIDTH light|dark [N|list] [step ...]`.
  - It sets the site's theme in `localStorage.theme`, resizes to a true window width, and hides sticky bars.
  - It picks the Nth `[role=tabpanel][id$=-content-preview]` in page order, where 0 is the top example and the mdx's examples follow.
  - Steps: `click:`, `hover:`, `focus:`, `press:`, `tab`, `wait:`, `dump:` (computed styles) and `html`.
  - The docs examples and mdx come from `gh api repos/shadcnblocks/kibo/contents/apps/docs/examples/<item>*.tsx` (`-H 'Accept: application/vnd.github.raw'`).
    Put copies in the batch's `upstream/` for the workers.
- **Traps met:**
  - Every docs preview but the top one wears the docs site's prose code style: an inner rounded frame and 13px type. Measure from preview 0, which carries `not-fumadocs-codeblock`.
  - JSX text is not a comment: notation inside JSX shows raw on the running page. Port the source's intent and say so.
  - A slot named `tag` shadows ActionView's `tag` inside the component, and Poetry's `element_tag` calls `tag` for void elements.
    Render no void element in such a component, or name the slot otherwise.
  - A part's `states:` keys must be `data-*`. An `aria-*` state raises at class load and leaves a broken pilot copy: delete the checkout's `app/components/community/<folder>/` and prove again.
  - Lightning CSS drops a declaration equal to its initial value: a `margin: 0` over Poetry's `-mx-3` vanished. Change padding instead. Turn the scroll fade off with `--scroll-fade-size: 0px`.
  - `poetry:check` warns on `content_tag`: use `element_tag`.
  - Probes:
    - Under Ferrum 0.20.1, `press("Shift+ArrowRight")` holds no modifier, so use `@page.keyboard.hold(:shift) { @page.keyboard.type(:right) }`.
    - A `js(...)` of two statements runs only the first: wrap it in an IIFE.
- Copy list, a popover over a command: `kibo-ui-combobox` (Poetry's Combobox).
  - Its popup is the trigger's width plus 28px with no seam: set `min-width: var(--anchor-width)` from the item's css.
  - Hide its chosen-entry check with an item class where the original has none.
  - An action row (create new) cannot live in its empty message (a disabled option):
    build it as an option in a controller, as kibo-ui-combobox does.
- Copy list, motion drag: `kibo-ui-deck`.
  - poetry-motion's swipe_cards cannot carry a Kibo deck (required actions, no index, stack step, elastic, grow or fade):
    write the item's controller over `@poetry/motion/behaviors/drag` and `useAnimate`.
  - motion's drag against 0/0 constraints follows the pointer at 0.35 of its travel and springs home at stiffness 200, damping 40.
- Copy list, a restyled Poetry Slider: `kibo-ui-color-picker`.
  - Slider has no track or thumb seams (restyle `slider-track`, `slider-range`, `slider-thumb` from the item's css) and always renders a named hidden input.
- shadcn's `Field` inside a `FieldLabel` (choicebox): Poetry's RadioGroup `variant: :card` is the same card,
  but it centres the radio and its description takes the label's medium weight.
  - Set `align-items: flex-start` on `radio-group-card` and `font-weight: var(--font-weight-normal)` on `radio-group-card-description` in the item's css
    (the variable, since Lightning CSS drops a declaration equal to its initial value).
- Brand marks from an npm package: take the license from the repository's LICENSE file; the payment-icons package says MIT in package.json and Apache-2.0 in its repository.
- traps.md (item.yml): a top-level key written twice (`docs:`, `css:`) passes every step, because YAML keeps the last silently. Read item.yml back once before the last proof.
- tiptap (editor): load the engine from esm.sh with `?deps=` pinning every tiptap and ProseMirror package (`%{package}@%{version}`), not jsDelivr's `+esm`:
  jsDelivr freezes each package's dependency versions at build, and tiptap 3's graph there loads four prosemirror-model copies whatever is pinned.
  - Copy `kibo-ui-editor` (the server renders the JSON document with Kibo's node classes; the engine mounts on the same element).
- Poetry refuses `content` as an option name (it is a rendering method): a document option is `value:` (kibo-ui-editor).
- `port_start` copies the registry's lowercase title and its description ("marquee", "glimpse", "dialog-stack");
  every landed Kibo port writes a sentence-case title ("Code block", "Image crop") and its own one-sentence description.
- Copy list, by kind:
  - sortable drag with a lifted copy and a ghost: `kibo-ui-kanban`
    (poetry-motion's `useDrag`, the item's own 5px threshold, closest-centre landing, the sortable keyboard path and announcements);
  - drag between groups on one axis: `kibo-ui-list`;
  - a timeline drawn in Ruby from dates with move-and-resize drag and Poetry's ContextMenu: `kibo-ui-gantt`;
  - a file surface over Poetry's outline Button with react-dropzone's checks and messages: `kibo-ui-dropzone`
    (the real input sits beside the button, so `class:` is the wrapper's and `surface_class:` the button's);
  - a pointer-and-key geometry engine of the item's own (crop box, handles, canvas output): `kibo-ui-image-crop`;
  - a native modal dialog that flies an image to the window: `kibo-ui-image-zoom`; a stack of panels in a native dialog: `kibo-ui-dialog-stack`;
  - a hover card over Poetry's HoverCard with a server-side page-metadata fetch: `kibo-ui-glimpse`;
  - Kibo's marquee over `poetry_marquee`: `kibo-ui-marquee`. poetry_marquee stretches each copy and spaces items with its own gap;
    the motion stylesheet is unlayered, so the item's css that zeroes that gap sits outside `@layer base`.
- Poetry gaps met:
  - poetry-motion's `useDrag` has no activation distance and writes the translate from the first pixel (kanban, list, gantt keep their own threshold);
  - Command always renders its input row (a menu driven from another field hides it);
  - Popover's theme content is `grid gap-4` (stacked menu rows pass `gap-0`);
  - ContextMenu has no as-child trigger (a sticky surface makes its wrapper sticky);
  - poetry_marquee takes seconds per copy, not pixels per second, and has no run-once.
- The running page can show a part broken by the original's own portal
  (the image-zoom unzoom button is 0 x 0 on kibo-ui.com because the zoom library portals the dialog outside the wrapper that styles it):
  port the source's intent and say so.
- **Copy:**
  - a compound over one primitive (status, pill, the badge in tags): `kibo-ui-announcement`;
  - a control with a value, change events, a form field and page controls (theme-switcher, mini-calendar, relative-time, color-picker): `kibo-ui-rating`;
  - a composite over several primitives with a data list, a Select switch and a copy (snippet over Poetry's Tabs): `kibo-ui-code-block`;
  - data drawn on the server from dates: `kibo-ui-contribution-graph`;
  - a popover over a command (combobox, tags): Poetry's combobox or command, as in `cult-ui-ai-instructions`.

## Families and parts over shadcn and Base UI (@reui)

Settled by n10-reui-00 (badge, rating, stepper) against the originals on reui.io.

- **Where the look is.** Each item's whole look is Tailwind classes on shadcn tokens, in its own file.
  - ReUI adds `cssVars` (success, info, warning, invert, the `-foreground` text shades), which the token map below sends to Poetry's tokens.
  - The registry URL is the `radix-vega` style, and the docs pages render the `radix-nova` examples.
  - The site emits per-style classes on the live element (`style-vega:rounded-sm style-maia:rounded-4xl style-lyra:rounded-none ...`).
    Port the served (vega) value.
  - Poetry gap: an item cannot read which theme the host wears, so per-style values are the vega ones under every theme.
- **Shape: one component per item** (`registry:component`, helper `reui_<item>`). No ReUI item so far is a restyle.
  - **An item that replaces a shadcn primitive Poetry ships** (badge; later alert, number-field, autocomplete, code-block, timeline, tree)
    is a component with options over Poetry's component.
    - It renders Poetry's at the root with `root_attributes.except("data-component")` merged in, as `kibo-ui-announcement` does,
      so it is re-slotted to `reui-<item>`.
    - Use a component, not a restyle, because ReUI's class-variance-authority axes add variants, sizes and radii that Poetry's closed lists lack,
      and a restyle cannot add options.
    - The axes are the item's own `style` axes with ReUI's names as snake_case symbols (`:primary_light`, `:warning_outline`) and ReUI's defaults.
    - Pass Poetry's component the variant whose theme rules leak least. Badge's `:default` sets only border colour, fill and text, and every item variant sets those again.
    - Override the primitive's own utilities the original lacks in the class merge:
      - Badge's `overflow-hidden` (it clipped a child's ring),
      - its 3px half-opacity ring (ReUI's is 2px with a 1px offset),
      - and `focus-visible:border-ring`.
    - Set every geometry ReUI sets (height, min-width, padding, type size and leading, gap, corner, border).
      - ReUI's classes are utilities and beat the nine themes' `cn-*` rules in `layer(base)` with no `!`.
      - Check them with the themes' rules injected in a probe (`reui-badge`'s notes).
  - **An item with no Poetry twin** (rating; later frame, icon-tile, icon-stack, file-type, signature-pad, scrollspy) is a component with options
    whose look is utilities in its `style.rb`, with a controller only where the browser changes something.
    - `reui-rating` wires its controller only when `editable: true`.
  - **A compound** (Stepper, its Nav, Item, Trigger, Indicator, Separator, Title, Description, Panel, Content)
    is one component whose block yields part helpers, not slots:
    `reui_stepper(value:) { |stepper| stepper.nav { stepper.item(step: 1) { stepper.trigger { stepper.indicator { "1" } } } } }`.
    - Use helpers because ReUI's docs examples arrange the parts freely:
      titles under or beside, absolute separators, badges in a trigger, buttons between the nav and the panel. Fixed slots would allow one layout.
    - Each helper renders where it is written and takes `class:`, merged after its own as `cn` merges.
    - A helper that needs its parent (`trigger` inside `item`) reads an instance variable the parent sets and clears in an `ensure`. Outside its parent it raises.
    - A part named `content` collides with the block, so it is `step_content`.
    - `data-state`, `data-orientation` and the `group/<name>` names sit on the same elements as the original, so every example's `group-data-[state=*]/step:` classes port verbatim.
    - Content that swaps by state (the indicators map) renders every view on the server,
      shown by `:has()` and `data-state` rules in the item's `css:`, so the controller only writes attributes.
      A replaced number is clipped, not removed, so the tab keeps its name.
    - Copy `reui-stepper`.
- **Controlled state** follows the @kibo-ui section: `value:` (ReUI's `rating`, `value`/`defaultValue`), a Stimulus value kept current,
  `community--reui-<item>:change` with `{ value }` only on a person's change, `name:` with a hidden input,
  and a repaint with no event on a script write or a morph.
  - ReUI's `on<X>Change` props become that event.
- **Accessibility the original lacks** (rating's clickable divs, the stepper's dangling `aria-controls`):
  give each widget its role's contract, as the @kibo-ui section says, and name each departure in the notes.
  - A read-only picture of a value is `role="img"` with a localized name ("4.5 out of 5 stars").
- **No `style=` attribute.** ReUI writes computed widths inline (the rating's partial star).
  - Use an SVG presentation attribute instead (`<svg width="50%">`, a `fill=` that takes `var(--token)`), which a controller can also rewrite.
- **Token map.** Every ReUI cssVar Poetry also defines goes to Poetry's, so the host theme's hues win.

  | In the original | In the port |
  |---|---|
  | `primary`, `secondary`, `muted`, `accent`, `border`, `input`, `ring`, `background`, `foreground` and their `-foreground` | The same tokens |
  | Solid `bg-success`, `bg-info`, `bg-warning`, `bg-destructive` | The same tokens. Poetry's info is blue where ReUI's is violet-500, and its warning amber where ReUI's is yellow-500 |
  | `text-white` on a solid status fill | `text-background`. Poetry's dark status tokens are light, so the text darkens in dark where ReUI keeps white |
  | `text-<status>-foreground`, the deep text on a tint or an outline | `text-<status>`, the `-strong` companion in light. Destructive: below the table |
  | `invert` / `invert-foreground` (zinc-900 / zinc-50; dark zinc-700) | `foreground` / `background` in light; `dark:` `accent` / `accent-foreground` |
  | `focus` / `focus-foreground` | Defined nowhere, not in any cssVars and not on reui.io. Leave the focus variants out |
  | An item's own colour (the rating's `fill-yellow-400`) | The original's value as the default of a colour option, with `own-colors`. `text-warning` is amber, not gold |
  | An example's raw sample colour (`green-500`, `gray-500`) | The token that does the job (`success`, `muted-foreground`) |

  Destructive's deep text is `text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive`, as Poetry's own badge writes it.
  `rounded-sm` is 6px on reui.io (`--radius` 0.625rem), as in Poetry's default theme: both follow `--radius`.
- **Icons.** `IconPlaceholder` is `poetry_icon` with the original's Lucide name. ReUI's `[&_svg:not([class*=size-])]:size-3` still reaches `poetry_icon`'s svg.
- **Motion.** No motion library anywhere in the registry: Tailwind transitions (colors, opacity, transform, shadow, 100 to 200ms),
  `animate-spin` and `animate-pulse`, popups' enter and exit (Poetry's popups own them), and `requestAnimationFrame` for drag and scroll work.
  - Port the transitions as written, and stop `animate-spin` under reduced motion.

- **Families.** data-grid, event-calendar, gantt, cascader and filters each have ONE docs page,
  and the family's main item bundles every sibling's file byte for byte (filters imports cascader without bundling it).
  The siblings are install subsets of one React library, not looks of their own.
  The docs examples (fetched and tallied by `script/port_tools/reui/family_examples.rb FAMILY...`) show what a host actually composes:

  | Family | Every example uses | Some examples add |
  |---|---|---|
  | data-grid (34) | DataGrid, DataGridScrollArea; DataGridPagination 31, DataGridTable 29, DataGridColumnHeader 23 | DataGridTableVirtual 3, row select 5; see below |
  | event-calendar (5) | EventCalendar, EventCalendarContent, EventCalendarNav (its toolbar) | nothing |
  | gantt (7) | Gantt, GanttNav, GanttView | nothing |
  | cascader (21) | Cascader with its trigger, content, panel, list and status; CascaderNav (input, breadcrumb); CascaderItems 19 | CascaderFooter 4, CascaderColumns 1, CascaderVirtualItems 1 |
  | filters (12) | Filters (it renders chip, builder, editors and advanced itself) and the query helpers | data-grid 2 and badge 4, in demos only |

  data-grid's examples also add dnd, dnd rows, column visibility and cell selection 1 each. 24 show `@reui/badge`.

- **Family shape.** One component per family, named after the family's main item
  (`reui-data-grid`, `reui-event-calendar`, `reui-gantt`, `reui-cascader`, `reui-filters`).
  It holds the root and every part in the "every example uses" column. Its port goes first in its batch, on opus, and settles the family's API.
  - **Parts**, the siblings in that column, are never ported alone: `Verdict: skip - part of reui-<family> (its main item carries it)`. For example:
    - data-grid-table, -scroll-area, -pagination and -column-header;
    - every event-calendar view, its event, nav and content;
    - gantt-bar, -nav and -view;
    - cascader-item and -nav;
    - filters-chip, -builder, -editors and -advanced.
  - **Add-ons**, the "some examples add" column, are items over the core (`registryDependencies: [reui-<family>]`):
    - data-grid-table-virtual, -table-dnd, -table-dnd-rows, -column-visibility, -column-filter and -cell-selection;
    - cascader-footer, -columns and -virtual.
    - The core's port may instead make one an option of the core. Then it says so, and that sibling becomes a part.
  - **Internals** draw no markup and are never ported alone: `-types`, `-lib`, `-context`, `-i18n`,
    the markup-free `-dnd` (event-calendar, gantt and filters; data-grid-table-dnd and -dnd-rows draw tables and are add-ons),
    and by the same test `-recurrence`, `cascader-async`, `filters-draft`, `-operators`, `-query` and `-date`.
    Their verdict is `skip - internal of reui-<family>, carried by its port`. The core carries them as:
    - types: options and plain hashes;
    - lib, recurrence, query, operators and date: Ruby in the core, plus a module of its controller only for what runs in the browser;
    - context: the controller's state;
    - i18n: `t("community.reui_<family>.<key>", default:)`;
    - dnd: the drag rule below;
    - async: a `url:` the component loads (a Turbo frame).
  - **Order.**
    - Parts and internals are skips, so the plan's order does not matter for them.
    - Add-ons need their core landed: cascader-footer and -columns (batch 4) come before cascader (batch 5),
      so hold them (`hold - needs reui-cascader`) or move cascader up.
    - reui-filters names reui-cascader under `registryDependencies:`,
      and the data-grid and filters demos show reui-badge (`demoDependencies:`), which lands in n10-reui-00.
- **npm dependencies:**
  - **@tanstack/react-table:** Poetry's data table (`poetry_data_table`).
    Columns are `with_column(header, key:, sortable:)`, sort, filter and page are URL state through `State.from_params`, and rows are `selectable:`.
    - What the data table has no seam for (column resize, pin, move and visibility, cell selection, expansion)
      is the item's controller over the rendered table, or is left out with a `Poetry gap:` line.
    - Read astryx-component-table's sort, selection and expansion seams before writing a table controller.
  - **@tanstack/react-virtual:** no virtualization. The server pages long data (the data table's pagination), and very long lists take `content-visibility: auto` on rows.
  - **date-fns, @date-fns/tz:** Ruby on the server (`Date`, `ActiveSupport::TimeZone`, `I18n.l`). Calendar and timeline grids are computed in Ruby, as `kibo-ui-contribution-graph` computes its weeks.
  - **@dnd-kit:** poetry-motion's drag behaviour behind its `draggable` controller (the @kibo-ui section's rule).
    - The sorting and the landing are the item's controller, with 5px of travel, a landing slot,
      and "Move to" rows as the keyboard path (`astryx-template-kanban-board`).
  - **shiki:** Poetry's CodeBlock, highlighted by rouge on the server. Notation comments are read in Ruby (`kibo-ui-code-block`'s `notation.rb`).
  - **@base-ui/react, radix-ui:** Poetry's own popover, dropdown menu, context menu, scroll area, tooltip and dialog.
  - **@headless-tree/core** (tree): Poetry's Tree.
  - **react-day-picker** (date-selector): Poetry's Calendar and date picker.
- **Page code in examples.** ReUI's examples drive a component from page state: Previous and Next, a "1 / 4" counter, a button disabled at the ends.
  - Buttons are invoker commands (`command: "--next"`, `commandfor: <id>`). The component disables a command button that has nowhere to go.
  - A readout is an element with `data-reui-<item>-for="<id>"`, the @kibo-ui page-control convention.
  - The saved demo then runs with no script of its own.
- **Demos.** Build each demo from the docs examples in page order
  (`content/docs/(components)/radix/<item>.mdx` names them; the code is `public/r/styles/radix-nova/c-<item>-N.json` in keenthemes/reui), each under its docs heading.
  - A ReUI part an example shows that is not landed (the stepper's badges before reui-badge) is Poetry's component, with ReUI's size classes. Say so in the notes; it is not held.
  - A state no example shows but a probe needs (a disabled step) may be one more section at the end, named in the notes.
- **Shooting the original:**
  - `bundle exec ruby script/port_tools/reui/shoot_reui.rb ITEM OUT.png WIDTH light|dark N [click:|hover:|focus:CSS] [press:KEY] [tab] [wait:S] [dump:CSS] [html]`
    for one preview.
  - `script/port_tools/reui/shoot_all.rb ITEM PREFIX WIDTH light|dark [html]` shoots every preview of a page in one browser;
    `script/port_tools/reui/sheet.rb` makes a contact sheet.
  - The theme is `localStorage.theme`, and the site defaults to dark in a headless browser.
  - Previews are `[data-slot="preview"]` in page order, cropped to their first child (the example without its code).
  - A sign-up dialog with a blurred backdrop appears after about 20 seconds, so both scripts hide fixed layers again before each picture.
  - `script/port_tools/reui/site_vars.rb` prints the site's tokens in both schemes.
- **Traps met:**
  - The Radix stepper docs page crashes (`React.Children.only`) when its fifth example scrolls into view, and the page empties.
    Shoot `base/stepper`: the Base UI page has the same classes. Expect this on other Radix pages with `asChild` examples.
  - The docs headings are not always the examples' own.
    "Invert Light" previews c-badge-17 (warning-light) again, and the stepper's headings run one off ("Title & Bar" is the badge example).
    Port the example's code, show what its name says, and keep the page's heading.
  - `--focus` is used by four badge variants and defined nowhere.
  - `invert_outline` is background-coloured text on the background in light, invisible on reui.io too. It is ported as the original's.
  - The original's ids repeat across every instance on a page (`stepper-tab-1`), and its `aria-controls` names panels no element carries. Ids come from `poetry_instance_id`.
- **Shoot the preview route, not the docs page.**
  - The docs page frames each example in an iframe 254 px wide.
  - Shoot `https://reui.io/preview/radix/example/<example>?base=base&style=nova&font=inter&fontHeading=inherit&iconLibrary=lucide` at a true window width.
    - `script/port_tools/reui/shoot_frame.rb` shoots one example, with click, press, type and dump steps.
    - `script/port_tools/reui/shoot_frames.rb` shoots every example of an item at 1280 and 390, light and dark.
    - `script/port_tools/reui/fetch_previews.rb` reads the multi-line `ComponentPreview` tags the older fetcher missed.
- **"Replaces a primitive Poetry ships" holds only where Poetry's template takes the original's arrangement.**
  - Alert, autocomplete and code-block render fixed templates: a description wrapper, label-only rows, no per-line markup.
  - Their ports render their own root and parts, wired to Poetry's machinery:
    - the autocomplete controller and popper (as `astryx-component-typeahead`);
    - `CodeBlockHighlighter` and the `--syntax-*` palette (as `tool-ui-code-diff`).
  - Copy `reui-autocomplete` and `reui-code-block`. reui-badge's re-slotted root stays the rule where the template fits.
- **A part named like an option breaks the component.**
  - Poetry reads every option's reader when it builds a component, so a part helper named `value`, `items`, `language` or `swatches` renders at construction and fails.
  - Rename the part: `selection`, `rows`, `language_label`, `swatch_list`, `value_text`.
  - `content` collides with the block, so it becomes `popup`, `popover` or `code_content`.
- **Popovers.**
  - Poetry's Popover moves its open panel to the end of body. The item's controller sits on the root, finds the panel by id (the trigger's `aria-controls`) and listens on the panel element.
  - Popover needs its trigger and panel in one render.
    Where ReUI writes Trigger and Content apart, the item records the trigger, or leaves a marker the root fills after the block.
    Copy `reui-emoji-picker` or `reui-color-picker`.
- **Whole class names.** A class assembled at render never builds: `"[&_[data-slot=avatar-badge]]:#{color}"`, `"bg-#{name}"`. Write a hash of whole class names (the data-grid demo's presence dots).
- **390 px.**
  - The pilot frames the demo narrower than reui.io's full-bleed preview.
  - Rows of cells (the filters builder) need a minimum width per cell, truncation, and sideways scroll inside their card, not shrinking cells.
  - A header that pairs a title with buttons wraps rather than truncating the title away.
- **A core that composes another core of the same batch** (filters over cascader):
  - Launch both at once.
  - The composer builds everything else first, with the composed part in its own partials.
  - Once the composed core is accepted, it copies that folder into its own checkout byte for byte and never edits it.
  - Diff the two copies before landing; identical copies land once.
- **Not-landed ReUI components in a demo** (code-block's Frame, filters' data grid) are Poetry's component with the original's classes (Card, Table), as for parts; not a hold.
- **Async examples in a saved demo.**
  - The cascader answers its own levels: `url: "?"`, with every level a `reui_cascader(level:)` template in the page.
  - The autocomplete filters locally and proves its `url:` path in the probe with a stubbed `fetch`.
  - Remote data (emoji-picker) is a `data_url:` option defaulting to the original's pinned CDN release, fetched once per page. The docs name the CSP `connect-src` it needs.
- **reui-data-grid's seams for its add-ons:**
  - **Markers:**
    - the root's `data-slot` and an id;
    - `data-column-id` and `data-column-index` on th, td and col;
    - `data-row-id`, `data-row-index`, `data-depth` and `data-parent-row-id` on body rows, and `data-row-index` on cells.
  - **Column list:** `column_order:`, plus `pinned:` and `hidden:` on a column, honoured on the server.
    The commands `--order`, `--move`, `--pin`, `--show-column` and `--hide-column` change it in the browser.
  - **Header menu:** `grid.column_header(column, filter:) { |menu| ... }` yields Poetry's DropdownMenu after its own items. `grid.toolbar` is the row above the table.
  - **Rows from outside:** `row_attributes: ->(row, index) {}` and `render_row: ->(row, index, html) {}`.
  - **Events:** `selection-change`, `expanded-change`, `column-order-change`, `column-pin-change`, `column-visibility-change`, `column-resize`, and `page-size-change` (cancelable).
  - **Mapping for the add-ons:**
    - virtual: `render_row` with `content-visibility`, plus server paging;
    - column dnd: the drag controller over th markers, landing with `--move`;
    - row dnd: `render_row` and `row_attributes`;
    - column visibility: the menu yield and `--show-column` / `--hide-column`;
    - column filter: `column_header(filter:)` over `State`'s filter;
    - cell selection: the cell markers and an add-on controller on the root id.
  - Sort, page and page size are URL state (`DataTable::State` plus `per_page:`). `DataTable::State` has no page size.
- **reui-cascader's seams for its add-ons:**
  - **Options:** `inline: true`, `indicator: false`, `search_scope:`, `multiple:`, `path:`, `value:`, `expanded:`.
  - **Events:** `change` with `{ value, path, reason, node }`, `navigate` with `{ path, reason }`, and `expand`.
  - **Footer:** markup written after `cascader.list` is the footer's place. An element marked `data-reui-cascader-footer` takes focus on ArrowDown past the last row.
  - **Rows:** `cascader.rows` is the part the virtual add-on replaces. Rows carry `data-value`, `data-parent`, `data-depth`, `data-branch`, `data-selectable`, `data-disabled` and `data-state`.
  - **Modes:** `Component.register_mode(:columns)` adds the columns mode.
  - **Async:** `url:` answered by `reui_cascader(level:)`.
- **Poetry gaps met more than once:**
  - Popover renders its trigger and panel in one call (emoji-picker, color-picker).
  - Tabs' `with_tab` takes no class or attributes (data-grid, emoji-picker, date-selector).
  - Calendar shows one month and reads names from I18n only. reui-date-selector overrides three of its private methods, a coupling the closing sweep should watch.
- **Copy:**
  - an item replacing a Poetry primitive, with variant, size and radius axes (alert, number-field, autocomplete): `reui-badge`;
  - a control with a value, change events, a form field, an own colour and a display-only mode (time-picker, color-picker, signature-pad): `reui-rating`;
  - a compound whose examples arrange its parts freely, with tab or list semantics (timeline, scrollspy, tree, kanban, sortable): `reui-stepper`;
  - a family's core: no port yet. The first one copies `reui-stepper`'s part helpers for its parts, and `kibo-ui-contribution-graph` for dates on the server.
