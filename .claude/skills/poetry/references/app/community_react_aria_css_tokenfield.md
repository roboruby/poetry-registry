# community_react_aria_css_tokenfield - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_css_tokenfield (`react_aria_css_tokenfield`)

Class: Community::ReactAriaCssTokenfield::Component - BEM block `community-react_aria_css_tokenfield`.
- `allows_newlines:` (boolean) - default false - Enter adds a line instead of submitting; the field grows taller.
- `aria_label:` (string) - The accessible name when there is no visible label.
- `description:` (string) - The help text under the field.
- `disabled:` (boolean) - default false - The text shows but cannot be edited.
- `label:` (string) - The visible label.
- `name:` (string) - Posts the plain text through a hidden input of this name.
- `pattern:` (string) - default "(?<=[\\s\\u200B]|^)[\#@][^\\s\\u200B]+(?=[\\s\\u200B])" - The regular expression source a token matches, read by Ruby and JavaScript.
- `placeholder:` (string) - Shown while the field is empty.
- `value:` (string) - default "" - The initial text; runs the pattern matches render as tokens.
- PART `react-aria-css-tokenfield` - The root, holding the field and the controller
- PART `react-aria-css-tokenfield-input` - The typing surface (role=textbox, contenteditable) | states: data-disabled (disabled: is set)
- PART `react-aria-css-tokenfield-token` - One token pill (contenteditable=false) | states: data-selected (a selection covers it (the controller writes it))
- WIRING root: `community--react-aria-css-tokenfield` registers; values pattern, multiline, disabled
- WIRING input: `community--react-aria-css-tokenfield` actions input on input, keydown on keydown, paste on paste, drop on drop, composed on compositionend, pick on click; targets input
- WIRING hidden: `community--react-aria-css-tokenfield` targets hidden
- RULE: value: is plain text; the tokens are the runs pattern: matches. pattern: is a regular expression source both Ruby and JavaScript read (lookbehind, classes, \uHHHH escapes).
- RULE: name: posts the plain text through a hidden input (not while disabled:); the controller dispatches community--react-aria-css-tokenfield:change with { value } and, single-line, :submit on Enter.
- RULE: Name the field: label: shows a label, aria_label: names it without one.
