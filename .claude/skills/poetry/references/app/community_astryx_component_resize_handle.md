# community_astryx_component_resize_handle - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_resize_handle (`astryx_component_resize_handle`)

Class: Community::AstryxComponentResizeHandle::Component - BEM block `community-astryx_component_resize_handle`.
- `always_visible:` (boolean) - default true - Shows the pill at rest; false shows it only on hover, focus and drag.
- `auto_save_id:` (string) - The localStorage key that keeps the size and the collapse state across reloads.
- `collapsed:` (boolean) - default false - Starts collapsed (with collapsible:). A saved state wins.
- `collapsed_label:` (string) - default "Collapsed" - What the separator announces while the region is collapsed.
- `collapsed_size:` (float) - default 40 - Pixels under which a released drag or a key step collapses the region.
- `collapsible:` (boolean) - default false - Lets the region collapse to 0.
- `container:` (string) - The id of the element a percentage is a share of; the window without it.
- `controls:` (string) - required - The id of the element the handle sizes (its aria-controls). Required.
- `default_size:` (any) - default 250 - The starting size: pixels, "40%", or { percent:, min: } / { percent:, max: }. A percentage resolves once.
- `direction:` (symbol) - one of horizontal|vertical, default "horizontal" - :horizontal sizes a width (a handle between side-by-side regions); :vertical a height.
- `disabled:` (boolean) - default false - Refuses drags and keys; keeps its tab stop and says it is disabled.
- `divider:` (boolean) - default false - Draws a 1px line through the handle, for regions on one background.
- `label:` (string) - default "Resize handle" - The separator's accessible name.
- `max_size:` (any) - The maximum, in the same forms; unbounded when unset.
- `min_size:` (any) - default 50 - The minimum, in the same forms; a percentage follows its basis.
- `pill_placement:` (symbol) - one of auto|start|end|center, default "auto" - Which side of the line the pill sits on: :start, :end, :center, or :auto (the region's side, the other while it is collapsed).
- `reversed:` (boolean) - default false - The region is after the handle (an end or bottom panel): a drag toward the start grows it.
- `snaps:` (any) - default [] - Pixel sizes the region rests on; the arrows move from one to the next.
- PART `astryx-component-resize-handle` - The separator: a 1px line with a divider, else 0px, focusable | states: data-direction=horizontal|vertical (always); data-divider (set with divider: - the line is drawn); data-always-visible (set when always_visible: (the default) - the pill shows at rest); data-pill=start|end|center (the side the pill sits on); data-collapsed (set while the region is collapsed); data-resizing (set by the controller while a pointer drags it) | vars: --astryx-component-resize-handle-pane (Set by the controller: the region's size, which the grab zone never exceeds)
- PART `astryx-component-resize-handle-zone` - The invisible grab zone centred on the line, 16px across
- PART `astryx-component-resize-handle-pill` - The 3px by 32px grip beside the line; a block given to the helper replaces it
- WIRING root: `community--astryx-component-resize-handle` registers; values direction, reversed, disabled, default_size, min_size, max_size, collapsible, collapsed_size, collapsed, snaps, auto_save_id (if saves?), container (if container?), collapsed_label, pill_placement; actions keydown on keydown, doubleClick on dblclick, pointerDown on pointerdown, pointerMove on pointermove, pointerUp on pointerup, pointerCancel on pointercancel/lostpointercapture, command on command, morphed on turbo:morph-element
- RULE: controls: is the id of the element the handle sizes; put the handle right beside it, after it (before it with reversed: true for a region at the end), in the same flex row or column.
- RULE: Do not give the region a width (or a height for direction: :vertical): the handle owns it. In an Astryx layout, leave the layout panel's width: unset.
- RULE: Sizes are pixels (320, "320px"), "40%", or { percent: 40, min: 333 } / { percent: 10, max: 400 }; a percentage is a share of the window, or of container: (an id).
- RULE: collapsible: true lets a drag released under collapsed_size:, Enter or a double-click collapse the region to 0.
- RULE: Give each handle its own label: when a page has more than one ("Resize sidebar", "Resize terminal").
