# community_astryx_component_comment_pin - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_comment_pin (`astryx_component_comment_pin`)

Class: Community::AstryxComponentCommentPin::Component - BEM block `community-astryx_component_comment_pin`.
- `disabled:` (boolean) - default false - Half opacity, aria-disabled, no tooltip, and none of the host's actions.
- `highlighted:` (boolean) - default false - Draws a 2px ring in the primary colour: the pin whose thread is open.
- `label:` (string) - required - The action's name, read by assistive tech and shown in the tooltip above the pin.
- `participants:` (any) - default [] - Distinct people, lead first, as hashes with id:, name: and optional src:.
- `size:` (symbol) - one of sm|md|lg, default "sm" - sm, md or lg: a 28, 32 or 36px pin with 20, 24 or 28px circles.
- `thread_count:` (integer) - default 1 - Threads this pin stands for. Above 1 the group form shows the total.
- `unread_count:` (integer) - default 0 - Threads with unread activity, capped at thread_count. Above 0 shows the unread dot.
- PART `astryx-component-comment-pin` - The button: a speech-bubble pill with its bottom-start corner at 2px. With a tooltip it is the tooltip's trigger (slot tooltip-trigger), found by its class | states: data-size=sm|md|lg (always); data-grouped (set for more than one thread); data-unread (set when any thread is unread); data-highlighted (set while it is the current target); data-disabled (set when disabled)
- PART `astryx-component-comment-pin-faces` - The participants' circles, hidden from assistive tech
- PART `astryx-component-comment-pin-trailing` - The thread total and the unread dot, hidden from assistive tech
- PART `astryx-component-comment-pin-count` - The thread total, in tabular numbers
- RULE: label: is the pin's accessible name and its tooltip: say what it opens (Open comment from Maya Chen) and add grouped or unread context.
- RULE: Pass every distinct participant, lead first: the pin shows the first for one thread, and up to three circles for a group, an ellipsis circle in place of the rest.
- RULE: The pin has no coordinates and opens nothing. Place it with classes on the pin and give it the host's data action, or command and commandfor.
- RULE: highlighted: is visual only. Pass it while the area the pin opens is open, and put aria-expanded on the pin yourself.
