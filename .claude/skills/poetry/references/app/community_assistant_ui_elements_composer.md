# community_assistant_ui_elements_composer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_composer (`assistant_ui_elements_composer`)

Class: Community::AssistantUiElementsComposer::Component - BEM block `community-assistant_ui_elements_composer`.
- `attach_url:` (string) - Where the attach button posts; disabled without it.
- `attachments:` (any) - default [] - Chips: {name:, meta:, state:, progress:, kind:}.
- `commands:` (any) - default [] - Slash commands: {name:, description:, icon:}.
- `model:` (string) - The chosen model's name; the first model when absent.
- `models:` (any) - default [] - Models for the model menu: {name:, meta:}.
- `name:` (string) - default "message" - The field's name.
- `people:` (any) - default [] - Mentionable people: {name:, role:}.
- `placeholder:` (string) - default "Ask anything" - The field's placeholder.
- `remove_url:` (string) - Where a done chip's remove button posts its name (param attachment).
- `seconds:` (integer) - default 0 - Seconds recorded, shown as 0:SS and driving the bars.
- `stop_url:` (string) - Where the stop button posts while streaming.
- `streaming:` (boolean) - default false - A reply is streaming: send becomes stop.
- `url:` (string) - required - Where the form posts the message (and the model).
- `usage:` (any) - Context usage {system:, tools:, messages:, total:} in thousands.
- `value:` (string) - default "" - The field's text.
- `voice:` (string) - nil, "recording" or "transcribing".
- PART `assistant-ui-elements-composer` - The composer's box, the bounds menus fit inside | states: data-streaming
- PART `assistant-ui-elements-composer-bar` - The paper surface
- PART `assistant-ui-elements-composer-input` - The text field
- PART `assistant-ui-elements-composer-menu` - A floating menu | states: data-open, data-kind=slash|mention|model
- PART `assistant-ui-elements-composer-menu-item` - A menu row | states: data-active
- PART `assistant-ui-elements-composer-attachments` - The chip row
- PART `assistant-ui-elements-composer-attachment` - A chip | states: data-state=uploading|done|error
- PART `assistant-ui-elements-composer-remove` - A done chip's remove button
- PART `assistant-ui-elements-composer-toolbar` - The toolbar under the field
- PART `assistant-ui-elements-composer-attach` - The attach button
- PART `assistant-ui-elements-composer-model-trigger` - The model menu's trigger | states: aria-expanded
- PART `assistant-ui-elements-composer-context` - The context ring
- PART `assistant-ui-elements-composer-context-panel` - The usage panel shown on hover and focus
- PART `assistant-ui-elements-composer-voice` - The waveform | states: data-recording
- PART `assistant-ui-elements-composer-voice-button` - The voice button
- PART `assistant-ui-elements-composer-send` - Send, or stop while streaming
- WIRING root: `community--assistant-ui-elements-composer` registers
- RULE: attachments: are {name:, meta:, state: "uploading"|"done"|"error", progress:, kind: "image"|"text"|"archive"}.
- RULE: commands: are {name:, description:, icon:} (a lucide name), people: {name:, role: "agent"|"human"}, models: {name:, meta:}.
- RULE: usage: is {system:, tools:, messages:, total:} in thousands; voice: is nil, "recording" or "transcribing" with seconds:.
- RULE: Every action is a URL in the one form: url: (send), attach_url:, remove_url: (param attachment), stop_url: (while streaming).
