# community_assistant_ui_elements_image_generation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_image_generation (`assistant_ui_elements_image_generation`)

Class: Community::AssistantUiElementsImageGeneration::Component - BEM block `community-assistant_ui_elements_image_generation`.
- `generating:` (boolean) - default false - Show the pulsing dots and the Generating label.
- `prompt:` (string) - required - The prompt, shown under the picture when done.
- `regenerate_url:` (string) - The URL the regenerate form posts to; without it no button.
- PART `assistant-ui-elements-image-generation` - The root | states: data-generating=true|false (generating)
- PART `assistant-ui-elements-image-generation-frame` - The square frame
- PART `assistant-ui-elements-image-generation-dots` - The dot grid
- PART `assistant-ui-elements-image-generation-dot` - One dot
- PART `assistant-ui-elements-image-generation-art` - The stand-in picture
- PART `assistant-ui-elements-image-generation-size` - The size label
- PART `assistant-ui-elements-image-generation-prompt` - The prompt and Generating label
- PART `assistant-ui-elements-image-generation-regenerate` - The regenerate button
- WIRING root: `community--assistant-ui-elements-image-generation` registers (if regenerable?); actions start on submit (if regenerable?), morphed on turbo:morph-element (if regenerable?)
- WIRING regenerate: `community--assistant-ui-elements-image-generation` targets regenerate
- RULE: generating: true shows the pulsing dots and a shimmering Generating label; false shows the picture and the prompt.
- RULE: Regenerate is a form_with to regenerate_url:; without it no button renders.
- RULE: The root's data-generating is the state; the server sets it and the controller flips it on submit.
