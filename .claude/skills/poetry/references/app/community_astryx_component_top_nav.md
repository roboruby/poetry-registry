# community_astryx_component_top_nav - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_top_nav (`astryx_component_top_nav`)

Class: Community::AstryxComponentTopNav::Component - BEM block `community-astryx_component_top_nav`.
- `label:` (string) - default "Top navigation" - The navigation landmark's accessible name.
Slots: heading (The product's heading at the bar's start: heading: (its name), heading_href:, superheading:, superheading_href:, subheading:, subheading_href:, logo_label: and end_content: (markup at the heading's trailing edge); the block is its logo.; with_heading yields NOTHING to the block - no |param|, write content directly; with_heading keywords: heading:, heading_href:, superheading:, superheading_href:, subheading:, subheading_href:, logo_label:, end_content: ONLY), heading_menu (The heading's menu: the block adds poetry_dropdown_menu's rows (menu.with_item(href:) { label }, with_separator, with_label); size: :sm, :md (the default) or :lg sets the panel's minimum width and each row's padding. It opens on a click and when the pointer rests on the heading. Needs with_heading.; with_heading_menu yields NOTHING to the block - no |param|, write content directly; with_heading_menu keywords: size: ONLY), start_content (After the heading, at the bar's start: the page links (nav.item) or breadcrumbs.), center_content (At the bar's middle while the regions fit one row: tabs, a search field or the page links.), end_content (At the bar's end: search, icon buttons, a profile menu.).
- PART `astryx-component-top-nav` - The <nav> landmark, named by label: | states: data-center (set when the bar has center content, which keeps it at the bar's middle); data-astryx-component-top-nav-anchor (set when a mega menu opens under the bar: the key its panel is placed against)
- PART `astryx-component-top-nav-left` - The original's left section: the heading region, then the start region
- PART `astryx-component-top-nav-heading` - The heading region, holding the heading
- PART `astryx-component-top-nav-start` - The start content region
- PART `astryx-component-top-nav-center` - The center content region
- PART `astryx-component-top-nav-end` - The end content region at the bar's end (with center content, the right section)
- PART `astryx-component-top-nav-heading-content` - The heading: a <div>, or an <a> when the whole heading is one link; with a menu, the <div> the panel is placed against | states: data-columns=logo-text|text|logo-links|links|logo-menu|menu (with heading text or a menu); data-link (set when the whole heading is one link); data-menu (set when the heading has a menu: its chevron (.astryx-component-top-nav-heading-chevron, the dropdown's trigger) covers the heading's free area)
- PART `astryx-component-top-nav-heading-logo` - The logo before the text: a <span>, or an <a> to heading_href: beside other links
- PART `astryx-component-top-nav-heading-text` - The column of the superheading, the heading and the subheading
- PART `astryx-component-top-nav-heading-superheading` - The line above the heading
- PART `astryx-component-top-nav-heading-row` - With a menu, the heading's text and the chevron after it
- PART `astryx-component-top-nav-heading-title` - The heading's text; with a menu and heading_href:, an <a>
- PART `astryx-component-top-nav-heading-subheading` - The line below the heading
- PART `astryx-component-top-nav-heading-end` - end_content: at the heading's trailing edge
- PART `astryx-component-top-nav-item` - A page link (<a>) or an action (<button>) from nav.item | states: data-selected (set on the current page, beside aria-current="page"); data-icon-only (set when the label names the item and only its icon shows)
- PART `astryx-component-top-nav-dropdown` - A bar menu from nav.menu: the wrapper of Poetry's dropdown menu, its trigger (.astryx-component-top-nav-trigger) and its panel (.astryx-component-top-nav-dropdown-panel)
- PART `astryx-component-top-nav-dropdown-tile` - A menu row's 40px icon tile
- PART `astryx-component-top-nav-dropdown-text` - A menu row's title and description
- PART `astryx-component-top-nav-dropdown-title` - A menu row's title
- PART `astryx-component-top-nav-dropdown-description` - A menu row's description
- PART `astryx-component-top-nav-mega-menu` - A mega menu from nav.mega_menu: the wrapper of Poetry's popover, its trigger (.astryx-component-top-nav-trigger) and its panel (.astryx-component-top-nav-mega-panel)
- PART `astryx-component-top-nav-mega-content` - The mega menu's role=group of links, named by its label, that scrolls when the window is short
- PART `astryx-component-top-nav-mega-items` - The two-column grid of the mega menu's items
- PART `astryx-component-top-nav-mega-featured` - The mega menu's muted featured column
- PART `astryx-component-top-nav-mega-item` - A mega menu item: an <a> with href:, else a <button>
- PART `astryx-component-top-nav-mega-tile` - A mega menu item's 40px icon tile
- PART `astryx-component-top-nav-mega-text` - A mega menu item's title and description
- PART `astryx-component-top-nav-mega-title` - A mega menu item's title
- PART `astryx-component-top-nav-mega-description` - A mega menu item's description
- PART `astryx-component-top-nav-featured-card` - The featured card: an image, a title, a description and a link
- PART `astryx-component-top-nav-featured-image` - The featured card's 140px image
- PART `astryx-component-top-nav-featured-body` - The featured card's text and link
- PART `astryx-component-top-nav-featured-title` - The featured card's title
- PART `astryx-component-top-nav-featured-description` - The featured card's description
- PART `astryx-component-top-nav-featured-link` - The featured card's link, with a trailing arrow
- PART `astryx-component-top-nav-featured-arrow` - The arrow after the featured card's link, mirrored right to left
- WIRING hover: `community--astryx-component-top-nav` registers
- RULE: Render page links with nav.item(label:, href:, selected:) inside with_start_content or with_center_content; the block's own output is the start content when with_start_content is not given.
- RULE: with_heading(heading:, heading_href:) { logo } draws the product's heading; the block is its logo, and end_content: sits at the heading's trailing edge.
- RULE: Mark the current page with selected: true, which sets aria-current="page"; give each bar on a page its own label:.
- RULE: End content is the host's: icon buttons are poetry_button(variant: :ghost, size: :icon, label:).
- RULE: A heading menu is nav.with_heading_menu(size:) { |menu| menu.with_item(href:) { label } } beside with_heading; its rows are poetry_dropdown_menu's (with_item, with_separator, with_label).
- RULE: A bar menu is nav.menu(label:, items: [{ title:, description:, icon:, href: }]); a wide panel of links is nav.mega_menu(label:) { |menu| menu.item(...); menu.with_featured { menu.featured_card(...) } }. Never hand-roll a hover menu in the bar.
