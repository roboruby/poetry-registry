# community_astryx_component_outline - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_outline (`astryx_component_outline`)

Class: Community::AstryxComponentOutline::Component - BEM block `community-astryx_component_outline`.
- `active_id:` (string) - The active heading's id. Set, the outline is controlled and never follows the scroll.
- `density:` (symbol) - one of default|compact, default "default" - default pads each link 8px top and bottom; compact 4px.
- `from:` (string) - A CSS selector of a container whose h1-h6 become the items in the browser, a heading without an id left out.
- `items:` (any) - default [] - The headings, in order: hashes of id: (the heading's id), label: and level: (1 to 6).
- `label:` (string) - The nav landmark's name; "Table of contents" when blank. A caller's aria-label wins.
- `offset:` (integer) - default 0 - The height in px of a fixed header over the top of the scroller: headings activate and land that far lower, below their own scroll-margin-top.
- `scroll_container:` (string) - A CSS selector of the element whose scroll the outline follows, in place of its nearest scrolling ancestor.
- `scroll_on_click:` (boolean) - default true - false leaves the scroll to the host: a click still sets the active item, the hash and the events.
- PART `astryx-component-outline` - The <nav> landmark: the list, the track and the active bar | states: data-density=default|compact (always)
- PART `astryx-component-outline-list` - The <ul role=list> of links, rebuilt in the browser with from:
- PART `astryx-component-outline-item` - One heading's <li role=listitem>
- PART `astryx-component-outline-link` - The heading's href="#id" link, indented by its level | states: data-level=1|2|3|4|5|6 (always); data-active (the active heading's link, which also carries aria-current="location"); data-astryx-component-outline-id (always - the heading's id, in the controller's events)
- PART `astryx-component-outline-label` - The label, cut with an ellipsis
- PART `astryx-component-outline-track` - The 2px track before the list, aria-hidden
- PART `astryx-component-outline-line` - The track's painted rule
- PART `astryx-component-outline-indicator` - The bar beside the active link, placed on it by CSS anchor positioning
- PART `astryx-component-outline-template` - With from:, the <template> of one item the controller fills for each heading
- WIRING root: `community--astryx-component-outline` registers; values active_id (if), controlled, offset, scroll_on_click, from (if), scroll_container (if); actions click on click, keydown on keydown, command on command, morphed on turbo:morph-element
- WIRING list: `community--astryx-component-outline` targets list
- WIRING template: `community--astryx-component-outline` targets template
- RULE: Give items: as a list of hashes { id:, label:, level: }; each id: is the id of a heading on the page.
- RULE: Or pass from: a CSS selector of the article; its h1-h6 become the items in the browser.
- RULE: Leave active_id: unset to follow the scroll; set it only when a script of the page owns the active item.
- RULE: When the article scrolls in its own box beside the outline, pass scroll_container: that box's selector.
- RULE: Set offset: to the height of a fixed header over the content, so headings land below it.
- RULE: Listen for community--astryx-component-outline:active-change, :navigate-start and :navigate-end ({ id }).
