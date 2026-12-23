# community_assistant_ui_elements_web_preview - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_web_preview (`assistant_ui_elements_web_preview`)

Class: Community::AssistantUiElementsWebPreview::Component - BEM block `community-assistant_ui_elements_web_preview`.
- `external_url:` (string) - Where the open button goes, in a new tab; without it the button does nothing.
- `loading:` (boolean) - default false - true hides the content and shimmers a loading label.
- `origin:` (string) - required - The address shown in the URL pill.
- `reload_url:` (string) - POST target of the reload button; without it the button does nothing.
- PART `assistant-ui-elements-web-preview` - The card | states: data-loading=true|false (always)
- PART `assistant-ui-elements-web-preview-bar` - The row of reload, URL pill and open buttons
- PART `assistant-ui-elements-web-preview-reload` - The reload button
- PART `assistant-ui-elements-web-preview-url` - The URL pill
- PART `assistant-ui-elements-web-preview-external` - The open-in-new-tab link or button
- PART `assistant-ui-elements-web-preview-body` - The area under the bar
- PART `assistant-ui-elements-web-preview-content` - The host's frame; aria-hidden while loading
- PART `assistant-ui-elements-web-preview-loading` - The loading overlay, shown while loading
- WIRING root: `community--assistant-ui-elements-web-preview` registers; actions submitted on submit, settled on turbo:submit-end, morphed on turbo:morph-element
- WIRING content: `community--assistant-ui-elements-web-preview` targets content
- RULE: The block is the preview frame; pass one already sandboxed. The component enforces no isolation.
- RULE: reload_url: is a POST target; the host replies with the root (by its id) and loading: false. external_url: is opened in a new tab through safe_href.
