# community_astryx_component_transfer_list_selector - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_transfer_list_selector (`astryx_component_transfer_list_selector`)

Class: Community::AstryxComponentTransferListSelector::Component - BEM block `community-astryx_component_transfer_list_selector`.
- `apply_label:` (string) - Staged only: the Apply button's words ("Apply").
- `available_empty_text:` (string) - Shown in an empty Available panel ("No available options").
- `available_label:` (string) - The Available panel's heading and name ("Available").
- `cancel_label:` (string) - Staged only: the Cancel button's words ("Cancel").
- `clear:` (boolean) - default false - Shows Clear, which removes every selected option that can move.
- `commit:` (symbol) - one of immediate|staged, default "immediate" - immediate commits each move with no footer; staged keeps a draft under Cancel and Apply.
- `control_class:` (string) - Classes on the trigger's box.
- `description:` (string) - Help text under the label, outside the panel.
- `disabled:` (boolean) - default false - Dims the field; the trigger keeps its tab stop and opens nothing, and nothing posts.
- `empty_search_text:` (any) - Shown in a panel the search empties ("No results"); markup the host marks safe renders as it is.
- `id:` (string) - required - The trigger's DOM id: the label's for; the list's ids start with it.
- `label:` (string) - required - The field's label outside the panel, which also names the panel and the list.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `loading:` (boolean) - default false - Busy: a spinner in the trigger, aria-busy on the panel, moves and Apply held.
- `name:` (string) - The form name: the committed value posts as name[], after a blank name[], in its order.
- `optional:` (boolean) - default false - Shows the Optional mark.
- `options:` (any) - The catalog: hashes of value:, label:, description: (searched, not shown), group:, transfer_disabled: and disabled_message:.
- `placement:` (symbol) - one of below|above|start|end, default "below" - Where the panel opens: below, above, start or end.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the trigger.
- `search:` (boolean) - default false - One search field that filters both panels by label, description and group.
- `search_label:` (string) - The search field's name ("Search <label>").
- `search_placeholder:` (string) - The search field's placeholder ("Search…").
- `select_all:` (boolean) - default false - Shows Add all, which adds every option that can move.
- `selected_empty_text:` (string) - Shown in an empty Selected panel ("No selected options").
- `selected_label:` (string) - The Selected panel's heading and name ("Selected").
- `size:` (symbol) - one of sm|md|lg, default "md" - The trigger's height: sm 28px, md 32px, lg 36px.
- `status:` (symbol) - error, warning or success, the field's status.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - default "attached" - attached, detached or tooltip.
- `trigger_label:` (string) - What the trigger shows, %{count} the number selected ("%{count} selected").
- `value:` (any) - The committed values, in their order (an array).
- `width:` (any) - The field's and the panel's one width: pixels, or a CSS length ("min(41rem, calc(100vw - 32px))").
- PART `astryx-component-transfer-list-selector` - The field: the complex selector's label, trigger and panel, and the posted values; as wide as width: | states: data-commit=immediate|staged (always); data-astryx-component-transfer-list-selector-width (set with width: - the name its <style> block is scoped to)
- PART `astryx-component-transfer-list-selector-surface` - The panel's column: the list over the footer; aria-busy while loading
- PART `astryx-component-transfer-list-selector-fieldset` - Around the list, scrolling inside the panel's height; aria-disabled when disabled | states: data-busy (set when loading: is)
- PART `astryx-component-transfer-list-selector-footer` - Staged only: Cancel and Apply at the end, ruled above
- PART `astryx-component-transfer-list-selector-values` - With name:, the hidden name[] fields, a blank one first
- WIRING root: `community--astryx-component-transfer-list-selector` (unless disabled) registers; values commit, value, name, trigger_label, loading
- WIRING values: `community--astryx-component-transfer-list-selector` (unless disabled) targets values
- RULE: options: is the whole catalog, hashes of value:, label:, description:, group:, transfer_disabled:, disabled_message:; value: is the selected values in order.
- RULE: commit: :immediate (the default) commits each move; commit: :staged waits for Apply. Never add your own footer.
- RULE: Listen for community--astryx-component-transfer-list-selector:change (detail { value }) to act on a commit.
- RULE: trigger_label: may hold %{count}, the number selected ("%{count} columns").
