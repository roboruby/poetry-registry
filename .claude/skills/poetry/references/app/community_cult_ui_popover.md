# community_cult_ui_popover - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_popover (`cult_ui_popover`)

Class: Community::CultUiPopover::Component - BEM block `community-cult_ui_popover`.
Content block REQUIRED (the popover's panel) - a blockless call raises.
Slot REQUIRED: with_trigger (the button that opens the popover) - a call without it raises.
- `content_class:` (string) - Classes merged onto the panel, such as its size (h-48 w-48); 364 by 200 when blank.
Slots: trigger (The words of the button that opens the popover (keywords are Button props); they travel to popover.label when the panel opens.; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-popover` - The root, the morphing popover's: the trigger, and the panel centred over it
- PART `cult-ui-popover-form` - form: the note's form, filling the panel; it posts to url:
- PART `cult-ui-popover-textarea` - textarea: the note, bare, under the placeholder
- PART `cult-ui-popover-footer` - footer: the row under the note, close at the start and submit at the end
- PART `cult-ui-popover-header` - header: a panel's title
- PART `cult-ui-popover-body` - body: a panel's padded content
- PART `cult-ui-popover-button` - button: a menu row, an icon and its words
- WIRING root: `community--cult-ui-popover` registers; actions clear on community--motion-primitives-morphing-popover:close
- WIRING form: `community--cult-ui-popover` actions submit on submit | `community--motion-primitives-morphing-popover` actions close on submit
- WIRING textarea: `community--cult-ui-popover` targets note
- WIRING close: `community--motion-primitives-morphing-popover` actions close on click
- RULE: with_trigger { words } is the button that opens it (Button props: variant:, size:, class:); its words travel to popover.label in the panel.
- RULE: content_class: sizes the panel (364 by 200 by default; h-48 w-48 for a small one).
- RULE: A note: popover.form(url:) holding popover.label, popover.textarea and popover.footer with popover.close_button and popover.submit_button. A submit posts to url:, dispatches community--cult-ui-popover:submit with the note, closes the panel and clears the note; without url: the post is held back and the event is all it sends.
- RULE: Other panels: popover.header, popover.body and popover.button (a menu row; wire it with data: { action: }).
