# community_astryx_component_metadata_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_metadata_list (`astryx_component_metadata_list`)

Class: Community::AstryxComponentMetadataList::Component - BEM block `community-astryx_component_metadata_list`.
Content block REQUIRED (the items: list.item(label: ...) { value } for each) - a blockless call raises.
- `columns:` (any) - default "single" - :single (the default), :multi (as many 280px columns as fit) or a count.
- `described_by:` (string) - The id of the element that describes the list (aria-describedby on the <dl>).
- `label:` (string) - Names the list for assistive technology (aria-label on the <dl>).
- `label_position:` (symbol) - one of start|top - :start (beside the value) or :top (above it). Unset, :start in one column and :top in several.
- `label_width:` (any) - The label track's width with labels at the start: pixels (120) or a length ("10rem", "30%").
- `labelled_by:` (string) - The id of the element that names the list (aria-labelledby on the <dl>).
- `max_items:` (integer) - Shows this many items and hides the rest behind a Show more button.
- `orientation:` (symbol) - one of vertical|horizontal, default "vertical" - :vertical (rows or columns) or :horizontal (a row of stacked items that wraps).
- `title:` (string) - Text above the list. It does not name the list: pass label: or with_heading for that.
Slots: heading (Rich content in title:'s place, such as a heading element that gives the list a place in the page outline.).
- PART `astryx-component-metadata-list` - The column holding the title, Poetry's metadata list and the toggle | states: data-columns (always: single, multi or the count); data-orientation=vertical|horizontal (always); data-label-position=start|top (always: the position in force (top when horizontal)); data-astryx-component-metadata-list-tracks (set with a count of columns or a label width: the name its <style> block is scoped to) | vars: --astryx-component-metadata-list-columns (On the <dl>: the track template the <style> block computes from columns: or label_width:)
- PART `astryx-component-metadata-list-title` - The title above the list (title: or with_heading)
- PART `astryx-component-metadata-list-icon` - An item's icon before its label, 16px in the muted colour
- PART `astryx-component-metadata-list-toggle` - The Show more / Show less button after the list
- WIRING root: `community--astryx-component-metadata-list` (if collapsible?) registers; values more_label, less_label; actions morphed on turbo:morph-element
- WIRING toggle: `community--astryx-component-metadata-list` actions toggle on click; targets toggle
- WIRING row: `community--astryx-component-metadata-list` targets row
- RULE: Add each fact with list.item(label: ...) { value } inside the block; the value block takes any markup (a badge, a link, tokens).
- RULE: Labels sit at the start in one column and on top with columns: :multi or a count; pass label_position: to choose.
- RULE: orientation: :horizontal is a wrapping row of stacked items, not labels beside values.
- RULE: max_items: hides the rest behind a Show more button; give the list a label: when nothing else names it.
