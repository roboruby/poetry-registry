# community_astryx_component_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_grid (`astryx_component_grid`)

Class: Community::AstryxComponentGrid::Component - BEM block `community-astryx_component_grid`.
- `align:` (symbol) - one of start|center|end|stretch - How items sit in their cells vertically (align-items). Unset, an item with no size of its own stretches.
- `column_gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The space between columns, over gap; a capped columns: subtracts it.
- `columns:` (any) - A count of equal tracks (3), which never reflows, or { min_width: 240, max: 4, repeat: :fill }: tracks of at least min_width pixels, at most max of them, repeat :fill keeping empty tracks or :fit collapsing them. Unset, one column.
- `gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The space between rows and columns: a step of the spacing scale.
- `justify:` (symbol) - one of start|center|end|stretch - How items sit in their cells horizontally (justify-items). Unset, an item with no size of its own stretches.
- `row_gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The space between rows, over gap.
- `row_height:` (any) - The height of each implicit row, in pixels; pair it with grid.span(rows: N) for tiles of different heights.
- PART `astryx-component-grid` - The grid container: its children, and the spans among them, are its items | states: data-columns (set when columns: is a count: the count); data-gap (set when gap: is: the step, as written on the scale (0.5, 2)); data-align=start|center|end|stretch (set when align: is); data-justify=start|center|end|stretch (set when justify: is); data-astryx-component-grid-tracks (set when columns: or row_height: is: the name its <style> block is scoped to) | vars: --astryx-component-grid-columns (The track template the grid's <style> block computes from columns:); --astryx-component-grid-row-height (The implicit row height from row_height:)
- PART `astryx-component-grid-span` - An item spanning columns or rows: a one-column grid of its own, so what it holds fills it
- RULE: For columns that must survive a phone, pass columns: { min_width: 240, max: 4 }: at most four columns of at least 240px, one full-width column when narrow. A count (columns: 4) never reflows; keep it for rows that must stay fixed, such as a week.
- RULE: Space items with gap:, row_gap: and column_gap:, never margins: each takes a step of the scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10).
- RULE: An item that spans tracks is grid.span(columns: 2, rows: 2) { ... } inside the grid's block, written where it falls among the other items; columns: :full spans every column.
- RULE: Size the grid with classes (w-full, max-w-md, min-h-64): it takes no width or height option.
