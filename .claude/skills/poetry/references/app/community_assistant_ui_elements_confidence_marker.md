# community_assistant_ui_elements_confidence_marker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_confidence_marker (`assistant_ui_elements_confidence_marker`)

Class: Community::AssistantUiElementsConfidenceMarker::Component - BEM block `community-assistant_ui_elements_confidence_marker`.
- `claims:` (any) - required - The claims, each {id:, text:, confidence:, basis:}.
- `hovered_id:` (string) - default "" - The id of the claim whose basis shows.
- PART `assistant-ui-elements-confidence-marker` - The root
- PART `assistant-ui-elements-confidence-marker-claim` - One claim button | states: data-confidence=grounded|inferred|uncertain (the claim's level); data-hovered=true (the claim is hovered or focused)
- PART `assistant-ui-elements-confidence-marker-basis` - The basis pill, role status | states: data-confidence=grounded|inferred|uncertain (the hovered claim's level)
- PART `assistant-ui-elements-confidence-marker-dot` - The level dot in the pill
- WIRING root: `community--assistant-ui-elements-confidence-marker` registers; values basis_id, pill_class, dot_class
- RULE: claims: is a list of hashes {id:, text:, confidence:, basis:}; confidence is grounded, inferred or uncertain.
- RULE: hovered_id: names the claim whose basis pill shows; an id that matches nothing shows no pill.
