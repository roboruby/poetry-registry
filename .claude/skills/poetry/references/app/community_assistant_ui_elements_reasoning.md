# community_assistant_ui_elements_reasoning - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_reasoning (`assistant_ui_elements_reasoning`)

Class: Community::AssistantUiElementsReasoning::Component - BEM block `community-assistant_ui_elements_reasoning`.
- `variant:` (symbol) - one of outline|ghost|muted, default "outline" - outline (a border), ghost (none) or muted (a muted fill).
- `duration:` (integer) - Whole seconds spent reasoning; defaults to the sum of the parts' duration:.
- `group_id:` (string) - The root DOM id; defaults to "part_<id>" of the first part.
- `open:` (boolean) - default false - The resting state: open when not streaming (the original's defaultOpen).
- `parts:` (any) - default [] - The reasoning parts of this group, hashes with symbol or string keys.
- `streaming:` (boolean) - default false - The reasoning is still arriving (also true when a part's status is "running").
- `text:` (string) - One reasoning text, when there are no parts.
- PART `assistant-ui-elements-reasoning` - The root; "part_<id>" of the first part | states: data-status=running|complete|error (the group's status); data-streaming (set while the reasoning streams); data-variant (outline, ghost or muted)
- PART `assistant-ui-elements-reasoning-trigger` - The disclosure button: brain, label, chevron
- PART `assistant-ui-elements-reasoning-label` - "Reasoning (Ns)", shimmering while it streams
- PART `assistant-ui-elements-reasoning-fade` - The top fade, and the bottom one while streaming
- PART `assistant-ui-elements-reasoning-text` - The scrolling text panel, pinned to the bottom while streaming
- PART `assistant-ui-elements-reasoning-part` - One reasoning part's text
- WIRING root: `community--assistant-ui-elements-reasoning` registers; values open; actions toggled on click, morphed on turbo:morph-element
- WIRING collapsible: `community--assistant-ui-elements-reasoning` targets collapsible
- WIRING trigger: `community--assistant-ui-elements-reasoning` targets trigger
- WIRING text: `community--assistant-ui-elements-reasoning` targets scroller
- WIRING body: `community--assistant-ui-elements-reasoning` targets body
- RULE: parts: is a list of reasoning part hashes {id:, type: "reasoning", text:, status:, duration:}, symbol or string keys; text: is a shortcut for one part with no id.
- RULE: streaming: true (or any part with status "running") shimmers the label and holds the panel open; the server flips it.
- RULE: A content block replaces the plain-text rendering of the parts (pass host-rendered Markdown there).
