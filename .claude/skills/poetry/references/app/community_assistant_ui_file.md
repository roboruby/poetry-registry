# community_assistant_ui_file - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_file (`assistant_ui_file`)

Class: Community::AssistantUiFile::Component - BEM block `community-assistant_ui_file`.
- `size:` (symbol) - one of sm|default|lg, default "default" - sm, default or lg padding and text.
- `variant:` (symbol) - one of outline|ghost|muted, default "outline" - outline (a border), ghost (none) or muted (a muted fill).
- `part:` (any) - required - The file part, a hash with symbol or string keys.
- PART `assistant-ui-file` - The root; "part_<id>" when the part has an id | states: data-status=running|complete|error (the part's status)
- PART `assistant-ui-file-icon` - The type icon
- PART `assistant-ui-file-name` - The file name, or a label from its type
- PART `assistant-ui-file-size` - The size, when the data is inline
- PART `assistant-ui-file-download` - The download link
- PART `assistant-ui-file-player` - The audio or video player
- RULE: part: is a file part hash {id:, type: "file", src:, name:, content_type:, source_type:, status:}, symbol or string keys; src: is an http(s)/blob URL, a data: URI or bare base64, source_type: "url", "id" or nil.
- RULE: An audio/* or video/* part with a playable src renders the media player; everything else the inline row.
