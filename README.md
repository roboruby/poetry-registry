# Poetry community registry

The source of Poetry's community items. `bin/rails g poetry:add @poetry/<name>`
installs one into any Poetry app when the gems ship no item of that name;
poetryui.com serves them from this repository's build output.

## Layout

- `registry/items/<name>/item.yml`: the name, title, description, type,
  dependencies and, for a port, the `source` it was adapted from.
- `registry/items/<name>/files/`: the files, laid out where `poetry:add`
  writes them in a host app.
- `registry/items/<name>/LICENSE`: for a port, the origin's license,
  copied from its repository. It travels with the item as the notice
  `poetry:add` writes into the host's `THIRD_PARTY_NOTICES.md`. A bundle
  with several libraries inside (an island's module) lists them under
  `sources:` instead of `source:`, each with `notice:` naming its license
  file beside item.yml; every one is credited, and the first doubles as
  `source` for older installers.
- `registry/items/<name>/demo.html.erb`: the ERB that shows the item,
  rendered by the pilot host on `/` beside the others and alone on
  `/items/<name>`. The index carries its source as the item's example.
- `registry/items/<name>/screenshot.webp`: the demo as headless Chrome
  renders it, written by `script/screenshot_registry` and copied into the
  build output. Take it again when the item or its demo changes.
- The saved demos: `script/export_demos` writes each demo as a page a
  plain file server can serve (`tmp/demos`, or `--out DIR`), with every
  file the page names. A docs site frames `/items/<name>/` from them, so
  an item's page shows the demo running with no Rails behind it. The
  output is a whole site served at the root of an address of its own,
  apart from the docs site's: the frame lets the demo's scripts run, and
  the other origin is what keeps them from the docs page. Nothing of it
  is committed.
- The index (`public/r/registry.json`) describes each item for the pages
  poetryui.com builds from it: the files it writes, the demo, the
  screenshot and, for a component, the helper, options, style axes, slots
  and agent rules Poetry's registry reads from the class in the pilot
  host. The build stops when the pilot host's copy of an item differs
  from the item.
- The build states each item's version in `meta.version`: a digest of
  everything the item carries, so it changes when the item does and at no
  other time. `poetry:add` records it in the host's
  `config/poetry_components.yml` beside a digest of each file it wrote.
- The app itself is a Poetry host with every item installed; `/` renders
  them all. It runs the Poetry family from the sibling checkout
  (`../poetry`, or `POETRY_ROOT`), the tree that becomes the next release,
  so every item proves against that and never against a published gem
  that lags it; the CI checks the release branch out beside the repository.

## Rules

- Names are kebab, unique, and never one the Poetry gems ship.
- Ruby lives under `Community::` in `app/components/community/`, Stimulus
  controllers under `app/javascript/controllers/community/`, keyframes are
  prefixed `community-`, and blocks go to `app/views/blocks/`.
- Items carry text only. SVG has no script, event attributes or external
  references; images and fonts come in as URLs.
- A port names its origin in full, under a license on the allowlist (MIT,
  Apache-2.0, BSD, ISC, Unlicense), read from the repository confirmed to
  hold the origin's registry. Brand marks are fine; trademarks in a name
  are renamed. A block re-served from another registry credits both.
- A maintainer's merge is the license confirmation.
- A demo fits the frame a docs page gives it: 340 px wide on a phone,
  less the demo's own margin. Wrap what cannot shrink in a scroller.
- A demo of a block that fills the window (`min-h-svh`) renders the block
  bare. A border or a margin around it makes it taller than any frame it
  is given, and its height never settles.
- A saved demo has no server: a form's submit and a link out of the page
  do nothing there, so a demo shows what it has to show without either.

## Checks

```sh
script/screenshot_registry            # each demo in headless Chrome: fails on a console error or a
                                      # request that fails, and writes the screenshots (--check writes none)
script/build_registry                 # public/r/<name>.json, registry.json and screenshots/
script/export_demos                   # each demo saved as a static page, then framed from another
                                      # address at a desktop and a phone width: fails on an error,
                                      # text that is not the pilot host's, a demo wider than its frame,
                                      # a height that never settles, or a scheme that is not followed
script/check_registry --install       # the rules, then install all into a scratch host,
                                      # poetry:check there, and render every item
```
