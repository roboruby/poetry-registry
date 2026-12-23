# community_assistant_ui_logos - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_logos (`assistant_ui_logos`)

Class: Community::AssistantUiLogos::Component - BEM block `community-assistant_ui_logos`.
- `provider:` (symbol) - one of claude|openai|gemini, default "claude" - Which mark to draw: :claude, :openai or :gemini.
- PART `assistant-ui-logos` - The svg of the chosen provider's mark
- RULE: provider: is :claude, :openai or :gemini; size the mark with a class such as size-4.
- RULE: The svg is aria-hidden: write the provider's name beside it.
