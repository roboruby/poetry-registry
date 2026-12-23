# community_assistant_ui_composer_trigger_popover - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_composer_trigger_popover (`assistant_ui_composer_trigger_popover`)

Class: Community::AssistantUiComposerTriggerPopover::Component - BEM block `community-assistant_ui_composer_trigger_popover`.
- `action_url:` (string) - Where a chosen item posts in action mode, as item_id and item_type.
- `back_label:` (string) - default "Back" - The back button's label.
- `categories:` (any) - default [] - An array of {id:, label:, items: [{id:, type:, label:, description:, icon:}]} hashes.
- `empty_categories_label:` (string) - default "No items available" - Shown when there are no categories.
- `empty_items_label:` (string) - default "No matching items" - Shown when no item matches.
- `fallback_icon:` (symbol) - default "sparkles" - The lucide icon when icon_map has no entry.
- `for:` (string) - required - The id of the composer textarea the popover binds to.
- `icon_map:` (any) - default {} - Category id or item icon key to a lucide icon name.
- `loading:` (boolean) - default false - The host is still fetching items.
- `loading_label:` (string) - default "Loading…" - Shown in an empty item list while loading: is true.
- `mode:` (symbol) - one of directive|action, default "directive" - directive writes the item into the textarea; action posts it to action_url:.
- `open:` (boolean) - default false - Server-renders the popover open (a saved page has no typing).
- `open_category:` (string) - With open:, the category whose items show instead of the categories.
- `remove_on_execute:` (boolean) - default false - In action mode, strip the trigger text instead of leaving the directive.
- `trigger:` (string) - default "/" - The character that opens the popover.
- PART `assistant-ui-composer-trigger-popover` - The panel anchored above the textarea | states: data-view=categories|items|search (which list shows)
- PART `assistant-ui-composer-trigger-popover-categories` - The categories listbox
- PART `assistant-ui-composer-trigger-popover-category` - One category option | states: data-highlighted=true (the highlighted option)
- PART `assistant-ui-composer-trigger-popover-items` - One category's items view, with its back button
- PART `assistant-ui-composer-trigger-popover-back` - The back button returning to the categories
- PART `assistant-ui-composer-trigger-popover-list` - One category's items listbox
- PART `assistant-ui-composer-trigger-popover-item` - One item option | states: data-highlighted=true (the highlighted option)
- PART `assistant-ui-composer-trigger-popover-empty` - The empty or loading line
- WIRING root: `community--assistant-ui-composer-trigger-popover` registers; values trigger, for, mode, remove_on_execute
- RULE: Render it inside a relative wrapper beside the textarea whose id is for:; it opens above that textarea.
- RULE: categories: is an array of {id:, label:, items: [{id:, type:, label:, description:, icon:}]} hashes, string or symbol keys.
- RULE: mode: :action posts item_id and item_type to action_url:; mode: :directive writes :type[label]{name=id} into the textarea.
