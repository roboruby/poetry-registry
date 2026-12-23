# community_astryx_component_info_tip - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_info_tip (`astryx_component_info_tip`)

Class: Community::AstryxComponentInfoTip::Component - BEM block `community-astryx_component_info_tip`.
Content block REQUIRED (the help: short, plain, non-interactive text) - a blockless call raises.
- `label:` (string) - The button's accessible name; the translated "More information" when blank.
- `size:` (symbol) - one of xsm|sm|md|lg, default "sm" - The icon's size: xsm, sm, md or lg (12, 16, 20 or 24px).
- PART `astryx-component-info-tip` - The tooltip's root, an inline box round the button and its help | states: data-popup-open (on the button (Poetry's tooltip-trigger slot) while the help shows)
- WIRING root: `community--astryx-component-info-tip` registers; actions sync on poetry:state-change, keepOwnPress on poetry--core--dismissable:interact-outside, morphed on turbo:morph-element
- WIRING trigger: `community--astryx-component-info-tip` actions move on pointermove, leave on pointerleave, press on pointerdown, toggle on click, blur on blur; targets trigger
- RULE: The block is the help: short, plain text, never a link or a button (use a popover for those).
- RULE: label: names the button; give each info tip on a page its own ("About retention"), the default is "More information".
- RULE: Place it right after the label or value it explains, in a row with gap-1 and items-center.
