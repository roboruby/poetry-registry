# community_cult_ui_floating_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_floating_panel (`cult_ui_floating_panel`)

Class: Community::CultUiFloatingPanel::Component - BEM block `community-cult_ui_floating_panel`.
Content block REQUIRED (the panel's parts) - a blockless call raises.
Slot REQUIRED: with_trigger (the button that opens the panel) - a call without it raises.
- `content_class:` (string) - Classes merged onto the panel, such as its width (w-80, w-64, w-56).
- `title:` (string) - The panel's title, in its top row and naming the dialog; the trigger's words when blank.
Slots: trigger (The words of the button that opens the panel (keywords are Button props, :outline by default); they travel into the panel's title row when it opens.; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-floating-panel` - The root: the trigger and the panel's dialog | states: data-open (open); data-closed (closed or closing)
- PART `cult-ui-floating-panel-trigger` - Holds the trigger; grows on hover and shrinks on a press
- PART `cult-ui-floating-panel-trigger-label` - The trigger's words; they travel to the title and back
- PART `cult-ui-floating-panel-dialog` - The modal <dialog> filling the window, named by the title | states: data-open (open); data-closed (closed or closing)
- PART `cult-ui-floating-panel-layer` - The layer that blurs the page behind the panel | states: data-open (blurring); data-closed (clear or clearing)
- PART `cult-ui-floating-panel-content` - The panel, placed under the trigger's left edge
- PART `cult-ui-floating-panel-heading` - The panel's title row
- PART `cult-ui-floating-panel-title` - The title; it travels in from the trigger
- PART `cult-ui-floating-panel-form` - form: the note's form; it posts to url:
- PART `cult-ui-floating-panel-label` - label: the note's label, hidden while the note has text
- PART `cult-ui-floating-panel-textarea` - textarea: the note, bare, focused when the panel opens
- PART `cult-ui-floating-panel-header` - header: a heading that fades in and drops 10 px into place
- PART `cult-ui-floating-panel-body` - body: padded content that fades in and rises 10 px
- PART `cult-ui-floating-panel-footer` - footer: a row that fades in and rises 10 px, last
- PART `cult-ui-floating-panel-button` - button: a full-width row; with stagger: it enters on its own
- WIRING root: `community--cult-ui-floating-panel` registers
- WIRING control: `community--cult-ui-floating-panel` actions open on click; targets trigger
- WIRING trigger_label: `community--cult-ui-floating-panel` targets label
- WIRING dialog: `community--cult-ui-floating-panel` targets dialog
- WIRING layer: `community--cult-ui-floating-panel` targets layer
- WIRING content: `community--cult-ui-floating-panel` targets content
- WIRING title: `community--cult-ui-floating-panel` targets title
- WIRING form: `community--cult-ui-floating-panel` actions submit on submit
- WIRING textarea: `community--cult-ui-floating-panel` targets note
- WIRING close: `community--cult-ui-floating-panel` actions close on click
- RULE: with_trigger { words } is the button that opens the panel (Button props: variant:, size:, class:); its words travel into the panel's title row (title: when it should read otherwise).
- RULE: content_class: sizes the panel (w-80, w-64, w-56).
- RULE: A note: panel.form(url:) holding panel.body with panel.label and panel.textarea, and panel.footer with panel.close_button and panel.submit_button. A submit dispatches community--cult-ui-floating-panel:submit with the note, posts to url: (held back without one), closes the panel and clears the note.
- RULE: Other panels: panel.header, panel.body, panel.footer and panel.button (a full-width row; stagger: 0 to 9 enters it that many tenths of a second after the panel opens).
