# community_astryx_component_kbd - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_kbd (`astryx_component_kbd`)

Class: Community::AstryxComponentKbd::Component - BEM block `community-astryx_component_kbd`.
- `keys:` (string) - required - The shortcut: keys joined by "+", such as "mod+k" or "shift+enter".
- PART `astryx-component-kbd` - The shortcut: an inline row with role="img", named by its keys as words
- WIRING root (if flips?): `community--astryx-component-kbd` registers; values apple_keys, apple_label; actions morphed on turbo:morph-element
- WIRING key (if flips?): `community--astryx-component-kbd` targets key
- RULE: keys: is one string of keys joined by "+" ("mod+k", "shift+enter"); the component takes no content block.
- RULE: Write mod rather than ctrl or meta: it shows Ctrl, and ⌘ on an Apple platform.
- RULE: It only shows the keys: listen for the shortcut in your own code. In a tooltip, write the shortcut in the tooltip's text.
