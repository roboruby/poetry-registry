# community_assistant_ui_elements_launcher_bubble - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_launcher_bubble (`assistant_ui_elements_launcher_bubble`)

Class: Community::AssistantUiElementsLauncherBubble::Component - BEM block `community-assistant_ui_elements_launcher_bubble`.
- `greeting:` (string) - required - The panel's greeting line.
- `open:` (boolean) - default false - Whether the panel starts open.
- `pick_url:` (string) - Where a prompt posts, as the param prompt; absent leaves prompts as text.
- `prompts:` (any) - default [] - Suggested prompts, an array of strings.
- `start_url:` (string) - Where Start a conversation posts; absent leaves the button out.
- `toggle:` (boolean) - default true - The bubble opens and closes the panel in the browser.
- `unread:` (integer) - default 0 - The unread count on the bubble, shown while closed.
- PART `assistant-ui-elements-launcher-bubble` - The launcher | states: data-open=true|false (whether the panel is open)
- PART `assistant-ui-elements-launcher-bubble-panel` - The greeting panel
- PART `assistant-ui-elements-launcher-bubble-greeting` - The greeting line
- PART `assistant-ui-elements-launcher-bubble-prompts` - The prompt list
- PART `assistant-ui-elements-launcher-bubble-prompt` - One prompt
- PART `assistant-ui-elements-launcher-bubble-start` - The start button
- PART `assistant-ui-elements-launcher-bubble-toggle` - The toggle button
- PART `assistant-ui-elements-launcher-bubble-bubble` - The static bubble (toggle: false, closed)
- PART `assistant-ui-elements-launcher-bubble-unread` - The unread badge
- WIRING root: `community--assistant-ui-elements-launcher-bubble` registers (if toggle); actions escape on keydown.esc (if toggle), morphed on turbo:morph-element (if toggle)
- WIRING panel: `community--assistant-ui-elements-launcher-bubble` targets panel
- WIRING toggle_button: `community--assistant-ui-elements-launcher-bubble` actions toggle on click; targets toggle
- WIRING unread_badge: `community--assistant-ui-elements-launcher-bubble` targets badge
- RULE: toggle: true (default) lets the browser open and close the panel; toggle: false renders the panel only when open: is true.
- RULE: pick_url: is where a prompt posts (param prompt); start_url: is where Start posts; either absent leaves that control out.
- RULE: The controller dispatches community--assistant-ui-elements-launcher-bubble:toggle with { open }.
