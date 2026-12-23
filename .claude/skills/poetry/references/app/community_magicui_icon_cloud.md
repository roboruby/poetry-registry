# community_magicui_icon_cloud - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_icon_cloud (`magicui_icon_cloud`)

Class: Community::MagicuiIconCloud::Component - BEM block `community-magicui_icon_cloud`.
- `images:` (any) - default [] - Image URLs, each drawn in a circle on the sphere.
- `label:` (string) - What the cloud shows, for a screen reader; defaults to "Interactive 3D Icon Cloud".
- `show_control:` (boolean) - default true - Shows the pause and play button in the top right corner.
Slots: icons (One item on the sphere: an icon or a logo, as the block. Use these or images:, not both.; many; with_icon yields NOTHING to the block - no |param|, write content directly).
- PART `magicui-icon-cloud` - The root, holding the stage and the button
- PART `magicui-icon-cloud-stage` - The square the sphere turns in; it takes the drag, the click and the arrow keys
- PART `magicui-icon-cloud-item` - One item on the sphere, placed by translate, scale and opacity
- PART `magicui-icon-cloud-toggle` - The pause and play button
- WIRING root: `community--magicui-icon-cloud` registers
- WIRING stage: `community--magicui-icon-cloud` actions press on pointerdown, move on pointermove, release on pointerup, release on pointercancel, leave on pointerleave, turn on keydown; targets stage
- WIRING item: `community--magicui-icon-cloud` targets item
- WIRING toggle: `community--magicui-icon-cloud` actions toggle on click; targets toggle
- RULE: Pass images: (URLs, drawn round) or with_icon blocks (any markup, such as poetry_icon), not both; with neither it shows 20 numbered circles.
- RULE: The cloud is a picture: give it label: or name the tools in text beside it.
