# port - the item and the rules while writing it

Everything goes under `registry/items/<name>/`, nothing anywhere else.

## The item's files

- **`item.yml`** (started by `script/port_start`):
  - `name`, and `source:` with its pin: as written. Never edit the pin by
    hand.
  - `type`: `registry:component`, `registry:block`, or `registry:style`
    for a restyle.
  - `title`, and `description`: one sentence saying what it is.
  - `docs`: how to use it, short, as a host's developer reads it: the
    helper, the options that matter, what it dispatches, what it needs.
  - `traits`: what it looks like whatever theme the app wears, only from
    `animated`, `3d`, `gradient`, `glass`, `device-frame`, `illustration`,
    `pixel`, `own-colors`. Most items have none.
  - `restyles: card`: a restyle names the Poetry component it restyles.
  - `registryDependencies`: other community items this one builds on, by
    name. Only those: the build works out the Poetry components and the
    JavaScript level from the files.
  - `demoDependencies`: a community item the demo uses that the item does
    not build on.
  - `dependencies`: a gem the item needs that Poetry does not bring
    (`rouge` for highlighted code). Rarely.
  - `css`: keyframes and rules Tailwind classes cannot express.
- **`LICENSE`**: the origin's, as `script/port_start` wrote it.
- **`files/`**, laid out where `poetry:add` writes them in a host:
  - a component: `files/app/components/community/<folder>/component.rb`,
    `component.html.erb` (or `call`), `style.rb`, `preview.rb`. The module
    and class are the ones `script/port_start` printed
    (`Community::MagicuiDock::Component`), declaring `helper :<helper>`.
    The folder is the one Rails derives from the class: a name ending in a
    number loses its last underscore there (`rating-03` is `Rating03` in
    `rating03/`). The `poetry-component` skill is the anatomy every
    component follows.
  - a controller:
    `files/app/javascript/controllers/community/<name with underscores>_controller.js`,
    identifier `community--<name>`.
  - a block: `files/app/views/blocks/_<name with underscores>.html.erb`,
    opening with its `poetry:block` comment (title, description,
    keywords), then the line that names its origin, then its sample data.
  - a restyle: no files. Its stylesheet is the item's `css`.
- **`demo.html.erb`**: the item the way a host would use it, with
  realistic content and every variant worth seeing. It is the screenshot,
  the example on the item's page, and the page that runs live in a frame
  there.
- **`probe.rb`**, when the item acts: the steps that drive the demo and
  what they expect (`references/check.md`).

## Ruby and ERB

- The class docblock says what it is and "Adapted from `<registry>`'s
  `<item>` (`<license>`, `<copyright>`), `<repository>`". Every
  `component.rb` holds the words "Adapted from"; a block says it in its
  second comment.
- Use Poetry's components where the original used its library's:
  `poetry_button(...)` in a view; inside a component's own Ruby or
  template, `render Poetry::Ui::Button::Component.new(...)`.
- Form fields come from Poetry's form builder. A form a component renders
  is built with `form_with` or `form_tag`, never `element_tag(:form)`, so
  it carries the host's CSRF token.
- A callback in the original is a `url:` option the control posts to, or
  an event the controller dispatches (`community--<name>:<event>`).
- An empty element is `element_tag(:div, "", **root_attributes)`. Without
  the empty content the attributes print as text, and an empty SVG child
  (`element_tag(:path, "", **attrs)`) is dropped.
- No ERB output in attribute position or as an attribute's name: the
  templates are parsed and refuse it. Build the tag with tag helpers or
  `element_tag` and pass the attributes as a hash.
- A list option is `ActiveModel::Type::Value.new`, not `:value`.
- Never name an option after a rendering method (`capture`, `content`,
  `render`, `helpers`).
- `render X.new { ... }` gives the block to `new`, not to `render`: pass
  the content as an option, or write `render(X.new) { ... }`.
- A class passed to `root_attributes(class: ...)` is dropped: put
  state-dependent styling on a data attribute and style it from the style
  classes.
- An id (a mask, a clip path, a gradient, a label's target) comes from
  `poetry_instance_id`, never from `object_id`, and is asked for once:
  `def mask_id = @mask_id ||= "#{poetry_instance_id("<name>")}-screen"`.
  It answers a new id on every call, so an id asked for twice never
  agrees with itself.
- Every `data-slot` the port adds begins with the root's slot. A composed
  Poetry part keeps the slot its component finds it by (`popover-trigger`).
- No `style=` attribute where a rule can do it: a strict host's content
  security policy blocks inline styles.
- Images and fonts are never bundled. SVG has no script, event attribute
  or external reference.

## Stimulus

Only when something changes in the browser after the page loads. Read
`references/traps.md` first.

- Import by bare specifier (`@poetry/controllers/behaviors/interval`,
  `@poetry/motion/...`), never a relative path: one 404 takes down the
  host's whole Stimulus graph.
- Never assign Stimulus's own members (`this.context`, `this.scope`,
  `this.application`, `this.element`, `this.identifier`, `this.data`,
  `this.targets`). Expose methods, never public getters.
- Show local state at once. A control that waits for the server before it
  shows a pressed state or opens its panel is a behaviour gap when the
  original answers immediately.
- Keyboard access is not optional. What opens on hover opens on focus. A
  dialog or popover the port opens moves focus into itself and returns it
  to the trigger when it closes.
- Guard pointer capture. Re-apply what the controller writes on
  `turbo:morph-element`: a morph puts the server's attributes back and
  does not reconnect the controller.
- Write to the DOM only when a value changes: a write that triggers a
  Poetry controller underneath can loop.
- A page moves a component with a button's command and no script of its
  own: `poetry_button(command: "--increment", commandfor: "<id>", value: 10)`
  and `action :command, on: :command` in the component's wiring; the
  controller reads `event.command` and `event.source.value`. A saved demo
  has no server, so this is how a demo shows what a morph would do.

## Colours, CSS and Tailwind

- Colours are theme tokens (`bg-primary`, `text-muted-foreground`,
  `border`), never raw palette classes. A hex fill in an SVG becomes
  `currentColor` or a token. Say in the notes where a colour changes
  because the port follows the theme.
- An option's default is never a raw colour. A two-colour gradient
  defaults to `var(--chart-1)` and `var(--chart-4)`: `primary` and
  `accent-foreground` are one colour in the default theme.
- Where the colour is what the item is (an aurora, a heat ramp, a named
  palette), the original's colours are the defaults, the item takes the
  `own-colors` trait, and a host still passes its own.
- Text in a status colour is `text-success`, `text-warning`, `text-info`
  (they read as text in both schemes). A chart token is a fill, not text.
  Red text on a red tint takes the darker red in the light scheme.
- A surface that stays dark in light mode carries `dark` beside its token
  classes, so the tokens resolve to their dark values in both schemes.
- Never force a text size or a geometry the theme owns.
- Keyframes are prefixed `community-<name>-` and stop under reduced
  motion, where the finished state stays.
- A restyle's rules are scoped to a class named for the item and reach
  the component through `[data-slot="<component>"]` or one of its parts.
  A popup Poetry moves to `body` is reached through the component's
  `content_class:`.
- A long arbitrary value goes in the item's `css`, not in a class.

## The demo

- It fits a frame 340 px wide on a phone, less its own margin. Wrap what
  cannot shrink in a scroller. Its root takes `w-full` and `min-w-0`.
- A block that fills the window (`min-h-svh`) is rendered bare: a border
  or a margin makes it taller than any frame, and its height never
  settles. A demo stays under 6000 px tall at both widths.
- Its text is the same on every load: no clock, no random value, no timer
  still ticking after load. A component that reads the clock takes an
  option for it, and the demo passes a fixed time.
- A saved demo has no server: a submit and a link out of the page do
  nothing there, so it shows what it has to show without either.
- Every image it shows loads in the browser, a lazy one in a hidden panel
  included. It never makes a request fail on purpose to show a fallback.
- It shows an original's palette by passing the colours in, never by a
  default. A grid of cards takes `items-start`.
- A button in it is labelled with its action (Next, Move up), not with
  the component's name.
