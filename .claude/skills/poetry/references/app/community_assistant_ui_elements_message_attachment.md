# community_assistant_ui_elements_message_attachment - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_message_attachment (`assistant_ui_elements_message_attachment`)

Class: Community::AssistantUiElementsMessageAttachment::Component - BEM block `community-assistant_ui_elements_message_attachment`.
- `attachments:` (any) - default [] - Attachments {id:, type:, name:, size:, pages:, src:, url:}.
- `image_origins:` (any) - Origins a thumbnail may load from, such as ["https://cdn.example.com"]; ["*"] is every one.
- PART `assistant-ui-elements-message-attachment` - The stack
- PART `assistant-ui-elements-message-attachment-item` - One tile | states: data-type=image|document|file (the attachment's type)
- PART `assistant-ui-elements-message-attachment-thumb` - The image thumbnail
- PART `assistant-ui-elements-message-attachment-name` - The file name
- PART `assistant-ui-elements-message-attachment-meta` - Size and pages
- PART `assistant-ui-elements-message-attachment-icon` - The icon
- RULE: attachments: are hashes {id:, type:, name:, size:, pages:, src:, url:}; type is image, document or file (anything else is a file).
- RULE: A tile is a link only when url: passes AssistantUiElementsHrefHelper.safe_href.
- RULE: An image's src: on another host is drawn only when image_origins: lists its origin (["https://cdn.example.com"]; ["*"] is every one); a path on the page's host, a data: image and a blob: URL always are.
- RULE: Each tile's DOM id is attachment_<id>.
