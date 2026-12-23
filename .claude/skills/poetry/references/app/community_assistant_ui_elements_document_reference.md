# community_assistant_ui_elements_document_reference - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_document_reference (`assistant_ui_elements_document_reference`)

Class: Community::AssistantUiElementsDocumentReference::Component - BEM block `community-assistant_ui_elements_document_reference`.
- `active_anchor:` (integer) - The index of the anchor the reader clicked (the form's anchor); current while it is on the active page.
- `active_page:` (integer) - The page being shown; its first anchor is the current one.
- `anchors:` (any) - default [] - The cited passages: [{page:, quote:}].
- `jump_url:` (string) - Where an anchor submits (GET, as page and anchor). Absent: the anchors are plain rows.
- `pages:` (integer) - default 0 - How many pages the document has.
- `title:` (string) - The document's file name.
- PART `assistant-ui-elements-document-reference` - The card
- PART `assistant-ui-elements-document-reference-icon` - The file tile
- PART `assistant-ui-elements-document-reference-title` - The file name
- PART `assistant-ui-elements-document-reference-meta` - The page and citation counts
- PART `assistant-ui-elements-document-reference-anchor` - One cited passage | states: data-current (true on the one current anchor, which is highlighted); data-on-page (true on the active page's anchors)
- PART `assistant-ui-elements-document-reference-page` - The anchor's page number
- PART `assistant-ui-elements-document-reference-quote` - The quoted passage
- WIRING root: `community--assistant-ui-elements-document-reference` registers (if jump?); actions jump on click (if jump?)
- RULE: anchors: is [{page:, quote:}]; several may cite one page, and one is current and highlighted: the first on active_page:, or the one at active_anchor: (its index) when that anchor is on the active page.
- RULE: jump_url: makes each anchor a submit button (GET, as page, with the clicked anchor's index as anchor); pass params[:anchor] back as active_anchor:. Leave jump_url: off for a read-only card.
