# Poetry community registry

The source of Poetry's community items. `bin/rails g poetry:add @poetry/<name>`
installs one into any Poetry app when the gems ship no item of that name;
poetryui.com serves them from this repository's build output.

## Layout

- `registry/items/<name>/item.yml`: the name, title, description, type,
  dependencies and, for a port, the `source` it was adapted from. Where
  its demo cannot be drawn on every machine, `proof:` says what it needs
  (see "Proving part of the catalog").
- `registry/items/<name>/files/`: the files, laid out where `poetry:add`
  writes them in a host app.
- `registry/items/<name>/LICENSE`: for a port, the origin's license,
  copied from its repository. It travels with the item as the notice
  `poetry:add` writes into the host's `THIRD_PARTY_NOTICES.md`. A bundle
  with several libraries inside lists them under `sources:` instead of
  `source:`, each with `notice:` naming its license file beside item.yml;
  every one is credited, and the first doubles as `source` for older
  installers.
- `registry/items/<name>/demo.html.erb`: the ERB that shows the item,
  rendered by the pilot host on `/` beside the others and alone on
  `/items/<name>`. The index carries its source as the item's example.
  A demo shows its item with what the item builds on. Where it needs
  another community item besides (a grid shown with a list inside),
  item.yml names it under `demoDependencies:`: the build records it for
  a site to show beside the example, the saved demo is proven again when
  it changes, and the check holds every demo to what its item builds on
  or names.
- `registry/items/<name>/probe.rb`, where the item acts: the steps that
  drive its demo the way a person would (a click, a key, a hover) and
  what must hold after each. `script/probe` runs it, and `script/prove`
  with the item's other checks, so a behaviour is held for good. An app
  never receives it.
- `registry/items/<name>/cache.json`, where the item's component asks an
  outside service as it renders and keeps the answer in `Rails.cache`:
  what the pilot host's cache holds before the demo is drawn, each key as
  the component makes it with the answer as it was saved. The pilot host
  writes them as it starts (`config/initializers/item_cache.rb`), so the
  demo is drawn from the saved answer on every machine, and no proof
  waits on the service or fails when it refuses whoever asks. The item
  is proven again when the file changes. An app never receives it.
- `registry/items/<name>/screenshot.webp`: the demo as headless Chrome
  renders it, written by `script/screenshot_registry` and copied into the
  build output. Take it again when the item or its demo changes. It shows
  the demo at rest: transitions are ended while it is taken, since the
  capture lays the page out again and would catch one in flight.
- The saved demos: `script/export_demos` writes each demo as a page a
  plain file server can serve (`tmp/demos`, or `--out DIR`), with every
  file the page names. A docs site frames `/items/<name>/` from them, so
  an item's page shows the demo running with no Rails behind it. The
  output is a whole site served at the root of an address of its own,
  apart from the docs site's: the frame lets the demo's scripts run, and
  the other origin is what keeps them from the docs page. Nothing of it
  is committed.
- A saved demo loads a community controller when an element first names
  it, so a visitor fetches what the demo shows and no more. The pilot
  host loads every controller its page names, as a host does by default;
  the saved page says what it is in a `poetry-demo` meta tag, and
  `app/javascript/controllers/index.js` reads it.
- A run of `script/export_demos` saves and proves only what changed. The
  export's `demos.json` records what each demo was proven against (the
  item as built, the pilot host's copy of its files, the community items
  it builds on), and a demo whose record still holds stays as it was
  saved, with the files its page names. So keep the directory between
  runs: a new one has every demo to do. The demos that are done are in
  the browser several at a time (`--jobs N`), and one that fails beside
  the others is tried once more alone. A demo that stays was proven on
  the Poetry of its day; `--all` saves and proves every demo again, which
  is the run to make after Poetry or the pilot host changes and before
  the demos are published.
- The pilot host holds copies of Poetry's styles under
  `app/assets/tailwind/poetry` (tokens, the theme mapping, the default
  theme, aliases, utilities, the safelist), written by `poetry:install`.
  They do not follow the gems: a demo is drawn with the copies, whatever
  the Poetry beside it has become. When Poetry's themes or tokens change,
  run the installer again:

  ```sh
  bin/rails g poetry:install --charts --motion --skip-bundle --skip-ci --editor none
  script/prove --status                # what the installer's change reaches, and why
  script/screenshot_registry <names>   # where a demo's look changed
  script/build_registry
  script/check_registry --install
  script/prove --stale                 # proves what it reaches and no other item
  ```

  `--skip-ci` and `--editor none` leave out what a host chooses for
  itself: the test that holds its suite to `poetry:check`, and an
  editor's server and hook. The installer leaves the install record
  (`config/poetry_components.yml`) and
  `app/javascript/controllers/index.js` alone. A screenshot that differs
  after the run is not always a change: maps, remote images and random
  patterns never render the same twice, so compare with a retake on the
  old copies before replacing one.
- There is no index of the items. An item is two files in the build
  output, and whatever lists the items reads those: `public/r/<name>.json`
  is what `poetry:add` installs, and `public/r/about/<name>.json` is what
  a site shows of it.
- The second holds what a list and its filters need (its name, type,
  title and description, what it builds on, its traits, its JavaScript
  level, a restyle's component, its version and its screenshot's size)
  and what the item's own page shows beyond that: the files it writes,
  its notes, its demo, its origins in full and, for a component, the
  helper, options, style axes, slots and agent rules Poetry's registry
  reads from the class in the pilot host. The build stops when the pilot
  host's copy of an item differs from the item: one of its files, or the
  stylesheet `poetry:add` wrote from its `css`. For a stylesheet, add the
  item again with `--force` and build again; the file `poetry:add` reads
  is written before the build stops.
- The build works out what an item builds on from its files: each Poetry
  helper and component class they name becomes a `registryDependencies`
  entry when poetry-ui ships it, and names its gem under `dependencies`
  otherwise. It works out the JavaScript level the same way: `island`
  for a client island's module, `stimulus` for a controller, else `none`.
  Neither is written by hand. A community item the files use is: it goes
  under `registryDependencies:` in item.yml, and the check refuses a file
  that calls another item's helper, names its class or renders its block
  without it, since `poetry:add` would not bring that item along.
- The build states each item's version in `meta.version`: a digest of
  everything the item carries, so it changes when the item does and at no
  other time. `poetry:add` records it in the host's
  `config/poetry_components.yml` beside a digest of each file it wrote.
- The app itself is a Poetry host with every item installed; `/` renders
  them all. It runs the Poetry family from the sibling checkout
  (`../poetry`, or `POETRY_ROOT`), the tree that becomes the next release,
  so every item proves against that and never against a published gem
  that lags it; the Check workflow checks that branch out from GitHub
  beside the repository.

## Names

- A port is named for its library and for the item it came from: the
  library's key, then the origin's own name for the item. `@kibo-ui`'s
  `contribution-graph` is `kibo-ui-contribution-graph`, installed as
  `@poetry/kibo-ui-contribution-graph` and rendered by
  `kibo_ui_contribution_graph`. Nobody picks a name, two libraries' items
  of one name never meet, and the name says where the item came from.
- `script/item_name @kibo-ui contribution-graph` prints every name a port
  takes (the address, the helper, the class, its folder, the root's slot).
  It is the first step of a port.
- The key is the namespace the library registered, as it stands: `kibo-ui`,
  never `kibo`. Leading digits are spelled, since a Ruby name cannot begin
  with one: `@8bitcn` is `eight-bitcn`. `registry/keys.yml` sets a key by
  hand where that reads badly, or where two libraries' names would meet
  (`@paceui` with `gsap-x`, `@paceui-gsap` with `x`).
- A key may not begin a view helper of Rails or Poetry (`form`, `link`,
  `poetry`): every helper of a library's items begins with its key. No
  item's helper may be one of theirs either.
- An item made for Poetry has no library. It picks its own name, and its
  helper carries `community_`.

## Rules

- Names are kebab, unique, and never one the Poetry gems ship.
- Ruby lives under `Community::` in `app/components/community/`, Stimulus
  controllers under `app/javascript/controllers/community/`, and blocks go
  to `app/views/blocks/`. Every file carries its item's name, so no two
  items write one file: the class is the name
  (`Community::KiboUiContributionGraph::Component`) in the folder Rails
  derives from it, a controller is `<name>_controller.js`, a block is
  `_<name>.html.erb`, and keyframes are prefixed `community-<name>-`.
- Items carry text only. SVG has no script, event attributes or external
  references; images and fonts come in as URLs.
- A port names its origin in full, under a license on the allowlist (MIT,
  Apache-2.0, BSD, ISC, Unlicense), read from the repository confirmed to
  hold the origin's registry. Brand marks and product names stay as the
  origin has them. A block re-served from another registry credits both.
- A maintainer's merge is the license confirmation.
- A port pins the upstream version it was made from: `sha256:` in its
  origin is the SHA-256 of the origin's item JSON with every object's
  keys sorted. `script/upstream_drift` compares it with what the url
  serves now. The pin stays out of the item's version, so pinning again
  changes nothing an app installs. `unknown` is allowed only where no copy
  of the version ported survives and the url cannot be read.
- `traits:` in item.yml says what the item looks like whatever theme the
  app wears, in words from one list: `animated`, `3d`, `gradient`,
  `glass`, `device-frame`, `illustration`, `pixel`, `own-colors`. Most
  items have none. A design style (neobrutalist, glass as a whole look)
  is a library's, not an item's, since a port wears the app's theme.
- A port's colours are the theme's tokens, and an option that takes a
  colour defaults to one. Where the colour is what the item is (an
  aurora, a heat ramp), the port keeps the original's colours as its
  defaults, says so with the `own-colors` trait, and still takes the
  host's through its options.
- Motion follows the page before the system: `data-motion` on `<html>`
  says `reduce` or `full`, and only a page that says neither leaves it to
  the visitor's setting, as Poetry's own parts have it. So in `css:` a
  `prefers-reduced-motion` query leaves out the page that says otherwise
  (`:root:not([data-motion="full"])` in one that asks for `reduce`) and
  the same rules stand again for the page that says so
  (`:root[data-motion="reduce"]`); classes are `motion-off:` and
  `motion-on:`, not `motion-reduce:` and `motion-safe:`; and a script asks
  `prefersReducedMotion()`. `script/check_registry` refuses an item that
  asks the system alone (`script/motion_rules.rb`).
- A restyle (`type: registry:style`) is a library's copy of a component
  Poetry ships with only the styling changed, ported as one stylesheet.
  It names its component (`restyles: card`), and its rules reach it
  through `[data-slot="card"]`, scoped to a class named for the item.
- A demo fits the frame a docs page gives it: 340 px wide on a phone,
  less the demo's own margin. Wrap what cannot shrink in a scroller.
- A demo of a block that fills the window (`min-h-svh`) renders the block
  bare. A border or a margin around it makes it taller than any frame it
  is given, and its height never settles.
- A saved demo has no server: a form's submit and a link out of the page
  do nothing there, so a demo shows what it has to show without either.

## Porting an item

The `poetry-port` skill (`.claude/skills/poetry-port`) is how an item is
ported: what to settle before a line is written, the rules while writing,
the traps met in the first 939 ports, what is settled for each library,
and how a later change in the original is carried into its port.

```sh
script/port_start @registry item    # the names, the original as served and pinned, the license
                                    # from its repository, and the item's first file
                                    # ... the port's files, its demo, a probe when it acts ...
script/prove --refresh --tidy --install <name>
```

- A port is written in place, under `registry/items/<name>/`, and proven
  by the checks every item is held to; the screenshot it leaves is the
  picture to read against the original.
- Several ports at once are each written in a checkout of their own (a
  git worktree), since two in one checkout share a pilot host and a
  stylesheet build. `script/port_land <checkouts>` brings each finished
  port's folder here, and one `script/prove --refresh` proves all that
  landed.
- `script/spring_easing STIFFNESS DAMPING` prints a spring as a CSS
  `linear()` easing and its duration, for an original that animates on a
  spring and a port that is keyframes.

## Proving part of the catalog

An item stands apart from the others by rule: its files, slots, classes
and keyframes carry its name, and its stylesheet reaches only itself. So a
change to one item can reach only that item and the ones that build on it
or show it in a demo, and `script/prove` proves those and no other:

```sh
script/prove video-card            # the named items, and what builds on them or shows them
script/prove --refresh video-card  # first bring the pilot host up to date with them
                                   # (poetry:add --force) and take their screenshots again
script/prove --changed             # the items changed since the last commit
script/prove --status              # what stands as proven; proves nothing
script/prove --draw                # draws the pages a change in Poetry may reach, on both Poetry
                                   # commits and with no browser, for --status and --stale to read
script/prove --stale               # whatever the record does not hold as proven, and what the changes
                                   # in Poetry and in the host's copies of its files since reach
script/prove --all                 # every item
script/prove --all --slice 3/8     # the third of eight equal parts of the catalog
```

- It runs what the whole-catalog scripts run, for those items alone: the
  build, the rules, `poetry:check` on the files they write, and then, on
  one pilot host started once, each demo loaded clean, audited with axe,
  and saved, framed and proven. Every step runs, so one run says all
  that is wrong. `--install` adds the install from nothing into a scratch
  host, and `--tidy` (with `--refresh`) runs rubocop over the items' Ruby.
- What passed is written down in `tmp/proof/items.json`: for each item,
  what it was proven against, on which Poetry, and when. Two digests say
  what an item was proven against: what its demo draws with (what the
  item carries, its demo, the pilot host's copies of its files, and the
  same of what it builds on), and what describes it (the item as built).
  A change to the second alone, such as an origin pinned again, holds the
  item to the rules again and leaves its demo as proven.
- What every item stands on is no item's own: the pilot host's own
  layout, the bundle, these scripts. `--changed` names such a file and
  stops. `script/prove --all` is the run to make then, and before the
  demos are published.
- `--all --slice 3/8` is that run in parts: the third of eight, which is
  every eighth item in name order from the third. Each item is in one
  part and no other, and each part takes its share of every library,
  whose items sit together in name order, so no part is the slow one.
  The build is still every item's; the steps after it are given the
  part's items. Eight such runs prove what `--all` proves. With
  `--install` a part's items are installed as named ones are; what
  `script/check_registry --install` holds only over every item (the
  host's copies of Poetry's styles against the installer, every item in
  one host and on one page) stays a run of its own.
- The pilot host's copies of Poetry's files, what `poetry:install`
  writes (the styles under `app/assets/tailwind/poetry`, the lines of
  the stylesheet entry that import them, the agent skills and
  `AGENTS.md`), are the ground every demo is drawn on. The record keeps
  them as each item was proven on them (`tmp/proof/ground`), and when the
  installer runs again `--status` and `--stale` read what changed since
  (`script/ground_reach.rb`), and `--changed` reads what changed since
  the last commit. A rule of a stylesheet added, removed, changed or
  moved reaches the items whose saved page (`tmp/demos`) names what its
  selector needs: its classes, ids and data-slot values, or its
  attributes when it names none of those; keyframes, a custom property or
  an `@property` reach the rules that use them; a safelist line, or a
  class-shaped word a skill file gains or loses (the stylesheet build
  reads every file of the host for class names), reaches the pages that
  name it, short of those whose own files hold it: the build made its
  rule from those when the item was proven, and makes it now. Which
  classes those files gain is the build's own answer where it can be
  asked: it is run in a folder of its own on the files as they were and
  as they are, with a copy of the host's stylesheets, and the classes it
  makes a rule for only from the files as they are are what they gain.
  The copy is held against the stylesheets where they stand: both must
  build the same stylesheet from the files as they are. So a word
  a skill file gains that the build makes no new rule for (the name of a
  package, of an event) reaches no item, and a class no reading of words
  would cut out of a sentence is seen. What the build writes with those
  classes beside their rules, or for a word that is no class (keyframes,
  an `@property`, a custom property of the theme), reaches the pages
  that name it, whatever classes they name: the two stylesheets are read
  entry by entry, and what they differ by must be the rule of a class
  gained or lost or one of those, by name. The last 64 answers are kept
  (`tmp/registry/made.json`), each for as long as the stylesheets, the
  files and the build's program stay as they were when it was given.
  Where the build cannot be asked (no bundle is set up; a file among the
  stylesheets, of any kind, loads a script, names other files for the
  build to read, takes one in by its whole path, by a path that holds
  `..` or on anything but a plain line of its own (a `.css` file by a
  path that starts with `./`), or holds a word a backslash or a comment
  may hide; one of them is a link or a `package.json`; the host's ignore
  rules, a `.gitignore`, the repository's exclude file or an `.ignore`
  file, may hide one of the files asked about from the build; one of
  those files, or a folder on the way to it, is a link; the host is a
  worktree spelled otherwise than git writes one; the system's
  temporary folder stands under such rules or in a repository;
  or what the build answered cannot be believed or told class by class
  and name by name), what the change makes is not known, and it reaches
  every item. A page
  names what its markup holds and what its own files, the controllers it
  attaches and the scripts every page runs hold; the specifier of an
  import names the file a script loads, and nothing on the page. What
  cannot be read so reaches every item: a rule on `:root`, `html`,
  `body` or `*`, the theme's tokens, a custom variant, an `@import`, the
  order of the layers, the entry's own lines, a file of a kind not known,
  a stylesheet written so that the build and a browser may read its
  rules apart (a `/*` inside parentheses or brackets, with nothing to
  close it or with a backslash in it; a brace inside parentheses or
  brackets; a parenthesis or a bracket that closes what was not opened;
  a `url()` with no quotes that holds a quote, a parenthesis, a bracket
  or a brace; a custom property with a brace in its value; a quote not
  closed on its line; a form feed or a carriage return alone).
  An item with no saved page is reached. `--status` names the reason for
  each item it reaches.
- The record keeps the pilot host's own files with them: its layout,
  controllers, models, configuration, bundle and whatever else git holds
  here that is no item's, no copy of Poetry's and nothing `poetry:add`
  writes (`Catalog.own`). Every page is drawn and served by those, so a
  change to one, committed or not, reaches every item, and `--status`
  names the file. The scripts under `script/` and the tests are left out:
  a change to what a step looks for says nothing of the items already
  proven, and whoever makes one decides whether `--all` is to run.
- A record written before it kept the ground, or the host's own files, has
  none for its items, and they are all reached. When those files are the
  ones they were proven on, `script/prove --adopt-ground` records them so,
  and proves nothing.
- A probe that fails in a run over several items is run again alone once
  the rest of the run is done: a demo slowed by the load can miss what it
  holds alone. Passing alone passes it, on a `note` line of its own;
  failing again fails the run.
- A few demos cannot be drawn on every machine. A shader wants a
  graphics processor: drawn in software its frames come too late for a
  probe. A card that asks another site for what it shows wants that
  site's answer, and some sites refuse a hosted machine's address. Such
  an item says so in its item.yml, each need with its reason:

  ```yaml
  proof:
    needs:
      graphics: A shader draws every frame, and drawn in software the frames come too late for the probe.
  ```

  The needs are `graphics` and `network` (`script/proof_needs.rb`), and
  the rules hold the field to those and to a reason of a sentence. A
  machine says what it lacks in `PROOF_LACKS` (`graphics`, `network` or
  both); a laptop says nothing, lacks nothing and holds every item. Where
  a machine lacks what an item declares, the item is drawn all the same.
  When it fails there only in the steps a browser runs (loads, probe,
  axe, saved), it is set aside: named with those steps, the need and the
  reason, not recorded as proven, and no failure of the run. When it
  passes it is proven like any other, on a `note` line that says so. The
  build, the rules, `poetry:check` and the install are never set aside,
  and neither is an item that declares nothing: an item whose demo shows
  such an item declares the need itself. `--summary FILE` adds what the
  run did to a file as Markdown: the counts, the items that did not pass
  with their steps, and the items set aside with their needs and reasons.
- A need says what a demo cannot be drawn without. A demo that is slow,
  or a probe that holds a width only one font gives, is mended and not
  declared: a visitor on that machine sees what the proof saw.
- Poetry moves under the catalog. The record says which Poetry each item
  was proven on; `--status` and `--stale` read what changed in Poetry's
  checkout since (`script/poetry_reach.rb`) and hold an item again when
  the change can reach it: a component it uses or one that renders it, a
  file or library name those components use, a script they load, an entry
  in a component registry. A controllers manifest, the controllers a
  tree's index loads, a gem's view helpers, its descriptions and its
  translations are read entry by entry: a change to one reaches what
  attaches that controller, calls that helper or names that group of
  translations. Who does is looked for in every place a page is drawn
  from: the gems' components, libraries, helpers, views and scripts, the
  pilot host's own files, and each item's. A script is followed through
  the scripts that import it, by the specifiers the gems' importmaps pin
  it under, and a controller through the scripts that put it on an
  element as they run. A user that is an item's own file reaches that
  item; one that stands under every page (a view of a gem, what
  poetry-core holds, the pilot host's layout, views, scripts and config)
  reaches every item, and so does a script no file is found to load. A
  change to what every page stands on (the engine, a gem's entry file,
  poetry-core's library and the base its components share, what a
  helpers file or an index holds past its entries) reaches every item,
  and so does a stylesheet a gem serves unless every item has a saved
  page, none loads it and the pilot host's Tailwind entry does not take
  it in. A file that moved is read at the path it left and at the one
  it took. Tests, docs, gems the pilot host does not load and files a
  gem does not ship reach none. A gem's rake file that only defines
  tasks under Poetry's names owes `poetry:check` alone; one that does
  more as rake loads it reaches every item, for the host's stylesheet
  is built with rake each time it starts. A component that renders an
  icon or a button is reached when the icon or the button changes, so a
  change near the root reaches most of the catalog.
- Which pages a change near the root really changes is read from the
  pages themselves (`script/drawn_reach.rb`). `script/prove --draw` asks
  the pilot host for every page the file rules hold, with no browser:
  once on the Poetry the items were proven on and once on the one the
  host runs now, each from a copy of this repository as it is on disk
  with that Poetry beside it (under `~/Library/Caches/poetry-ports`, or
  `PORTS_DRAWN_ROOT`). The Poetry the host runs now is a copy too,
  taken once and read by git for the name it gives Poetry, so a
  checkout that changes and changes back while the pages are drawn
  changes no page. A page is asked for as a browser asks and as the
  scripts ask that read a page with no browser, with a session of its
  own, the clock stopped, chance drawn from a seed and every connection
  and every process refused, so the same host on the same Poetry
  answers the same bytes each time and no drawing leans on a service;
  and as a browser again at
  another moment and on another seed. What it answers is kept in
  `tmp/drawn`, for the files exactly as they were: the stylesheet under
  every page is built from the class names in every file git does not
  ignore, so once one of them changes (a screenshot aside) the pages are
  drawn again. `--status` and `--stale` then read it and draw nothing:
  an item whose status, headers and body are the same on both, each time
  it is asked for, is carried, so its proof stands and it owes
  `poetry:check` alone; one whose answers differ is held again. The
  import map is set aside from the body, since it names
  every script by a stamp of its content: each difference in it must be
  a script the change in Poetry names, and those scripts, like the
  stylesheets and whatever else a browser is handed as a file, stay the
  file rules' to read. A place the drawing does not look counts as every
  item, never as none: a page that is not drawn, or was drawn from other
  files than are on disk now, a page that answers an error on either
  side and a page or a probe that names an address the host answers and
  nobody drew all leave the answer to the file rules as it is with no
  drawing, and a difference in the import map that no script of the
  change accounts for holds every item again. What an item asks a server
  for as it runs is in no drawing, so it leaves the item to the file
  rules too: a form that names no address and is sent the way a route
  takes its page, a stream its page opens, a page that reads the
  database, and a script that fetches, goes to another address or opens
  a connection, whether it stands in the page, in a script of the item
  or of one it builds on, or in its probe. Two moments and two seeds are
  not every one, so an item is left to the file rules as well when its
  page is another at the other moment, when its Ruby or templates (or
  those of an item it builds on) name the clock, chance that is no id,
  or what runs below Ruby or apart from it (a call into C by a
  function's name, a Ractor), and when its page reads the clock, draws
  by chance, reaches for a connection, waits for one or starts a
  process as it is drawn, however alike the two sides answer. A read
  is a page's through any file of the host's or of Poetry's, the ones
  under `script/` and `db/` too, short of the scripts that draw. What
  a file reads so as it is loaded, or is refused then, holds its item
  and all that build on it, and every item when the file is the host's
  or Poetry's. A refusal met while a page is drawn goes the same way,
  for what it leaves behind may answer every page after: met by a file
  of the item drawn or of one it builds on, it holds that file's item
  and all that build on it, and met by any other file it holds every
  item. A host that has loaded a library that calls into C by a
  function's name answers for no item. The scripts every page is
  handed (Poetry's own and the libraries') are taken to ask where a
  page says. The drawing cannot see a value one page keeps for the
  next, an installed gem changed in place while the lock stays as it
  is, a kept file edited by hand, what a proof's browser sends that
  the asking does not (a cookie from an earlier page, a port in the
  host's name), a clock or chance read below Ruby that no hook reaches
  (a database asked for now, a text's hash), an id turned into a
  choice, a library that brings C of its own and reaches out there, or
  a file a page reads that is neither this repository's nor Poetry's;
  `script/drawn_reach.rb` says what the drawing sees and what it does
  not.
- What the proof was made on must still be there to read. A record that
  names Poetry with work that was never committed (`<commit>+<digest>`)
  and is not in the checkout now names a tree nobody can build again, so
  it reaches every item it was written for. Poetry goes by its commit
  alone only while its checkout holds nothing else a host reads, and
  that is read from the files, for git's status says less: a file
  that changed, a new file by what it holds, a file git ignores where
  its gem would ship one in its place or under `dist` (where a release
  leaves built scripts), an empty folder where a host asks for one, a
  file git was told to pass over, what stands behind a link, and what
  stands in a repository of its own inside the checkout (a new one, or
  one git holds as a module: git lists its folder and none of its
  files) are all work of the checkout. They are in the name Poetry
  goes by, in what the file rules read as changed, and in the copy
  the pages are drawn from; a `.DS_Store` never is. A link that leads
  out of the checkout and a repository inside it are read by no rule,
  so they reach every item, and no page is drawn while one stands.
  `--status` names what makes Poetry more than its commit, so a
  person can put it right, and a checkout git cannot list goes by no
  name a proof was made on.
- No proof is made on such work by accident. A file an editor leaves
  beside a test makes Poetry more than its commit as much as a changed
  component does, and every item proven while it stood owes its proof
  again once it is gone. So a run that would record a proof stops
  before its first step while Poetry is more than its commit, and
  names the work; `--on-work` proves on it as it stands. A run records
  nothing either when Poetry is another at its end than it began on.
  `--status` and `--draw` record no proof, and read and draw on any
  Poetry.
- An item is proven against what it builds on, and items that build on
  each other in a ring are proven against one thing together, so what an
  item is proven against does not follow which item is asked first.
- An item edited while a proof runs is not recorded as proven: the run
  reads each item's folder once its own changes are made (the build,
  `poetry:add`, rubocop under `--tidy`) and again before it writes the
  record, names the items that changed, and fails, so they are proven
  again on their new files. The screenshot it takes is its own.
- `script/build_registry <names>` and `script/check_registry <names>`
  work on the named items alone. Run over part of the catalog, the
  scripts read what the pilot host knows (its components' facts, the
  names the gems ship) from `tmp/registry/host.json`, kept from the last
  time Rails was asked and held to the Poetry and the components it was
  read from; a run over every item asks again.

## Checks

```sh
script/prove <names>                  # every check below for the named items and what builds on
                                      # them, on one pilot host; --changed, --stale, --all, --status;
                                      # --jobs N when the run may keep only that many of the
                                      # machine's processors busy
script/item_name @registry item       # a port's names, before a file is written: fails on a key that
                                      # begins a helper of Rails or Poetry, and on a name that is taken
script/screenshot_registry            # each demo in headless Chrome: fails on a console error, a
                                      # request that fails, a placed panel (hover card, popover,
                                      # menu) whose own transition would carry it to its place, or
                                      # an id the demo names that is not on the page (a mask, a
                                      # gradient, a description), and writes the screenshots
                                      # (--check writes none)
script/probe                          # every item that keeps a probe.rb: its demo driven the way a
                                      # person would, held to what the steps expect (a name does
                                      # that item's alone; --jobs N drives that many at once, each
                                      # in a browser of its own)
script/axe_registry                   # each demo audited with axe (WCAG 2 A and AA) in light and dark:
                                      # fails on a defect of structure (a missing name, a role without
                                      # its children, a scrolling region the keyboard cannot reach);
                                      # contrast is reported, not failed (--contrast lists it)
script/build_registry                 # public/r/<name>.json, about/<name>.json and screenshots/
script/export_demos                   # each demo saved as a static page, then framed from another
                                      # address at a desktop and a phone width: fails on an error,
                                      # text that is not the pilot host's, a demo wider than its frame,
                                      # a height that never settles, or a scheme that is not followed.
                                      # Only what changed since the last run; a name does that demo
                                      # again, --all every demo, --jobs N that many at a time
script/upstream_drift                 # each port's origin fetched again and compared with its pin:
                                      # moved (sorted into metadata only, imports or whitespace
                                      # only, or code, with the files' diff when the pinned
                                      # version is kept in tmp/upstream), gone, unreachable or
                                      # unpinned; writes tmp/upstream/REPORT.md and never fails.
                                      # --pin pins where none is; --accept <names> pins again once
                                      # a change is carried into the port or judged not to matter
script/check_registry --install       # the rules and the names, then install all into a scratch
                                      # host, poetry:check there, and render every item; fails too
                                      # when the pilot host's copies of Poetry's styles are not
                                      # what poetry:install writes from the Poetry beside it
script/check_plan --since REVISION    # what a run of the Check workflow proves of a change: nothing,
                                      # the items it reaches in one job, or every item in parts
                                      # (--all plans that last)
script/test                           # the scripts' own tests (test/script), several at once: plain
                                      # Ruby, with no bundle and no host to start (a file does its
                                      # tests alone, --name WORD the ones whose name has it)
bin/rails test test/controllers test/models
                                      # the pilot host's own tests
bin/rubocop                           # the style of every Ruby file here
```

### What a proof costs

Most of a proof is a browser waiting: for a page to come to rest, for a
transition to end. Five things keep the rest small, and a change to the
scripts should leave them so.

- The pilot host is told that nothing changes while a script asks it for
  pages (`PILOT_STILL`, which `script/pilot.rb` sets and
  `config/environments/development.rb` reads). Rails otherwise lists
  every file it watches again on each request, and here it watches the
  folder of every item: a page took 1.6 s to answer, and 0.17 s without
  it. A host started by hand (`bin/dev`) still sees every change.
- An item's page names the controllers of that item, of the items it
  builds on and of those its demo shows, and no others
  (`app/models/item_scripts.rb`), as an app that installed it would. With
  the whole catalog's named, each page loaded 638 files, not 168, and a
  page being opened keeps half the machine busy. A demo that names a
  controller its page does not have fails the load check, and an item
  that names one it does not declare fails the registry's rules.
- A demo in hand keeps only part of a processor busy, and each step has
  its own share, so a step has more demos in hand than the run has
  processors: `Pilot::HANDS` says how many. `--jobs` counts processors.
- One visit serves the audit and the load check, which both read a demo
  at rest. `script/screenshot_registry --check` makes the load check
  alone.
- Over a few items the probes, the audit and the saved demos go beside
  each other. A probe that fails among others is run again alone, and
  that is its verdict.

## The Check workflow

`.github/workflows/check.yml` proves on GitHub what `script/prove` proves
on a laptop, against Poetry's working branch checked out from GitHub
beside the repository. `POETRY_REF` at the top of the workflow names that
branch, and nothing else does.

- A pull request and a push to `main` prove what they changed.
  `script/check_plan --since <revision>` reads the change as
  `script/prove --changed` reads it and plans the run: for a pull request
  since the commit of the base branch it is merged onto, for a push since
  the head before it. The run's one job is
  `script/prove --changed --since <revision> --install`, and then the
  build output held to what is committed.
- A change that reaches no item (a note, a file the build writes) starts
  no job, and the run passes in the time the plan takes.
- A change to what every item stands on (the pilot host's own layout,
  the bundle, the scripts, the workflow) is the full proof, where
  `--changed` on a laptop stops and asks for `--all`. So is a change to
  the host's copies of Poetry's files that reaches a page: a runner has
  saved no page to read its reach from, so every item is reached. So is
  a change that reaches more items than one part of the full proof
  holds, a branch's first push, and a forced push whose earlier head is
  gone.
- The full proof runs every Monday besides. It is the catalog in twelve
  parts, a job each (`script/prove --all --slice 3/12`), and one job more
  for what only a run over every item holds: the build output as
  committed, the host's copies of Poetry's styles as the installer writes
  them, and every item installed from nothing into one host
  (`script/check_registry --install`). `PARTS` in `script/check_plan` is
  the number to raise as the catalog grows.
- Started by hand, it takes the proof to make (every item, or what
  changed and the revision to read the change against), another
  branch, tag or commit of Poetry than its own, and a Mac to run on in
  place of Linux.
- `Proven` is the job to require of a pull request. The other jobs change
  with what a run proves; it is always there, and passes when every job
  the run started passed.
- The plan's job runs the scripts' own tests first (`script/test`), so a
  run whose scripts are wrong fails before it proves anything with them.
- The pilot host's own tests and the linter run once in each run that
  proves anything: in the job for what changed, or in the full proof's
  job for the whole catalog.
- `PROOF_LACKS`, beside the runner's name in the workflow, says what that
  machine lacks that a few demos cannot be drawn without: a graphics
  processor on Linux, and on either machine another site's answer. An
  item that declares such a need (`proof:` in its item.yml, above) and
  fails where the browser draws it is set aside and does not fail the
  run. Each job writes what it did to the run's summary page
  (`script/prove --summary`): the counts, the items that did not pass,
  and every item set aside with its need and its reason, so the page
  names what no runner proved. A laptop proves those:
  `script/prove <names>` there holds them like any other item.
- A pull request's newer push stops its older run. A push to `main` is
  never stopped: its run proves that push's change, and no later run
  proves it again.
- A job lays the two checkouts side by side, so the Gemfile finds Poetry
  at `../poetry`, the path the lock records, and `POETRY_ROOT` is not
  set. The bundle lies outside both. It is installed as the lock states
  it: when Bundler writes the lock again for the Poetry it finds (a
  gem's version, what a gem asks for), the run fails. Install the bundle
  beside that Poetry and commit the lock.
- A new checkout prepares the pilot host's database before anything
  else (`bin/rails db:prepare`, as `bin/setup` does): the host answers
  nothing while a migration is pending.
- The jobs run on Linux, in the Chrome the runner's image carries, and
  need no Node. No step holds one picture against another, so none can
  differ there: a proof loads each demo and writes no screenshot, and
  the screenshots stay the ones a laptop takes
  (`script/prove --refresh`) and commits. A runner is unlike the laptop
  an item was proven on in three ways, and each job prints the Chrome
  and the font it ran with:
  - Its text. The theme names no font of its own, so text is set in the
    system's: San Francisco on a Mac, on a runner the one its image
    carries, whose letters are of another width. A demo's frame is cut
    to its screenshot's width, so a demo that holds on the Mac it was
    shot on and overflows on a runner has text that cannot wrap or
    shrink.
    That is the demo's to mend: an app's visitors on Linux see it the
    same way.
  - Its pointer. A machine with no pointing device has a Chrome that
    says nothing hovers, and Tailwind writes every `hover:` style inside
    a media query that asks. `script/pilot.rb` tells Chrome it has a
    mouse, so a hover is styled there as on a laptop. One thing undoes
    that: a probe that turns touch emulation on and off again. On a
    machine with a mouse the mouse is back when it is turned off; on a
    runner nothing hovers from then until the page is loaded again. A
    probe that emulates touch loads the page again before it hovers.
  - Its graphics. With no graphics processor, a canvas drawn through
    WebGL is drawn in software: slower, and not pixel for pixel what a
    laptop draws. A probe that reads such a canvas's pixels, or times
    its clock, can hold on a laptop and not on a runner. Such an item
    declares `graphics`, and the runner sets its failure aside.
- A run started by hand on a Mac tells a demo that is wrong from one the
  Linux runner draws differently: a hosted Mac has a graphics processor,
  a pointer that comes back after touch emulation, and a Mac's fonts. It
  is no better place for the proof itself. Hosted Macs run five jobs at
  a time, and a part takes about forty minutes there against twenty-five
  on Linux, so the full proof's thirteen jobs take a few times as long
  from first to last. And probes that time a transition have failed
  there that hold on Linux and on a laptop.

## License

The repository's own code (the scripts, the pilot host, the agent skills)
is under the MIT License in LICENSE.txt. Each port keeps its origin's
license beside its item.yml, and THIRD_PARTY_NOTICES.md gathers them.
