# community_prompt_kit_feedback_bar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_prompt_kit_feedback_bar (`prompt_kit_feedback_bar`)

Class: Community::PromptKitFeedbackBar::Component - BEM block `community-prompt_kit_feedback_bar`.
- `dismiss_url:` (string) - Where the close button posts.
- `helpful_url:` (string) - Where the thumbs-up button posts.
- `not_helpful_url:` (string) - Where the thumbs-down button posts.
- `title:` (string) - required - The question the bar asks.
Slots: icon (A leading glyph before the title, such as a poetry_icon.).
- PART `prompt-kit-feedback-bar` - The bordered root
- PART `prompt-kit-feedback-bar-title` - The leading icon and the question
- PART `prompt-kit-feedback-bar-rating` - The thumbs-up and thumbs-down buttons
- PART `prompt-kit-feedback-bar-dismiss` - The close button, behind a divider
- RULE: Give each action a URL the answer posts to; an action without one renders as a plain button for your own wiring.
- RULE: title: is the question, short and specific to what is being rated.
