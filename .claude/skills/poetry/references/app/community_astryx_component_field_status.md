# community_astryx_component_field_status - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_field_status (`astryx_component_field_status`)

Class: Community::AstryxComponentFieldStatus::Component - BEM block `community-astryx_component_field_status`.
- `message:` (string) - required - The message.
- `type:` (string) - required - The status: error, warning or success.
- `variant:` (string) - default "attached" - attached tucks under the control above; detached floats with a glyph.
- PART `astryx-component-field-status` - The message box | states: data-type=error|warning|success (always); data-variant=attached|detached (always)
- PART `astryx-component-field-status-content` - The detached row: glyph and message
- PART `astryx-component-field-status-icon` - The detached glyph's box, one text line tall
- RULE: type: (error, warning, success) sets the tint and the glyph; the message says the status in words.
- RULE: attached (the default) sits under the control above it, which must be painted over it; detached floats on its own with a glyph.
- RULE: It is not a live region: a status rendered after an action is not announced, so tie it to its control with aria-describedby (id:).
