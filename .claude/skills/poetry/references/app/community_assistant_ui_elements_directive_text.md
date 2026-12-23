# community_assistant_ui_elements_directive_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_directive_text (`assistant_ui_elements_directive_text`)

Class: Community::AssistantUiElementsDirectiveText::Component - BEM block `community-assistant_ui_elements_directive_text`.
- `fallback_icon:` (string) - The lucide icon name for a type icons: does not list.
- `icons:` (any) - default {} - Maps a directive type to a lucide icon name.
- `text:` (string) - default "" - The text, with :type[label]{name=id} directives.
- PART `assistant-ui-elements-directive-text` - The inline root
- PART `assistant-ui-elements-directive-text-chip` - A mention chip, a Poetry badge with data-directive-type and data-directive-id
- RULE: text: uses :type[label] with an optional {name=id}; icons: maps a type string to a lucide icon name and fallback_icon: is the lucide name for any other type. The component is an inline span: place it inside a paragraph.
