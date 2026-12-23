# community_assistant_ui_elements_quote_reply - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_quote_reply (`assistant_ui_elements_quote_reply`)

Class: Community::AssistantUiElementsQuoteReply::Component - BEM block `community-assistant_ui_elements_quote_reply`.
- `action_url:` (string) - default nil - POST target for the toolbar; absent hides the toolbar.
- `actions:` (any) - default [] - Toolbar actions {key:, label:, icon:}.
- `after:` (string) - default "" - Text after the selection.
- `before:` (string) - default "" - Text before the selection.
- `quoted:` (string) - default nil - Quoted text shown under 'replying to'.
- `selection:` (string) - default "" - The highlighted text.
- `toolbar_visible:` (boolean) - default false - Show the toolbar under the text.
- PART `assistant-ui-elements-quote-reply` - The quote reply root
- PART `assistant-ui-elements-quote-reply-text` - The paragraph
- PART `assistant-ui-elements-quote-reply-selection` - The highlighted span
- PART `assistant-ui-elements-quote-reply-toolbar` - The floating toolbar form
- PART `assistant-ui-elements-quote-reply-action` - A toolbar button (data-key)
- PART `assistant-ui-elements-quote-reply-quoted` - The replying-to block
- RULE: actions: are hashes {key:, label:, icon:}; icon is quote, explain or rewrite.
- RULE: action_url: absent renders no toolbar even when toolbar_visible is true; present, the toolbar is a POST form and each button submits its key.
