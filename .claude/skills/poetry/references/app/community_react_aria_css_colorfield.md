# community_react_aria_css_colorfield - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_colorfield (`react_aria_css_colorfield`)

Class: Community::ReactAriaCssColorfield::Component - BEM block `community-react_aria_css_colorfield`.
- `channel:` (symbol) - Edits one channel as a number: hue, saturation, lightness, brightness, red, green, blue or alpha.
- `color_space:` (symbol) - The channel's colour space: hsl, hsb or rgb; the channel's own when absent (hsl for hue and saturation).
- `description:` (string) - Help text under the input.
- `disabled:` (boolean) - default false - Disables the input.
- `error:` (string) - The error line; marks the field invalid.
- `field_id:` (string) - The input's DOM id; one is generated when absent.
- `label:` (string) - The visible label.
- `name:` (string) - The form name the #RRGGBB text submits under.
- `placeholder:` (string) - Placeholder text for the empty input.
- `required:` (boolean) - default false - Marks the input aria-required.
- `value:` (string) - The colour, #rgb or #rrggbb; empty renders an empty field.
- PART `react-aria-css-colorfield` - The field: label, input, description and error
- PART `react-aria-css-colorfield-value` - Channel mode: the hidden field submitting the whole colour under name:
- WIRING root: `community--react-aria-css-colorfield` registers; values value, channel, color_space, name
- WIRING input: `community--react-aria-css-colorfield` actions key on keydown, type on input, commit on blur; targets input
- RULE: value: is a hex colour (#rgb or #rrggbb, the # optional); it renders as #RRGGBB.
- RULE: Listen for community--react-aria-css-colorfield:change; detail.value is the committed #RRGGBB, or an empty string when cleared.
- RULE: channel: (hue, saturation, lightness, brightness, red, green, blue or alpha) edits one channel as a number in color_space: (hsl, hsb or rgb); value: stays the whole colour (#rrggbbaa allowed), detail.channel carries the number.
