# community_astryx_component_chat_composer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_composer (`astryx_component_chat_composer`)

Class: Community::AstryxComponentChatComposer::Component - BEM block `community-astryx_component_chat_composer`.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - compact tightens the body's padding to 8px and its gaps to 4px; balanced and spacious are 12px.
- `elevation:` (symbol) - one of none|low, default "low" - low raises the body with a shadow that deepens on hover and focus; none is flat with a border.
- `dictate_label:` (string) - The microphone button's accessible name; Dictate by default.
- `dictation:` (boolean) - default false - Shows Poetry's microphone beside Send, drawn by the dictation restyle; it writes what is said into the field through the browser's speech recognition, and only where the browser has one.
- `dictation_lang:` (string) - The language to listen for, as a BCP 47 tag ("en-US"). Defaults to the page's lang, then the browser's.
- `disabled:` (boolean) - default false - Dims the composer and disables the field and Send; a Stop shown stays usable.
- `id:` (string) - required - Poetry's composer's DOM id: the form is "<id>-form", the field "<id>-input", the Send/Stop slot "<id>-action".
- `label:` (string) - The field's accessible name; Message input by default.
- `name:` (string) - default "message" - The param key the message text arrives under.
- `placeholder:` (string) - The field's hint while it is empty; Type a message… by default.
- `send_label:` (string) - Send's accessible name; Send by default.
- `status:` (symbol) - default "idle" - Poetry's composer state: Send (:idle), Stop (:running), Stop busy (:stopping).
- `status_message:` (string) - The status bar's message.
- `status_position:` (symbol) - one of top|bottom, default "bottom" - Where the status bar sits: :top or :bottom of the body.
- `status_type:` (symbol) - one of error|warning - Shows the status bar: :error or :warning.
- `stop_label:` (string) - Stop's accessible name; Stop by default.
- `stop_url:` (string) - Where Stop posts, the original's onStop. Required for any status: but :idle.
- `url:` (string) - required - Where the message posts, the original's onSubmit.
- `value:` (string) - A draft to open with.
- `version:` (integer) - Stamped on the Send/Stop slot for a versioned replace.
Slots: drawer (Content before the body: attachments, context chips.), header_actions (The header's start: small icon-only ghost buttons (mention, attach).), header_context (The header's end: context such as a context-window meter or a line of text.), footer_actions (The footer's start: a model selector, settings. Wraps when narrow.), send_actions (Actions just before Send (a microphone).).
- PART `astryx-component-chat-composer` - The frame: the status bar, the drawer and the body, in a column; publishes --astryx-chat-composer-radius for the drawer | states: data-density=compact|balanced|spacious (always); data-elevation=none|low (always); data-disabled (disabled: true - the composer dims and takes no pointer)
- PART `astryx-component-chat-composer-body` - The rounded surface holding the header, the field and the footer | states: data-keyboard-focus (the field took focus from the keyboard (controller-set) - the body is ringed)
- PART `astryx-component-chat-composer-header` - The header row, rendered with header actions or context
- PART `astryx-component-chat-composer-header-start` - The header's actions
- PART `astryx-component-chat-composer-header-end` - The header's context, in small muted type
- PART `astryx-component-chat-composer-footer-start` - The footer's actions, wrapping, at the start of the footer
- PART `astryx-component-chat-composer-send-actions` - The actions just before Send
- PART `astryx-component-chat-composer-status` - The bar tucked behind the body; role=alert for an error | states: data-type=error|warning (always); data-position=top|bottom (always)
- WIRING root: `community--astryx-component-chat-composer` registers
- WIRING body: `community--astryx-component-chat-composer` targets body
- RULE: status: (:idle, :running, :stopping) is Poetry's composer state: :running shows Stop, which posts to stop_url:. Redraw it with poetry_composer_action(id:, status:) in a Turbo Stream replace of "<id>-action".
- RULE: status_type: (:error, :warning) and status_message: show the bar before (status_position: :top) or after the body; it is a different thing from status:.
- RULE: Header actions are poetry_button(variant: :ghost, size: :"icon-sm", label:); footer and send actions are ghost buttons at the default size, so they match Send's 32px. Buttons are type: :button.
- RULE: A mention or command menu is composer.with_menu(trigger:, label:) with menu.with_item, as on poetry_composer.
- RULE: with_drawer holds attachments or context chips over the body (the astryx-component-chat-composer-drawer item).
