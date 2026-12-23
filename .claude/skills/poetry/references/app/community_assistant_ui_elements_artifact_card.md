# community_assistant_ui_elements_artifact_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_artifact_card (`assistant_ui_elements_artifact_card`)

Class: Community::AssistantUiElementsArtifactCard::Component - BEM block `community-assistant_ui_elements_artifact_card`.
- `generating:` (boolean) - default false - Shows the writing state: pulsing tile and a shimmering word count.
- `meta:` (string) - default "" - The finished line under the title, such as "Document · 1,240 words · v3".
- `title:` (string) - required - The document's title.
- `words:` (integer) - default 0 - The word count shown while generating.
- PART `assistant-ui-elements-artifact-card` - The card | states: data-status=generating|complete (always)
- RULE: The server sets generating: and words:; replace the card by Turbo Stream when the document is done.
- RULE: The card is a div; put a link around it in the host if it should open the document.
