---
name: poetry-port
description: >-
  Port a UI component from a React and Tailwind registry to a Poetry
  community item in this repository: assess what the original is, write
  the item (a ViewComponent, a block, a restyle, a Stimulus controller
  only where the browser changes something), prove it with script/prove,
  and carry a later upstream change into it. Load this WHENEVER porting
  an item, fixing or reviewing a port, bringing an upstream change into
  one, or running many ports at once.
---

# poetry-port - one original, one item

A port renders on the server the finished state a person sees, looks like
the original and does what it does, in Ruby, ERB and Tailwind classes,
with a Stimulus controller only where something changes in the browser
after the page loads. It wears the host's theme, credits its origin, and
is proven by the same checks as every other item of the catalog.

Everything here was learned porting 939 items. The rules are the ones a
check or a reviewer caught most often; follow them before the check has
to.

## Verbs

- **assess** (`references/assess.md`) - before a line is written: the
  license, what the original is, the cheapest honest shape for it, and
  when the answer is not to port it. `script/port_start @registry item`
  settles the names, the source and the license and writes the item's
  first file.
- **port** (`references/write.md`) - the item's files and where each
  goes, and the rules while writing: Ruby and ERB, Stimulus, colours and
  CSS, the demo. `references/libraries.md` holds what is settled for a
  library's items (shapes, token maps, conventions): read its section
  before the first line when the origin is one of them.
  `references/motion.md` is how an original that animates on a motion
  library's transitions is written as CSS keyframes.
- **check** (`references/check.md`) - the loop,
  `script/prove --refresh --tidy <name>`, what each step proves and how
  to read its failure, the screenshot, the probe that drives the demo,
  and the notes a reviewer reads.
- **carry** (`references/carry.md`) - an original changed after it was
  ported: `script/upstream_drift` says so, and the change is carried
  into the port, not ported again.
- **batch** (`references/batch.md`) - many ports at once: one checkout
  per worker, which model ports what, settling a library's pattern
  before multiplying it, reviewing, landing.

`references/traps.md` is the list to read before a controller or a
stylesheet: what went wrong before, by where it bites.

## The rules that span all of them

- **The check decides.** A port is done when `script/prove` passes for
  it and its screenshot shows what the original shows. A porter's own
  "it passes" was wrong often enough (a controller broken on connect,
  reported as passing) that nothing else counts.
- **Never pick a name.** The name, the helper, the class, the folder and
  the root's slot come from `script/port_start` (or `script/item_name`).
  Every file, slot, class and keyframe the port adds begins with them.
- **Server first.** Render the finished state in HTML. Client code only
  enhances it. React plumbing (context, memo, controlled props, refs for
  layout) is not state and does not come along.
- **Compose Poetry.** Where the original uses its library's button, card
  or dialog, the port uses Poetry's (`poetry_button`; inside a
  component, `render Poetry::Ui::Button::Component.new(...)`). The
  `poetry` skill is the reference for every component, option and slot.
  A restyle of something Poetry ships is a stylesheet, never a second
  component.
- **The theme's colours.** Tokens, never raw palette classes or hex. An
  option that takes a colour defaults to a token. Where the colour is
  what the item is, the original's colours are the defaults and the item
  says so with the `own-colors` trait.
- **As small as the original allows.** No feature the original lacks.
  What the original does that the port does not is said in the notes,
  never left for a reviewer to find.
- **One port, one folder.** Write only `registry/items/<name>/`. The
  pilot host's copies, the build output and the install record are made
  by the scripts.

## Finished ports to copy the shape of

Read one before writing its kind, under `registry/items/`:

| Kind | Read |
|---|---|
| A component with options, no JavaScript | `kibo-ui-contribution-graph`, `magicui-iphone` |
| A component with a Stimulus controller | `tool-ui-video`, `cult-ui-rolling-number` (buttons that command it, and a `probe.rb`) |
| CSS keyframes in the item's stylesheet | `amicro-mac-terminal`, `lucide-animated-a-arrow-down` |
| A component over poetry-motion | `magicui-marquee`, `magicui-dock` |
| A block | `ncdai-login-01`, `eldoraui-cta-03` |
| A restyle | `intentui-card`, `react-aria-css-switch` |
| An item that builds on another | `assistant-ui-eve-chat` (`registryDependencies`), `magicui-bento-grid` (`demoDependencies`) |
