# community_cult_ui_toolbar_expandable - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_toolbar_expandable (`cult_ui_toolbar_expandable`)

Class: Community::CultUiToolbarExpandable::Component - BEM block `community-cult_ui_toolbar_expandable`.
Slot REQUIRED: with_step (at least one step) - a call without it raises.
- `active:` (string) - The value of the step rendered open; blank renders the toolbar closed.
- `badge:` (string) - The words of the outline badge above the toolbar; none when blank.
- `label:` (string) - The step bar's accessible name; "Steps" when blank.
Slots: steps (One step: value: (its key), title:, description:; the block is the content under the description in the step's card.; many; with_step yields NOTHING to the block - no |param|, write content directly; with_step keywords: value:, title:, description: ONLY).
- PART `cult-ui-toolbar-expandable` - The toolbar with its badge above | states: data-open (a step's panel is showing); data-closed (only the step bar shows)
- PART `cult-ui-toolbar-expandable-box` - The rounded, shadowed box: the panel above the step bar
- PART `cult-ui-toolbar-expandable-panel` - The clipping panel whose height springs open, between steps and shut
- PART `cult-ui-toolbar-expandable-inner` - The padded box the panel measures
- PART `cult-ui-toolbar-expandable-content` - One step's title and card; only the open step's shows
- PART `cult-ui-toolbar-expandable-heading` - The open step's title above its card
- PART `cult-ui-toolbar-expandable-card` - The muted card with the step's title, description and content
- PART `cult-ui-toolbar-expandable-body` - The card's stack: the title and description, then the content
- PART `cult-ui-toolbar-expandable-intro` - The step's title and description
- PART `cult-ui-toolbar-expandable-title` - The step's title in its card
- PART `cult-ui-toolbar-expandable-description` - The step's description
- PART `cult-ui-toolbar-expandable-step` - The step's own content
- PART `cult-ui-toolbar-expandable-bar` - The step bar: Poetry's scroll area under the edge fades | states: data-fade-left (more steps lie to the left); data-fade-right (more steps lie to the right)
- PART `cult-ui-toolbar-expandable-fade` - The aria-hidden layer whose edges fade the bar
- PART `cult-ui-toolbar-expandable-row` - The row of step buttons inside the scroll area
- PART `cult-ui-toolbar-expandable-trigger` - One step's button: its number and title | states: data-active (the step the toolbar shows, or showed before a collapse)
- PART `cult-ui-toolbar-expandable-number` - The step's number chip
- PART `cult-ui-toolbar-expandable-digit` - The step's number, tinted while its step is active
- PART `cult-ui-toolbar-expandable-label` - The step's title in the bar
- WIRING root: `community--cult-ui-toolbar-expandable` registers; actions command on command
- WIRING box: `community--cult-ui-toolbar-expandable` actions keydown on keydown; targets box
- WIRING panel: `community--cult-ui-toolbar-expandable` targets panel
- WIRING inner: `community--cult-ui-toolbar-expandable` targets inner
- WIRING content: `community--cult-ui-toolbar-expandable` targets content
- WIRING bar: `community--cult-ui-toolbar-expandable` targets bar
- WIRING trigger: `community--cult-ui-toolbar-expandable` actions toggle on click; targets trigger
- RULE: Each with_step takes value: (the step's key, what active: and the change event name), title: (the bar's label and the card's heading), description: and a block, the content under the description.
- RULE: active: names the step (its value) the server renders open; the toolbar is closed otherwise. badge: puts an outline badge above the toolbar.
- RULE: Page buttons drive it with command: and commandfor: its id: --toggle, --open (value: a step's value) and --reset. An element with data-cult-ui-toolbar-expandable-for: its id and data-cult-ui-toolbar-expandable-when: expanded or collapsed shows only in that state; one with data-cult-ui-toolbar-expandable-active: a word shows the open step's value, or that word when none is open.
- RULE: The toolbar is as wide as its container up to 24rem, 32rem from the sm breakpoint; the bar scrolls sideways when its steps are wider.
