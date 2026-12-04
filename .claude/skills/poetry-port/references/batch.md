# batch - many ports at once

One agent orchestrates: it stages, triages, launches a worker for each
item, reviews what comes back, and lands it. It never ports an item in
its own context, which is for triage, review and the report. The run
that ported 907 items of the ten largest libraries in eleven hours
worked this way, with a rig outside this repository; the steps below are
the same steps on this repository's own scripts, run end to end for one
port so far.

## Before any worker starts

1. **List and sort.** For every item: `script/port_start` in a scratch
   checkout, or the registry's index, to know its files and what it
   builds on. Then, before triage:
   - skips: nothing a Rails host renders or runs (`references/assess.md`);
   - twins: compare the markup and stylesheet with the item already
     ported, and send only the ones that differ. A batch of twins never
     needs an orchestrator;
   - what it builds on, checked against its imports, not the registry's
     list.
2. **Order by dependency.** An item that builds on another goes after it
   has landed, so the worker composes the merged port.
3. **Settle the library's pattern first.** For a library with no section
   in `references/libraries.md`: port three items that differ, by the
   stronger model, run each original beside its port in a browser, write
   the section, and review it before anything else is launched. A rule
   written from reading alone was copied into 447 icons, and 157 had to
   be brought back.

## One checkout per worker

Two ports in one checkout share a pilot host, a stylesheet build and an
install record, and two stylesheet builds at once corrupt each other.
Each worker gets a git worktree of this repository:

```sh
git worktree add --detach ../port-work/w1 HEAD   # 6 seconds, about 115 MB
```

- The Gemfile reads Poetry from `../poetry` beside the checkout: put a
  link to the Poetry checkout beside the worktrees. The worktree's lock
  file then names the link's path; that change is the worktree's own and
  never lands.
- Keep worktrees outside any folder a notes application indexes.
- A worker writes only `registry/items/<name>/` in its own worktree, and
  runs only that worktree's scripts.
- At most nine workers at a time on an eight-processor machine; each
  `script/prove` starts a Rails host and a browser.

## Which model ports what

Triage on what the item can get wrong, not on its size or the
registry's label for it.

- **The stronger model**: shape judgment, composition over Poetry or
  poetry-motion, a slot API, behaviour that has to be read from the
  original's runtime, a block that carries a data list, the first items
  of a library.
- **The faster model**: an item whose shape the brief settles (a merged
  sibling to copy, a library convention, a restyle with its slot map
  given).

Measured over the 907: the faster model took about two minutes a port
and the stronger about four (medians), both far below the cost of a
review that has to send a port back. The faster model's misses were all
judgment, and most showed only in the screenshot: a token pair that
collapsed to one colour, a frame painted over its content, a demo shrunk
by the host's flex row, a block built as a component, a Poetry component
composed where it could not do what the original does. About a quarter
of the ports that were not icons were edited by the reviewer before they
landed.

## The worker's brief

Short, and the same for every worker but for its item:

- Load the `poetry-port` skill and follow it. Name the library's section
  and the merged sibling to copy.
- The item: `script/port_start @registry item` in its own worktree, then
  read every file under `tmp/upstream/<name>/source/`.
- Write only `registry/items/<name>/`. Loop on
  `script/prove --refresh --tidy <name>` until it passes; open the
  screenshot every time; finish with `--install`.
- An interactive item gets a `probe.rb`. Give the worker the selectors
  and the steps the review will hinge on.
- Notes at `tmp/ports/<name>/NOTES.md` (`references/check.md`).
- Reply in at most fifteen lines: the last `script/prove` line, the
  files written, the shape chosen and why, the fidelity estimate, and
  what a reviewer should look at first.

A worker that has not returned in 25 minutes is asked once for its
state; at 40 minutes a fresh worker of the other model starts from what
is in the folder.

## Review each port as it comes back

The worker's `script/prove` has already loaded, audited, framed and
installed the port, so the review is for what a check cannot judge:

- the shape against the original's source;
- the screenshot at both widths, against the original's page;
- what the original does that the port does not, and whether the notes
  say so;
- the probe: does it drive what matters, and would it fail if the
  behaviour broke;
- the worker's own "unsure about".

Then one of: accept; fix it yourself when the fix is a few lines you are
sure of (never a raw colour: a collapsed token pair becomes another
token pair), and prove again; send it back with exact notes, once;
reassign to the other model when the shape itself is wrong.

Every item ends with one line: `Verdict: merge`,
`Verdict: skip - <why>`, or `Verdict: hold - <what it lacks>`. Hold, not
skip, when what the item builds on is not merged yet: it is tried again
once that lands. A gap in a Poetry component gets one line beginning
"Poetry gap:".

## Land

```sh
script/port_land ../port-work/w1 ../port-work/w2 ...   # each finished port's folder, and no other file
script/prove --refresh --tidy --install <the names it printed>
```

One `poetry:add` for all that landed, one pilot host, one browser.
Landing and proving one port took 85 seconds; a batch merge used to cost
six to seven minutes, most of it building and checking the whole catalog
three times. Commit when it passes. Reset the worktrees to the new head
before the next batch.

## The report

A table (item, model and why in a few words, worker minutes, what the
review did, verdict), what the triage got right and wrong in hindsight,
the wall clock from the first launch to the last verdict, and what the
next batch should do differently. Anything a later batch needs to know
goes into `references/libraries.md` or `references/traps.md` in the same
change: a lesson kept only in a report is learned again.
