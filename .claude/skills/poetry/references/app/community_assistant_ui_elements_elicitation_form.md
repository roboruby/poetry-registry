# community_assistant_ui_elements_elicitation_form - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_elicitation_form (`assistant_ui_elements_elicitation_form`)

Class: Community::AssistantUiElementsElicitationForm::Component - BEM block `community-assistant_ui_elements_elicitation_form`.
- `decline_url:` (string) - Where Decline posts; without it Decline is disabled.
- `fields:` (any) - default [] - [{name:, label:, value:, kind:, options:, required:}].
- `message:` (string) - required - What the server says it needs.
- `server:` (string) - required - The MCP server asking.
- `state:` (string) - one of request|accepted|declined, default "request" - request, accepted or declined.
- `url:` (string) - Where Send posts fields[<name>]; without it the fields are read-only.
- PART `assistant-ui-elements-elicitation-form` - The form card | states: data-state=request|accepted|declined (the state)
- PART `assistant-ui-elements-elicitation-form-icon` - The plug tile
- PART `assistant-ui-elements-elicitation-form-server` - The server's name
- PART `assistant-ui-elements-elicitation-form-status` - "needs input"
- PART `assistant-ui-elements-elicitation-form-message` - The server's message
- PART `assistant-ui-elements-elicitation-form-field` - One field | states: data-kind=text|choice|toggle (the field's kind)
- PART `assistant-ui-elements-elicitation-form-label` - A field's label
- PART `assistant-ui-elements-elicitation-form-input` - A text field's input, or its read-only value
- PART `assistant-ui-elements-elicitation-form-choice` - One pill of a choice | states: data-chosen=true|false (the chosen option)
- PART `assistant-ui-elements-elicitation-form-toggle` - A toggle (role switch while live) | states: data-checked=true|false (on)
- PART `assistant-ui-elements-elicitation-form-decline` - The Decline button
- PART `assistant-ui-elements-elicitation-form-send` - The Send button
- PART `assistant-ui-elements-elicitation-form-receipt` - The receipt once answered (focusable)
- WIRING root: `community--assistant-ui-elements-elicitation-form` registers; actions pressed on click, typed on input, morphed on turbo:morph-element
- RULE: fields: are [{name:, label:, value:, kind: "text" | "choice" | "toggle", options: [...], required:}]; a toggle's value is "true" or "false".
- RULE: state: is "request", "accepted" or "declined"; the server sets it and re-renders the form (give it an id:).
- RULE: url: makes a request live: one form posting fields[<name>]; decline_url: is where Decline posts (absent, Decline is disabled).
