# community_react_aria_tailwind_tokenfield - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_tokenfield (`react_aria_tailwind_tokenfield`)

Class: Community::ReactAriaTailwindTokenfield::Component - BEM block `community-react_aria_tailwind_tokenfield`.
- `allows_newlines:` (boolean) - default false - Enter adds a line instead of submitting; the field grows taller.
- `aria_label:` (string) - The accessible name when there is no visible label.
- `description:` (string) - The help text under the field.
- `disabled:` (boolean) - default false - The text shows but cannot be edited.
- `label:` (string) - The visible label.
- `name:` (string) - Posts the plain text through a hidden input of this name.
- `pattern:` (string) - default "(?<=[\\s\\u200B]|^)[\#@][^\\s\\u200B]+(?=[\\s\\u200B])" - The regular expression source a token matches, read by Ruby and JavaScript.
- `placeholder:` (string) - Shown while the field is empty.
- `value:` (string) - default "" - The initial text; runs the pattern matches render as tokens.
- PART `react-aria-tailwind-tokenfield` - The root: the Tailwind frame around the css port's field
- WIRING root: `community--react-aria-css-tokenfield` registers; values pattern, multiline, disabled
- WIRING input: `community--react-aria-css-tokenfield` actions input on input, keydown on keydown, paste on paste, drop on drop, composed on compositionend, pick on click; targets input
- WIRING hidden: `community--react-aria-css-tokenfield` targets hidden
- RULE: The same options as react_aria_css_tokenfield: value:, pattern:, label:/aria_label:, description:, placeholder:, allows_newlines:, disabled:, name:.
- RULE: It runs the community--react-aria-css-tokenfield controller: listen for community--react-aria-css-tokenfield:change and :submit.
