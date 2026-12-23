# community_tool_ui_parameter_slider - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_parameter_slider (`tool_ui_parameter_slider`)

Class: Community::ToolUiParameterSlider::Component - BEM block `community-tool_ui_parameter_slider`.
- `actions:` (any) - The buttons, a list of { id:, label:, variant:, confirm_label:, shortcut:, icon:, disabled:, loading: }; defaults to Reset (ghost) and Apply. An id of reset restores the values.
- `align:` (symbol) - one of left|center|right, default "right" - Where the buttons sit from the sm container width up: left, center or right.
- `confirm_timeout:` (integer) - default 3000 - How long, in milliseconds, a button with confirm_label: waits for its second press.
- `fill_class:` (string) - Classes for every fill (default bg-primary/30, dark:bg-primary/40).
- `handle_class:` (string) - Classes for every handle's bars (default bg-primary).
- `id:` (string) - A stable id for the payload (data-tool-ui-id).
- `sliders:` (any) - required - The sliders, a list of { id:, label:, min:, max:, value:, step:, unit:, precision:, disabled: } hashes; track_class:, fill_class: and handle_class: on one slider win over the component's.
- `track_class:` (string) - Classes for every track's surface (default bg-muted).
- PART `tool-ui-parameter-slider` - The root: the card of sliders and the buttons under it
- PART `tool-ui-parameter-slider-row` - One slider: track, fill, ticks, handle, label and value over a Poetry Slider | states: data-edge (the value sits within 3% of an end: the rest handle hides and the edge glint shows); data-split (the controller found the handle crossing the label or value: the bars part around it) | vars: --tool-ui-parameter-slider-pos (the handle's centre along the track); --tool-ui-parameter-slider-cut-top (how far the upper bar shortens while split); --tool-ui-parameter-slider-cut-bottom (how far the lower bar shortens while split)
- PART `tool-ui-parameter-slider-actions` - The row of buttons under the card
- WIRING root: `community--tool-ui-parameter-slider` registers; values confirm_timeout; actions release on pointerup@window, repaint on turbo:morph-element@window, escape on keydown@window
- WIRING row: `community--tool-ui-parameter-slider` actions update on poetry:slider:change, press on pointerdown; targets row
- WIRING button: `community--tool-ui-parameter-slider` actions run on click; targets button
- RULE: sliders: is a list of { id:, label:, min:, max:, value:, step:, unit:, precision:, disabled: } hashes; ids are unique and min < value range < max.
- RULE: Buttons only dispatch community--tool-ui-parameter-slider:action with { id, values }; an action with id reset also restores the payload's values. The host page applies them.
- RULE: An action may take confirm_label: (a second press confirms), shortcut:, icon: (a lucide name), disabled: and loading:.
- RULE: Each slider submits its value under its id inside a form.
