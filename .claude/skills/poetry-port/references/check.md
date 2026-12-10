# check - prove the port

```sh
script/prove --refresh --tidy <name>            # the loop, as often as you like
script/prove --refresh --tidy --install <name>  # once more before calling it done
```

`--refresh` brings the pilot host up to date with the item
(`poetry:add --force`) and takes its screenshot; `--tidy` runs rubocop
over its Ruby; `--install` installs it from nothing into a scratch host,
which is how an app gets it. Every step runs, so one run says all that
is wrong. Expect one to two minutes. Run nothing else that builds or
boots in the same checkout while it runs: two stylesheet builds at once
corrupt each other.

Static checks are not enough. Of the first seven interactive ports that
passed them, one was broken on connect and one had a behaviour gap; of
447 animated icons that passed every check and a review, 157 differed
from the original when it was run beside them.

## What each step proves, and what its failure means

| Step | Proves | A failure usually means |
|---|---|---|
| `build` | The item builds, and the pilot host holds it as the item ships it | "the pilot host's copy differs": run with `--refresh` |
| `add` | `poetry:add` installs it | A file outside the item's own folders, a helper that meets another |
| `tidy` | rubocop is clean on its Ruby | What it could not correct itself |
| `shots` / `loads` | The demo loads in headless Chrome with no console error, no uncaught exception, no failed request, every image and video loaded; no placed panel would travel to its place; every id the demo names is on the page | A controller that throws on connect, a relative import, an image that does not load, a `duration-*` with no `transition-*` on a popper panel, an id asked for twice |
| `rules` | The registry's rules: names, files, the origin and its pin, license, traits, a demo held to what the item builds on, token defaults | The message names the rule |
| `check` | `poetry:check` on the files it writes: valid helpers, options and slots, tokens, compiled templates | A raw colour, an option Poetry does not have |
| `probe` | Its `probe.rb`: the demo driven the way a person would | The behaviour is not the original's, or the probe's selector is not on the page |
| `axe` | WCAG 2 A and AA in structure, in light and dark | A scrolling region the keyboard cannot reach (`tabindex="0"`, `role="region"`, a name), a role without its children, a control inside a control, an element with no name. Contrast is reported, not failed |
| `saved` | The demo saved as a static page and framed from another address at a desktop and a phone width: its text is the host's, it fits, its height settles, it follows light and dark, its controllers connect | Text that differs from the host's is a clock or a random value; "wider than its frame" is a fixed minimum width; a height that never settles is a block that fills the window with a margin round it |
| `install` | It installs from nothing with what it builds on, `poetry:check` is clean there, and its demo renders | A community item it uses that `registryDependencies` does not name |

## Read the screenshot

`registry/items/<name>/screenshot.webp` is the only picture of the port
there is, taken at rest with motion reduced. Open it. A demo that printed
its own source loaded clean and passed; so did a phone mockup that never
drew its photo. Look for: the demo's width (a root without `w-full`
shrinks to its content), a token pair that collapsed to one colour, a
frame painted over its content, a light that reads as grey smoke, the
layer under a popup showing through, stylesheet rules that never applied
(the root lacks the item's scope class). A video that holds its source
until play is pressed is an empty frame, and the load step lets it be.
Rows a page draws only when scrolled to (`content-visibility: auto`, a
message scroller's) are drawn for the capture; a `script/probe` picture
is of the first window only, so take what is below off the page or
bring it up before `shot`.

## The probe

An interactive item keeps `registry/items/<name>/probe.rb`: plain Ruby
that drives the demo and says what must hold. `script/prove` runs it
every time the item is proven, so the behaviour is held for good, not
checked once by hand.

```ruby
number = "#rolling-number-spring"
click text: "Increase"
expect("Increase adds its 500") { attr(number, "data-community--cult-ui-rolling-number-value-value").to_f == 1500 }
focus '[role="slider"]'
press "ArrowRight"
expect("a step of the mass slider shows as 1.1") { text('output[data-cult-ui-rolling-number-spring="mass"]') == "1.1" }
```

- `click`, `hover`, `focus` take a selector, or `text: "its words"`;
  `type("words")`, `press("Shift+Enter")`, `wait(0.5)`.
- `text`, `value`, `attr(target, name)`, `count(selector)` (the ones
  shown), `visible?`, `active` (what has focus), `js(code)`.
- `expect(what) { ... }` holds when the block answers true;
  `note(what, value)` is printed and never failed; `shot(label)` saves a
  picture under `tmp/probes/<name>/`.
- `script/probe <name>` runs it alone; `--motion` runs it with motion on
  (it is reduced otherwise, and a spring arrives at once);
  `--width 390` at a phone's width; `--steps FILE` runs other steps.

What to probe, by what went wrong before:

- Every control once: it does what its label says, and shows it at once.
- Keyboard: Tab reaches it, Enter and Space act, arrows move, Escape
  closes and returns focus to the trigger.
- What opens on hover also opens on focus.
- A disabled control: click it. A disabled look that still acts was
  found only by clicking.
- An edge: a query that matches nothing, a value at its minimum, Enter
  with Shift held, a second click.
- A person's click rests the pointer first (`click` does): what opens on
  hover is open by the time the button goes down.
- A control that posts a form: the demo has no host to answer, and the
  page would leave. Hold the submit back first
  (`js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))`),
  then click: what the controller does before the post is still there to
  read.
- A composed Poetry component: type a query that matches nothing before
  anything else. A controller writing to the DOM on every event looped
  with Poetry's own.

## Beside the original

The original's page, where it has one, is the reference for what the
demo should show: read the box, the corner and the colours of the real
element, not the registry's description of them. Three "gaps" on record
were the original's own (a "pill" that is a square block on its page, a
"pink" that paints near-white there).

Running the original for real beside the port finds what no check here
sees: placement, sizes, a count that runs four times too fast, a pending
button that collapses. The harness that does it is a trial outside this
repository; until it is part of the loop, compare by eye at the widths
the demo is framed at.

## Notes for the reviewer

Kept beside the work, never in the item's folder
(`tmp/ports/<name>/NOTES.md`), short and plain:

- **Result**: the last `script/prove` line.
- **What it took**: template, component, controller, motion, restyle or
  block; files and lines.
- **Decisions**: what departs from the original and why.
- **Left out**: what the original does that the port does not, and why.
- **Poetry gap**: one line for each thing a Poetry component lacked.
- **Fidelity**: high, medium or low, and where it differs.
- **Unsure about**: what a reviewer should look at first.

## When more than the item has to be proven

`script/prove` also proves every item that builds on the port or shows
it in a demo. What every item stands on is different: the pilot host's
own layout, the bundle, the scripts. A change there is proven with
`script/prove --all`. When Poetry moves, or `poetry:install` runs again
and rewrites the pilot host's copies of Poetry's styles and skills,
`script/prove --status` says what the change reaches and why, and
`script/prove --stale` proves those; `script/prove --changed` reads a
change to those copies too. Do not edit an item while a proof runs: the
run notices, records the item as unproven, and fails.
