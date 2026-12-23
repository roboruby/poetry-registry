# community_reui_cascader - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_cascader (`reui_cascader`)

Class: Community::ReuiCascader::Component - BEM block `community-reui_cascader`.
- `cascade:` (boolean) - default false - With multiple: and selectable: :any, choosing a branch chooses its subtree, and a branch reads partly chosen while some of it is.
- `close_on_select:` (boolean) - default true - A single choice closes the popover.
- `cursor:` (string) - With level:, the page these rows answer.
- `disabled:` (boolean) - default false - The trigger cannot be pressed.
- `expanded:` (any) - default [] - In tree mode, the branches shown open.
- `indicator:` (boolean) - default true - Draws the single choice's check and keeps its gutter; false leaves both out.
- `inline:` (boolean) - default false - Renders the panel in place, always open, with no trigger or popover of its own.
- `items:` (any) - default [] - The tree: node hashes, each with its children:.
- `level:` (string) - Renders only the rows of items: under this parent value, as a url: answers; the top level is "".
- `max:` (integer) - With multiple:, the most values a person may choose.
- `mode:` (symbol) - default "drill" - drill shows one level at a time; tree the whole tree, branches expanding.
- `multiple:` (boolean) - default false - Chooses many values: rows take a checkbox and the panel stays open.
- `name:` (string) - The form parameter the value submits as (name[] with multiple:).
- `next_cursor:` (string) - With level:, the next page's cursor: a Load more row asks for it.
- `path:` (any) - default [] - The level the panel starts on: the values from the top down.
- `placeholder:` (string) - The trigger's words while nothing is chosen, when the block writes none.
- `reveal_selected:` (boolean) - default true - Opening goes to the level holding the choice.
- `search_scope:` (symbol) - one of level|deep|global, default "level" - What a query searches: the level on screen, deep below it too, or global the whole tree.
- `selectable:` (any) - default "leaf" - Which nodes may be chosen: :leaf, :any, or a callable asked with the node's hash.
- `trigger_label:` (string) - The trigger's accessible name, when the block writes no trigger.
- `url:` (string) - Where a level is loaded from: a GET with ?parent=<value> (none for the top) and &cursor=, answered with reui_cascader(level:) rows.
- `value:` (any) - The chosen value; an array of them with multiple: true. Nothing chosen when blank.
- PART `reui-cascader` - The root: the trigger and its popover, or the panel inline | states: data-mode (the mode); data-empty (nothing is chosen); data-inline (inline: true)
- PART `reui-cascader-trigger-icon` - The trigger's chevron
- PART `reui-cascader-value` - cascader.selection: the chosen path, the count, or the placeholder | states: data-display=path|leaf|count|list (always)
- PART `reui-cascader-panel` - cascader.panel: the nav, the list and anything after it; the controller works here | states: data-mode (the mode); data-unloaded (the top level is still to be loaded)
- PART `reui-cascader-nav` - cascader.nav: the search row's band
- PART `reui-cascader-input-row` - The back button, the field and the key hint
- PART `reui-cascader-back` - Goes up a level; hidden at the top
- PART `reui-cascader-input` - cascader.input: the search field, the list's combobox
- PART `reui-cascader-hint` - The key hint the field is described by
- PART `reui-cascader-breadcrumb` - cascader.breadcrumb: the trail to the level on screen; hidden at the top
- PART `reui-cascader-crumb` - One step of the trail: a button, or the current level
- PART `reui-cascader-empty` - cascader.empty: what the list says when it has no rows | states: data-state=empty|loading|error (always)
- PART `reui-cascader-retry` - Loads a level that failed again
- PART `reui-cascader-list-shell` - The list's bound
- PART `reui-cascader-list` - cascader.list: the listbox (a tree in tree mode) the rows sit in | states: data-search (deep while a deep or global search lists rows from many levels)
- PART `reui-cascader-item` - One row: data-value, data-parent, data-depth, and data-branch on a branch | states: data-state=selected|partial|unselected (always); data-selected (the row is chosen); data-indeterminate (some of the branch is chosen); data-highlighted (the active row); data-disabled (it or an ancestor is disabled); data-expanded (an open branch in tree mode); data-more (the Load more row)
- PART `reui-cascader-item-icon` - The row's icon
- PART `reui-cascader-item-label` - The row's label
- PART `reui-cascader-item-description` - The line under the label
- PART `reui-cascader-item-path` - The row's ancestors, shown under a deep search's hit
- PART `reui-cascader-item-details` - What a screen reader hears after the label: the count and that it opens
- PART `reui-cascader-item-count` - A branch's count, or the chosen count under it with multiple: | states: data-selected-count (the number counts chosen values)
- PART `reui-cascader-item-chevron` - A drill branch's chevron; a spinner while its level loads | states: data-state=idle|loading|error (always)
- PART `reui-cascader-item-expander` - A tree branch's expander | states: data-state=idle|loading|error (always)
- PART `reui-cascader-item-indicator` - The check of a single choice, or the checkbox of many
- PART `reui-cascader-item-checkbox` - The checkbox, leading in a tree
- PART `reui-cascader-item-body` - The label, description and path, stacked
- PART `reui-cascader-item-path-part` - One ancestor in a row's path
- PART `reui-cascader-item-trailing` - A drill branch's count and chevron
- PART `reui-cascader-expander-spacer` - A tree leaf's empty expander box, keeping the labels in line
- PART `reui-cascader-checkbox-spacer` - The box's room on a tree row nobody may choose
- PART `reui-cascader-empty-text` - The empty state's words
- PART `reui-cascader-empty-loading` - The words while the level loads
- PART `reui-cascader-empty-error` - The words and Retry when the level failed
- PART `reui-cascader-list-bounds` - The list's height: the room under the trigger, 24rem at most
- PART `reui-cascader-list-scroll` - The list's scrollport
- PART `reui-cascader-more-text` - The Load more row's words
- PART `reui-cascader-more-loading` - The Load more row's words while it loads
- PART `reui-cascader-more-error` - The Load more row's words when it failed
- PART `reui-cascader-more-retry` - The Load more row's Retry
- PART `reui-cascader-value-placeholder` - The trigger's words while nothing is chosen
- PART `reui-cascader-value-icon` - The chosen node's icon in the trigger
- PART `reui-cascader-value-list` - A :list value: the names and the count
- PART `reui-cascader-value-names` - The chosen names, joined
- PART `reui-cascader-value-count` - The number of chosen leaves
- PART `reui-cascader-group` - cascader.group: a named run of composed rows
- PART `reui-cascader-label` - cascader.label: a heading, the group's name inside one
- PART `reui-cascader-separator` - cascader.separator: a rule between runs
- PART `reui-cascader-status` - cascader.status: the polite live region naming the level and the results
- PART `reui-cascader-fields` - The hidden inputs that submit the value with name:
- PART `reui-cascader-templates` - The pieces the controller builds the value and the trail from
- PART `reui-cascader-level` - A url: answer: the rows of one level (and its Load more row) in a template | states: data-parent (the parent value); data-cursor (the page asked for); data-next-cursor (the next page's cursor)
- WIRING root: `community--reui-cascader` registers; values value, path, expanded, mode, multiple, cascade, max, search_scope, close_on_select, reveal_selected, inline, url, panel, name, labels; actions command on command, opened on poetry:popover:open, closed on poetry:popover:closed, morphed on turbo:morph-element
- WIRING value: `community--reui-cascader` targets display
- WIRING fields: `community--reui-cascader` targets fields
- RULE: items: is a tree of { value:, label:, icon:, description:, children:, disabled:, count:, keywords: } hashes; icon: is a Lucide name or markup. Values are unique across the tree.
- RULE: Without a block it renders the trigger and the panel; with one, write the parts: cascader.trigger { cascader.selection }, cascader.popup { cascader.panel { nav { input }, breadcrumb, empty, list { rows }, status } }.
- RULE: value: is the chosen value (an array with multiple: true); name: submits it. Listen for community--reui-cascader:change (detail { value, path, reason }) to act on a person's choice.
- RULE: mode: :tree shows the whole tree with branches that expand (expanded: opens some); multiple: true with cascade: true and selectable: :any chooses a branch with its subtree.
- RULE: inline: true renders the panel in place with no trigger or popover, for a page's own popover.
- RULE: Give every trigger a name (trigger_label: or "aria-label":): its text is the value, not what the field is for.
