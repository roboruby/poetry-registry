# community_kibo_ui_combobox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_combobox (`kibo_ui_combobox`)

Class: Community::KiboUiCombobox::Component - BEM block `community-kibo_ui_combobox`.
- `create_new:` (boolean) - default false - Offers Create new <type>: "<query>" when a query matches nothing.
- `data:` (any) - default [] - The entries: { label:, value: } hashes (string keys work).
- `empty_text:` (string) - What the list says when nothing matches; "No <type> found." when blank.
- `id:` (string) - The trigger's DOM id, for a label and for a page control that names the combobox.
- `label:` (string) - The trigger's accessible name; type: with a capital when blank.
- `name:` (string) - The form parameter the chosen value submits as.
- `open:` (boolean) - default false - Renders the list open.
- `placeholder:` (string) - The trigger's words while nothing is chosen; "Select <type>..." when blank.
- `search_placeholder:` (string) - The search box's placeholder; "Search <type>..." when blank.
- `trigger_class:` (string) - Classes for the trigger, such as a width (w-[300px], w-full).
- `type:` (string) - default "item", required - What an entry is ("framework"), for the words.
- `value:` (string) - The chosen entry's value; none chosen when blank.
- PART `kibo-ui-combobox` - The root around Poetry's Combobox and the create row's template
- PART `kibo-ui-combobox-create` - The template of the create row's plus and words: the controller builds the row from an entry of the list and it
- WIRING root: `community--kibo-ui-combobox` registers; values value, open, create_label (if create_new); actions changed on poetry:combobox:change, selected on poetry:combobox:select, opened on poetry:combobox:open, closed on poetry:combobox:closed, morphed on turbo:morph-element
- WIRING create: `community--kibo-ui-combobox` targets create
- RULE: data: is an array of { label:, value: } hashes, at least one; values are unique. type: names an entry ("framework") and makes the trigger's, the search box's and the empty list's words.
- RULE: value: is the chosen entry's value; name: submits it in a form. Listen for community--kibo-ui-combobox:change (detail { value }) to act on a person's pick.
- RULE: create_new: true offers to create an entry a query matches nothing of; :create (detail { value }) carries it, and it lives in the page only, so persist it from that event.
