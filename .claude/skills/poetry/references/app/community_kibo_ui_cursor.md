# community_kibo_ui_cursor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_cursor (`kibo_ui_cursor`)

Class: Community::KiboUiCursor::Component - BEM block `community-kibo_ui_cursor`.
- `body_class:` (string) - Classes for the pill, such as a bg-* and text-* pair.
- `message:` (string) - What they are saying, the second line when a name is also given.
- `name:` (string) - The collaborator's name, the first line of the pill.
- `pointer_class:` (string) - Classes for the arrow, such as a text colour it is drawn in.
- PART `kibo-ui-cursor` - The root span: pointer-transparent, not selectable, the anchor the pill sits against
- PART `kibo-ui-cursor-pointer` - The arrow, drawn in the current text colour
- PART `kibo-ui-cursor-body` - The pill, when a name or a message is given | states: data-stacked=true (when both a name and a message are given)
- PART `kibo-ui-cursor-name` - The name line
- PART `kibo-ui-cursor-message` - The message line
- RULE: name: and message: fill the pill; leave both out for a bare pointer. Give both for the two-line pill.
- RULE: A tint is pointer_class: (the arrow's colour, a text-* class) and body_class: (the pill's bg-* and text-* pair).
- RULE: Position the cursor with class: (absolute offsets) inside a relatively positioned frame.
