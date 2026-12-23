# community_assistant_ui_attachment - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_attachment (`assistant_ui_attachment`)

Class: Community::AssistantUiAttachment::Component - BEM block `community-assistant_ui_attachment`.
- `attachments:` (any) - default [] - The tiles, an array of attachment hashes.
- `input_id:` (string) - The id of the host's file input the add button opens (piece: :add).
- `piece:` (symbol) - one of attachments|add, default "attachments" - attachments (the row of tiles) or add (the add-attachment button).
- `remove_url:` (string) - Where a composer tile's remove button posts (DELETE, attachment_id); without it, no remove button.
- `source:` (symbol) - one of message|composer, default "message" - Where the row sits: message or composer.
- PART `assistant-ui-attachment` - The row of tiles; empty, it hides | states: data-source=message|composer (always)
- PART `assistant-ui-attachment-item` - One attachment: its tile and, in the composer, its remove button | states: data-status=running|complete|error (always); data-type=image|document|file (always)
- PART `assistant-ui-attachment-overlay` - The uploading or failed veil over the thumbnail
- PART `assistant-ui-attachment-preview` - The full-size image inside the preview dialog
- PART `assistant-ui-attachment-remove` - The composer tile's remove button, a submit button of the form the row sits in
- PART `assistant-ui-attachment-add` - The add-attachment button (piece: :add)
- RULE: attachments: is an array of {id:, type: image|document|file, name:, content_type:, src:, status: running|complete|error, error:} hashes (string keys work too); an image with src: opens a preview, everything else shows a file glyph.
- RULE: source: :message for a sent message's row, :composer for the composer's row; remove_url: adds a remove button to each composer tile, which expects the row inside a form (the message form): it submits that form as a DELETE (_method=delete) to remove_url with ?attachment_id=<id>. piece: :add with input_id: is the add button for the host's file input.
