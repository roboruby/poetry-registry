# community_assistant_ui_elements_recommendation_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_recommendation_card (`assistant_ui_elements_recommendation_card`)

Class: Community::AssistantUiElementsRecommendationCard::Component - BEM block `community-assistant_ui_elements_recommendation_card`.
- `accept_url:` (string) - Where Accept posts.
- `accepted_label:` (string) - required - Receipt text once accepted.
- `alternatives_url:` (string) - Where Alternatives posts.
- `confidence_label:` (string) - required - Text beside the confidence bars.
- `question:` (string) - required - The question.
- `state:` (string) - one of idle|accepted, default "idle" - idle or accepted.
- PART `assistant-ui-elements-recommendation-card` - The card | states: data-state=idle|accepted (the state)
- PART `assistant-ui-elements-recommendation-card-question` - The question
- PART `assistant-ui-elements-recommendation-card-body` - The recommendation text
- PART `assistant-ui-elements-recommendation-card-footer` - The footer row
- PART `assistant-ui-elements-recommendation-card-confidence` - The confidence meter and label
- PART `assistant-ui-elements-recommendation-card-bars` - The three bars
- PART `assistant-ui-elements-recommendation-card-bar` - One bar
- PART `assistant-ui-elements-recommendation-card-confidence-label` - The confidence label
- PART `assistant-ui-elements-recommendation-card-actions` - The button group
- PART `assistant-ui-elements-recommendation-card-alternatives` - The Alternatives button
- PART `assistant-ui-elements-recommendation-card-accept` - The Accept button
- PART `assistant-ui-elements-recommendation-card-receipt` - The receipt chip (focusable)
- WIRING root: `community--assistant-ui-elements-recommendation-card` registers; actions morphed on turbo:morph-element
- RULE: state: is idle or accepted; the server sets it and replaces the card by its id: when it changes.
- RULE: accept_url: and alternatives_url: each draw a POST form; without one the button is inert.
