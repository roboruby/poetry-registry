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

## Checks

```sh
script/build_registry                 # public/r/<name>.json and registry.json
script/check_registry --install       # the rules, then install all into a scratch host,
                                      # poetry:check there, and render every item
```
