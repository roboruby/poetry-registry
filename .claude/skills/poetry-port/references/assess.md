# assess - before a line is written

```sh
script/port_start @registry item
```

It prints the names the port takes, fetches the original and keeps it as
it was served (`tmp/upstream/<name>/`, its files under `source/`), reads
the license from the repository, and writes `registry/items/<name>/item.yml`
with the origin pinned to the version fetched, and `LICENSE`. The first
port of a library names the item's address and the repository
(`--url`, `--repository owner/name`). Read every file under `source/`
before deciding anything: the registry's own label for an item (its type,
its tier) overstated the work in 7 of the first 12 ports.

## 1. The license, first

- It comes from the repository confirmed to hold the registry, never from
  the registry's own word. Allowed: MIT, Apache-2.0, BSD, ISC, Unlicense.
  `script/port_start` stops on any other.
- Brand logos and product names in the content stay as the origin has
  them. The item's name is the origin's, so a product name in it stays.
- A block re-served from another registry credits both origins
  (`sources:` in item.yml, each with its `notice:` file).
- Images, textures and fonts are never bundled, whatever the code's
  license says: the port takes a `src:` option or a URL.

Stop here when the license forbids redistribution, or when its real
engine sits in a file the registry does not list as code. Company logos
and product names never stop a port: they are carried as the original
has them, never stripped or renamed, and the docs say the mark is its
owner's trademark.

## 2. Is there anything to port

An item with nothing a Rails host renders or runs is skipped, with one
line of why: a React hook with no markup, a type file, a re-export, a
framework adapter, a dependency of the React runtime, a theme file. 114
of 1,037 items of the ten largest libraries were skips.

- **A twin** is the same UI served once per framework (a Next.js, a
  React Router, a TanStack and a Vue copy; a hooks copy of a CSS item).
  Compare the markup and the stylesheet with the item already ported: when
  they are the same it is ported once, and the twins are skipped "same UI
  as `<name>`". A copy whose look differs is its own port.
- **An example** (`registry:example`) is often the demo of another item.
  Port it only when it is something a host would install by itself.
- **A lib that carries code its library's components need** becomes a
  helper module or a Stimulus controller of the item that needs it.

## 3. The cheapest honest shape

What the React code does decides what the port is.

| In the original | In the port |
|---|---|
| Static markup with props | A component (`component.rb`, a template, `style.rb`), no JavaScript |
| Context, `useMemo`, controlled props, refs for layout | Nothing. React plumbing is not state |
| A callback prop (`onClick`, `onSubmit`, `onChange`) | A URL the control posts to, or an event a controller dispatches. Never inline JavaScript |
| A check only the browser can make | A server pattern |
| State that changes after the page loads | A small Stimulus controller |
| A fade or a slide | A CSS keyframe or a Tailwind transition |
| Springs, scroll-linked values, drag, layout animation, canvas | poetry-motion. Where it ships the effect (a dock, a ticker, an animated list, a marquee, a globe), compose it |
| A restyle of something Poetry already has | One stylesheet over Poetry's `data-slot` names, in the item's `css`, scoped to a class named for the item (`type: registry:style`, `restyles: card`). Never a second component |
| A page section with its own sample content | A block: one partial under `app/views/blocks/`, its sample data a local array at its top, adapted in place by the host |
| A section a host passes data to (props in the original) | A component with options, whatever the registry calls it |
| A client app with a library inside (a rich text editor) | An island (poetry-island). Not a community item today |

Signals that mislead: `autoPlay` on a video is not a timer; a
motion-library import may be one blink a keyframe does; a dependency can
hide in a `.txt` file the registry does not list.

## 4. What it builds on

`script/port_start` lists what the original names under
`registryDependencies` and which of it the registry holds.

- **In the registry**: read that port, compose it through its helper or
  its component, never copy it, and name it under `registryDependencies:`
  in item.yml. That list is written by hand for community items only;
  the build works out the Poetry components and gems from the files.
- **Not in the registry**: Poetry's own component where it ships one,
  else part of this port, said in the notes.
- Check each entry against the original's imports before believing it:
  the registry's lists were wrong in five of nine items of one batch.

## 5. What to say before porting

One line, kept with the notes: the shape chosen (template, component,
controller, motion, restyle, block) and why, what the port builds on,
and what in the original is most likely to go wrong (a behaviour that has
to be read from its runtime, a slot API, a data list, a composition over
a Poetry component that may not do what the original does).
