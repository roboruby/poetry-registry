# community_astryx_component_toolbar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_toolbar (`astryx_component_toolbar`)

Class: Community::AstryxComponentToolbar::Component - BEM block `community-astryx_component_toolbar`.
- `dividers:` (any) - default [] - The sides that draw a 1px rule: any of top, bottom, start, end.
- `gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10, default 1 - The gap between the lanes and between the controls in each: a step of the spacing scale.
- `label:` (string) - required - The toolbar's accessible name (aria-label), never shown.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal moves with Left and Right; vertical stacks a two-lane bar and moves with Up and Down.
- `size:` (symbol) - one of sm|md|lg, default "md" - sm, md or lg: the size the host gives each control (28, 32, 36px).
- `variant:` (symbol) - one of section|transparent|muted, default "transparent" - The section's fill: transparent, section (the background) or muted.
Slots: start_content (At the start (left in a left-to-right page): Back, a title, a segmented control.), center_content (At the middle while each side lane fits half the width it leaves; switches to the three-lane layout.), end_content (At the end (right in a left-to-right page): the primary action, a selector, a menu.).
- PART `astryx-component-toolbar` - The role=toolbar row inside the section, named by label: | states: data-layout=two|three (always: three with center content, else two); data-size=sm|md|lg (always); data-orientation=horizontal|vertical (always)
- PART `astryx-component-toolbar-start` - The start lane | states: data-alone (set when it is the row's only lane)
- PART `astryx-component-toolbar-center` - The center lane, present with center content
- PART `astryx-component-toolbar-end` - The end lane | states: data-alone (set when it is the row's only lane)
- PART `astryx-component-toolbar-hint` - The arrow-key hint, a manual popover shown below the focused control on keyboard entry
- PART `astryx-component-toolbar-hint-keys` - The hint's row of arrow keys
- PART `astryx-component-toolbar-hint-label` - The hint's words, "to navigate"
- WIRING root: `community--astryx-component-toolbar` registers; values orientation; actions keydown on keydown, enter on focusin, leave on focusout, morphed on turbo:morph-element
- WIRING hint: `community--astryx-component-toolbar` targets hint
- RULE: Put the host's controls in with_start_content, with_center_content and with_end_content; nothing goes in the block itself.
- RULE: label: names the toolbar for assistive technology and is required.
- RULE: Pass the toolbar's size to every control in it: sm is Poetry's :sm and :icon-sm buttons, md :default and :icon, lg :lg and :icon-lg.
- RULE: Secondary actions such as Back go at the start, the primary action such as Save at the end; separate the bar from what follows with dividers: [:bottom] or a variant.
- RULE: Use it for actions inside a card, a table or a panel; an application's header is astryx_component_top_nav.
