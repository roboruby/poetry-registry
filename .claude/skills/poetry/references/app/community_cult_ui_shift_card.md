# community_cult_ui_shift_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_shift_card (`cult_ui_shift_card`)

Class: Community::CultUiShiftCard::Component - BEM block `community-cult_ui_shift_card`.
Slots: top_content (Always shown at the top of the card.), top_animate_content (Shown over the top while the card is open; positioned against the 46 px header.), middle_content (Shown in the middle while the card is at rest.), bottom_content (The panel at the foot: its first line peeks in at rest, and it grows to 194 px while open.).
- PART `cult-ui-shift-card` - The card; data-state is open while the pointer, a tap or keyboard focus holds it | states: data-state=closed|open (always) | vars: --cult-ui-shift-card-shadow (the card's layered shadow, per scheme; content can wear it too)
- PART `cult-ui-shift-card-header` - The 46 px header holding the top content; the top-animate content lays out against it
- PART `cult-ui-shift-card-top` - Wraps the top content and the top-animate content
- PART `cult-ui-shift-card-top-animate` - The top-animate content, hidden at rest
- PART `cult-ui-shift-card-middle` - The middle's place, with 48 px under it
- PART `cult-ui-shift-card-middle-content` - The middle content, hidden while open
- PART `cult-ui-shift-card-panel` - The panel anchored 6 px below the foot: 38 px tall at rest, 194 px while open
- PART `cult-ui-shift-card-bottom` - The bottom content's column
- WIRING root: `community--cult-ui-shift-card` registers; actions enter on mouseenter, leave on mouseleave, tap on click, focused on focusin, blurred on focusout, outside on pointerdown@document, morphed on turbo:morph-element
- RULE: Fill the four slots: with_top_content (always shown), with_top_animate_content (shown while open, laid out against the 46 px header, so absolute positions place it), with_middle_content (shown at rest) and with_bottom_content (the panel at the foot: only its first 32 px or so show at rest, all of it while open).
- RULE: To move an element between the middle and the top, put an element in each slot with the same data-cult-ui-shift-card-layout-id; the card animates the one that appears from where the other was drawn.
- RULE: Give an element in with_top_animate_content the class cult-ui-shift-card-reveal to pop it in once the move lands (from 1.6 times its size and a 4 px blur, 0.15 s after 0.35 s).
- RULE: Shadows that match the card's take shadow-(--cult-ui-shift-card-shadow).
