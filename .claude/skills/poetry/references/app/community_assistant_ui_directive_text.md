# community_assistant_ui_directive_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_directive_text (`assistant_ui_directive_text`)

Class: Community::AssistantUiDirectiveText::Component - BEM block `community-assistant_ui_directive_text`.
- `fallback_icon:` (string) - The lucide icon name for a type icons: does not list.
- `icons:` (any) - default {} - Maps a directive type to a lucide icon name.
- `part:` (any) - required - The text part, a hash with symbol or string keys.
- PART `assistant-ui-directive-text` - The text part root; "part_<id>" when the part has an id | states: data-status=running|complete|error (the part's status)
- RULE: part: is a text part hash {id:, type: "text", text:, status:}, symbol or string keys; icons: maps a directive type to a lucide icon name and fallback_icon: names the icon for any other type.
