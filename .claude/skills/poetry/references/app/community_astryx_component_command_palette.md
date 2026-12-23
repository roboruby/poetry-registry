# community_astryx_component_command_palette - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_command_palette (`astryx_component_command_palette`)

Class: Community::AstryxComponentCommandPalette::Component - BEM block `community-astryx_component_command_palette`.
- `content_class:` (string) - Classes for the panel, such as a width (w-120) or a max height.
- `filter:` (boolean) - default true - Filters as the person types; false leaves the list to the host's own search.
- `id:` (string) - The embedded palette's base id: its input is <id>-input and its list <id>-list, and its root <id>-palette, which a button's commandfor names with command "--open", "--close" or "--toggle".
- `inline:` (boolean) - default false - Draws the panel in the page with no dialog (documentation previews).
- `input_label:` (string) - The search input's accessible name ("Search commands").
- `label:` (string) - The dialog's accessible name ("Command palette").
- `list_label:` (string) - The list's accessible name ("Commands").
- `open:` (boolean) - default false - Opens the dialog when the page arrives with it.
- `placeholder:` (string) - The search input's placeholder ("Search…").
- `value:` (string) - Seats the first highlight on the command with this value.
Slots: input_end (Content at the end of the search row, such as a shortcut's keys.), footer (The footer's content, in place of the key hints.).
- PART `astryx-component-command-palette` - The palette's root, around the trigger and the dialog or the panel
- PART `astryx-component-command-palette-panel` - The inline panel; in a dialog the panel is the dialog itself
- PART `astryx-component-command-palette-body` - The column inside the panel: the palette over the footer
- PART `astryx-component-command-palette-input-end` - The content at the end of the search row
- PART `astryx-component-command-palette-footer` - The footer row under the list
- PART `astryx-component-command-palette-hint` - One key hint of the default footer: its keys and its word
- WIRING root: `community--astryx-component-command-palette` registers; actions command on command
- RULE: Commands are poetry_command's: palette.with_item(value:) and palette.with_group(heading:) { |group| ... }, each value unique; a trailing shortcut goes in shortcut:, not in the label.
- RULE: Act on a pick by listening for poetry:command:select (detail.value); the palette closes itself.
- RULE: Open it with palette.with_trigger(...), or from any button with id: set: <button command="--open" commandfor="<id>-palette"> (also --close and --toggle).
- RULE: inline: true is for documentation previews only.
