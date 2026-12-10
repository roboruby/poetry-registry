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

## Shadcn primitives and free blocks (@creative-tim)

Settled by n10-creative-tim-00 against the originals' own view pages
(`https://www.creative-tim.com/ui/view/<item>`, light by default; the
docs pages default to dark under a sticky header).

- **Its look is Poetry's default theme.** The `ui` items are a mid-2025
  copy of the stock new-york-v4 primitives, and the tokens on the
  library's pages are Poetry's (stock neutral, `--radius: .625rem`). No
  token map is needed: every colour class is already a token. `bg-surface`
  belongs to the docs frame (`meta.container`), never to an item.
- **A ui primitive is a twin unless a line is its own.** Compare it with
  the stock item, class tokens sorted and imports dropped
  (`scratch/port-batch/next10/bin/twin-diff.rb SOURCES CACHE`;
  its output for all 47 is `next10/orch/n10-creative-tim-00/shots/twin-diff.txt`
  beside it). 20 are the same line
  for line (accordion, alert, aspect-ratio, card, carousel, collapsible,
  drawer, hover-card, input, input-otp, label, navigation-menu,
  pagination, progress, radio-group, scroll-area, separator, skeleton,
  textarea, toggle); of the rest, the ones read (button, badge, checkbox,
  avatar, switch, tabs, tooltip) differ only by what stock added since
  (sizes, a tabs line variant, the Slot API). Skip each "same UI as
  Poetry's <Component>", quoting the line that shows it. A restyle
  (`registry:style`, scoped `.creative-tim-<item>`) only for a line of
  its own: the one met so far is sonner's coloured status icons
  (`text-green-500`, `text-blue-500`). Check against Poetry's
  `themes/default.css` too: its filled buttons carry a 5% `shadow-xs` the
  library's lack, too faint to count.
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
- **Copy:** a block with a form: `creative-tim-contact-sections-01`. A
  card example: `creative-tim-card-ecommerce`.
