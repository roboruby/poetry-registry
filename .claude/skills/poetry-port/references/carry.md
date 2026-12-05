# carry - an original that changed after it was ported

Every port pins the version of the original it was made from (`sha256:`
under `source:` in item.yml). The pin is no part of the item's version,
so pinning again changes nothing an app installs.

```sh
script/upstream_drift                 # every origin fetched again; tmp/upstream/REPORT.md
script/upstream_drift <name>          # one port
script/upstream_drift --accept <name> # pin the version served now
```

The report sorts each port whose original moved:

- **metadata only**: the files are the same (a dependency's version, a
  description). Nothing to carry: `--accept`.
- **imports or whitespace only**: read the diff once to be sure, then
  `--accept`.
- **code**: the files' diff is beside the report
  (`tmp/upstream/<name>/<old>..<new>.diff`), when the pinned version is
  on hand.
- **gone** or **unreachable**: the port stands; say so and leave the pin.

## Carrying a code change

Carry the change. Do not port the item again: the port holds decisions
(tokens, composition, accessibility) a fresh port would lose.

1. Read the diff, then the port. Sort each hunk:
   - **shows or acts**: a class, a size, a behaviour, markup, an option,
     a default. Carry it, through the same rules as a port: a new raw
     colour becomes a token, a new library component becomes Poetry's.
   - **does not reach the port**: React plumbing, a type, an import, a
     refactor with the same output, a part the port left out on purpose.
     Say so in a line.
   - **the port already differs here on purpose**: keep the port's way,
     and check the reason still holds.
2. Change the port, and its demo when the original's example changed.
3. `script/prove --refresh --tidy <name>`. It proves what builds on the
   port too. Add to its `probe.rb` when the change is one of behaviour.
4. Look at the screenshot against the stored one. Keep the stored one
   when nothing visible moved.
5. `script/upstream_drift --accept <name>`, then `script/prove <name>`
   once more: the pin is part of what the rules read. `--accept` pins
   what the origin serves at that moment, which can be newer than the
   version read (one original moved twice in a day): hold the pin it
   prints to the second name of the diff that was read, and read the
   further change before keeping a pin that differs. Where many ports
   are pinned again and nothing they draw changed, the whole catalog's
   rules (`script/build_registry && script/check_registry`) are the
   check: the pin is no part of what a demo is proven against.
6. Notes: what was carried, what was not and why.

Where the original keeps something in component state that the port
sends to the server (a clicked row, a picked option), carry it through
the request: a hidden field the controller fills and an option the host
hands back, or the pick is gone at the next render. Where upstream
changes a default that a host already using the port will see (a
favicon no longer fetched, media held until play), say so in the notes
and in the item's docs.

A change that only reads the new upstream and judges it not to matter is
also an `--accept`, with the reason in the notes. A port is never
re-pinned without the change being read.

## Old against new

The surest way to know whether an upstream change shows is to run the
old and the new original side by side and compare them: both are the
same component with the same content, so every difference is the
change. Where that harness is on hand, use it before reading the diff.
