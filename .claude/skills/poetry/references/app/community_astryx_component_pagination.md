# community_astryx_component_pagination - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_pagination (`astryx_component_pagination`)

Class: Community::AstryxComponentPagination::Component - BEM block `community-astryx_component_pagination`.
- `disabled:` (boolean) - default false - Dims every control and refuses every press.
- `first_last:` (boolean) - Double-chevron first and last buttons: shown in the input variant unless false, in compact only when true.
- `label:` (string) - The landmark's accessible name ("Pagination").
- `more:` (boolean) - default false - With no total, whether a page follows the current one (cursor pagination).
- `page:` (integer) - required - The current page, from 1.
- `page_label:` (string) - The word before the input variant's box ("Page").
- `page_size:` (integer) - Items on a page (10 when left out).
- `page_size_options:` (any) - default [] - Page sizes to choose from; shows the page size selector.
- `path:` (any) - A proc from a page (and the page size) to its address; makes the controls links.
- `sibling_count:` (integer) - default 1 - Page buttons on each side of the current page in the pages variant.
- `size:` (symbol) - one of sm|md, default "md" - sm (28px controls) or md (32px).
- `step:` (integer) - default 1 - How many pages previous and next move.
- `total_items:` (integer) - How many items there are; the page count is reckoned from it and page_size:.
- `total_pages:` (integer) - How many pages there are; wins over total_items:.
- `variant:` (symbol) - one of pages|count|compact|dots|input|none, default "pages" - What sits between previous and next: pages, count, compact, dots, input or none.
- PART `astryx-component-pagination` - The <nav> landmark: the page size selector, then the row of controls | states: data-variant=pages|count|compact|dots|input|none (always); data-size=sm|md (always)
- PART `astryx-component-pagination-page-size` - The page size selector's 80px seat
- PART `astryx-component-pagination-list` - The row of controls, which wraps when it does not fit
- PART `astryx-component-pagination-ellipsis` - An elided run of pages, hidden from assistive technology
- PART `astryx-component-pagination-info` - The count or compact text
- PART `astryx-component-pagination-dots` - The dots' radio group
- PART `astryx-component-pagination-dot` - One page's dot, a role=radio button; aria-checked on the current page
- PART `astryx-component-pagination-input-group` - The input variant's word, box and total
- PART `astryx-component-pagination-input-label` - The word before the box
- PART `astryx-component-pagination-input-box` - The page box's seat: 32px, 28px at sm, wider while an entry is refused
- PART `astryx-component-pagination-input-total` - The total after the box ("/ 10")
- WIRING root: `community--astryx-component-pagination` registers; values page, total_pages (if), total_items (if), page_size, more, sibling_count, step, variant, disabled, links, page_url (if page_url_template), size_urls (if), words, locale; actions press on click, hold on mousedown, key on keydown, follow on focusin, commit on community--astryx-component-number-input:change, resize on community--astryx-component-selector:change, morphed on turbo:morph-element
- RULE: page: is the current page, from 1; give total_items: (with page_size:) or total_pages:, or more: true when the total is unknown.
- RULE: path: ->(page) { orders_path(page:) } makes every page control a link; without it the controls are buttons and the page moves in the browser, dispatching community--astryx-component-pagination:change with { page }.
- RULE: variant: is :pages (the default), :count, :compact, :dots, :input or :none; give each pagination on a page its own label:.
