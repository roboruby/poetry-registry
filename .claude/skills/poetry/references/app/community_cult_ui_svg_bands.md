# community_cult_ui_svg_bands - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_svg_bands (`cult_ui_svg_bands`)

Class: Community::CultUiSvgBands::Component - BEM block `community-cult_ui_svg_bands`.
- `flip:` (symbol) - one of none|vertical|horizontal|both, default "none" - none, vertical, horizontal or both: mirrors the band about its centre.
- `shape:` (symbol) - one of flat_single_angle_band|castle_wall_band|symmetric_v_band|notched_top_band|zigzag_sawtooth_band|center_tab_band|diagonal_slash_band|arrow_chevron_band|staircase_band|stepped_left_steep_right_band|stepped_inset_frame|angled_corner_panel|dual_side_notch_frame|top_band_steep_right|top_band_steep_both|top_band_steep_left|bottom_band_steep_right|wavy_bottom_edge|center_tab_top_band|tall_angled_hero_panel|pyramid_step_band|pyramid_step_band_lots_of_steps, default "flat_single_angle_band" - Which named band to draw, the original's export in snake_case.
- `path:` (string) - A closed path to draw in place of a named band, in the viewBox's units.
- `teeth:` (integer) - default 12 - The zigzag band's tooth count (2 or more); other bands ignore it.
- `title:` (string) - The accessible name; a named band's own title, else "Decorative section shape".
- `view_box:` (string) - The viewBox of a custom path, such as "0 0 2400 180"; required with path:.
- PART `cult-ui-svg-bands` - The SVG, titled with the band's name
- RULE: shape: names one of 22 bands: flat_single_angle_band, castle_wall_band, symmetric_v_band, notched_top_band, zigzag_sawtooth_band, center_tab_band, diagonal_slash_band, arrow_chevron_band, staircase_band, stepped_left_steep_right_band, stepped_inset_frame, angled_corner_panel, dual_side_notch_frame, top_band_steep_right, top_band_steep_both, top_band_steep_left, bottom_band_steep_right, wavy_bottom_edge, center_tab_top_band, tall_angled_hero_panel, pyramid_step_band, pyramid_step_band_lots_of_steps.
- RULE: path: and view_box: draw a custom closed path instead of a named band; build the path with Community::CultUiSvgBands::Shapes.castle_wall_band_path(teeth) or zigzag_sawtooth_band_path(teeth).
- RULE: The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class holds it to a height, centred. The outline is one viewBox unit wide.
