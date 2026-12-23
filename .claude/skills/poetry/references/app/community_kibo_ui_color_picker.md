# community_kibo_ui_color_picker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_color_picker (`kibo_ui_color_picker`)

Class: Community::KiboUiColorPicker::Component - BEM block `community-kibo_ui_color_picker`.
- `label:` (string) - The group's accessible name; "Color picker" when blank.
- `mode:` (string) - one of hex|rgb|css|hsl, default "hex" - The format the Select shows first: hex, rgb, css or hsl.
- `name:` (string) - The form parameter a hidden input submits the colour as (#RRGGBB or #RRGGBBAA).
- `selection_class:` (string) - Classes for the plane, such as its height (h-68, 272px, by default).
- `value:` (string) - default "#FF0000" - The colour: #RGB, #RRGGBB, #RRGGBBAA, rgb()/rgba() or hsl()/hsla(). Red by default, the colour the original opens on.
- PART `kibo-ui-color-picker` - The column holding every part | states: data-dragging (a press on the plane is being dragged) | vars: --kibo-ui-color-picker-hue (the hue the plane is drawn in, in degrees); --kibo-ui-color-picker-x (the marker's distance from the plane's left edge); --kibo-ui-color-picker-y (the marker's distance from the plane's top edge)
- PART `kibo-ui-color-picker-selection` - The saturation and lightness plane over the hue: a slider by arrow keys
- PART `kibo-ui-color-picker-marker` - The plane's ring where the colour sits
- PART `kibo-ui-color-picker-eye-dropper` - The outline icon button that picks a colour from the screen
- PART `kibo-ui-color-picker-format` - One format's read-only fields; only the chosen format's is shown
- PART `kibo-ui-color-picker-percent` - The alpha field with its % sign
- PART `kibo-ui-color-picker-input` - The hidden input that carries the colour for a form, with name:
- WIRING root: `community--kibo-ui-color-picker` registers; values value, hsla, mode, selection_text; actions slide on poetry:slider:change, pickMode on poetry:select:change
- WIRING selection: `community--kibo-ui-color-picker` actions press on pointerdown, navigate on keydown; targets selection
- WIRING eye_dropper: `community--kibo-ui-color-picker` actions pick on click; targets eyeDropper
- WIRING format: `community--kibo-ui-color-picker` targets format
- WIRING field: `community--kibo-ui-color-picker` targets field
- WIRING input: `community--kibo-ui-color-picker` targets input
- RULE: value: takes #RGB, #RRGGBB, #RRGGBBAA, rgb()/rgba() or hsl()/hsla(); mode: is the format shown first (hex, rgb, css or hsl).
- RULE: Listen for community--kibo-ui-color-picker:change (detail { value: [r, g, b, alpha], hex }) to act on a person's change; it fires per change, a drag's every step included.
- RULE: Give it name: inside a form and a hidden input submits the colour as #RRGGBB (#RRGGBBAA when it is see-through); a field on the page with data-kibo-ui-color-picker-for: the picker's id follows it both ways.
