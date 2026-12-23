# community_reui_filters - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_filters (`reui_filters`)

Class: Community::ReuiFilters::Component - BEM block `community-reui_filters`.
- `advanced_align:` (symbol) - default "start" - The advanced popover's alignment: start, center or end.
- `advanced_mode:` (symbol) - one of popover|inline, default "popover" - popover (off a trigger) or inline (in place).
- `fields:` (any) - default [] - The field schema: a list of hashes.
- `max_path_segments:` (integer) - default 3 - How many names a shortened path keeps.
- `name:` (string) - The form parameter a hidden input submits the query as, in JSON.
- `operator_labels:` (any) - default {} - Operator words by value.
- `panel_class:` (string) - Classes for the builder's panel (its popover when it has one): the cell widths, [--filter-field-width:9rem] and its siblings.
- `path_collapse:` (symbol) - default "none" - none, start or middle: how a long path is shortened.
- `reorderable:` (boolean) - default false - Rows of the builder can be dragged and moved.
- `show_clear:` (boolean) - default false - A Clear button once the chip row holds a filter.
- `size:` (symbol) - one of default|sm, default "default" - default or sm: the controls' rung.
- `value:` (any) - The query: a hash (Query.query) or its JSON.
- `variant:` (symbol) - one of basic|advanced, default "basic" - basic (a chip row) or advanced (the condition builder).
- PART `reui-filters` - The root: the bar or the builder, the hidden input and the templates | states: data-variant=basic|advanced (always); data-compact (the query holds a rule (Add filter shows its icon only))
- PART `reui-filters-bar` - The chip row with Add filter and Clear
- PART `reui-filters-toolbar` - The toolbar of chips
- PART `reui-filters-chip` - One rule as a chip: a button group | states: data-incomplete (the rule has no condition yet); data-rule-id (the rule's id)
- PART `reui-filters-segment` - A chip's field, condition or value segment | states: data-empty (the value segment holds no value)
- PART `reui-filters-add` - The Add filter button
- PART `reui-filters-clear` - The Clear button
- PART `reui-filters-panel` - The condition builder | states: data-mode=popover|inline (always)
- PART `reui-filters-row` - One rule of the builder | states: data-depth (its nesting); data-drop-edge (a drop lands before or after it)
- PART `reui-filters-group` - A nested group's card | states: data-drop-into (a drop lands in it)
- PART `reui-filters-editor` - A value editor, cloned into its popover when it opens
- PART `reui-filters-status` - The polite live region
- PART `reui-filters-input` - The hidden input carrying the query, with name:
- PART `reui-filters-templates` - The parts the controller clones
- WIRING root: `community--reui-filters` registers; values query, schema, words, settings; actions command on command
- WIRING input: `community--reui-filters` targets input
- WIRING status: `community--reui-filters` targets status
- RULE: fields: is the schema: id:, label:, icon: (a Lucide name), then fields: for a branch or type: (:text, :number, :range, :select, :multiselect, :boolean) with options: for the option types.
- RULE: value: is the query: Community::ReuiFilters::Query.query([Query.rule(id:, path:, operator:, value:)]); Query.match?(record, query) filters records on the server.
- RULE: Give it name: inside a form and the query submits as JSON; Query.parse reads it back.
- RULE: variant: :advanced draws the condition builder (nested groups); advanced_mode: :inline puts it in place.
- RULE: Listen for community--reui-filters:change (detail { value, reason }) to act on a person's edit.
