# community_assistant_ui_elements_math_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_math_block (`assistant_ui_elements_math_block`)

Class: Community::AssistantUiElementsMathBlock::Component - BEM block `community-assistant_ui_elements_math_block`.
- `label:` (string) - A mono caption above the steps.
- `steps:` (any) - required - The steps, each {expression:, note:}.
- `visible_steps:` (any) - required - How many of the steps show.
- PART `assistant-ui-elements-math-block` - The root, a paper card
- PART `assistant-ui-elements-math-block-label` - The mono label
- PART `assistant-ui-elements-math-block-step` - One shown step, entering with a fade and slide
- PART `assistant-ui-elements-math-block-expression` - The step's expression
- PART `assistant-ui-elements-math-block-note` - The step's mono note
- PART `assistant-ui-elements-math-block-frac` - A fraction built by the helper
- PART `assistant-ui-elements-math-block-frac-over` - A fraction's numerator
- PART `assistant-ui-elements-math-block-frac-under` - A fraction's denominator, under the rule
- RULE: steps: is a list of hashes {expression:, note:}; expression is a String, a safe buffer or an Array of them.
- RULE: Build fractions, exponents and indexes with Community::AssistantUiElementsMathBlockHelper.frac(over:, under:), .sup(text) and .sub(text); never html_safe caller text.
- RULE: visible_steps: is how many steps show (clamped to 0..steps.length).
