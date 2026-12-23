# community_astryx_component_app_shell - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_app_shell (`astryx_component_app_shell`)

Class: Community::AstryxComponentAppShell::Component - BEM block `community-astryx_component_app_shell`.
- `breakpoint:` (symbol) - one of sm|md|lg|xl|2xl, default "md" - The width below which the phone form shows: sm (640px), md (768px), lg (1024px), xl (1280px) or 2xl (1536px).
- `content_padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - main's padding, a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10); 0 when unset.
- `height:` (symbol) - one of fill|auto, default "fill" - fill: the viewport's height, main and the side panel scrolling on their own; auto: at least the viewport's height, growing with the page.
- `mobile_nav:` (boolean) - default true - false keeps the wide layout at every width: no toggle and no drawer.
- `variant:` (symbol) - one of elevated|wash|surface|section, default "elevated" - elevated: wash navigation round a surface for the content, rounded at its top-start corner when both navigations show; wash: all wash; surface: all surface; section: no fill, rules between the navigation and the content.
Slots: banner (Above the top bar, full width: the astryx-component-banner item's banner, container: :section.), top_nav (The bar across the top: the astryx-component-top-nav item's bar.), side_nav (The start panel beside main: the astryx-component-side-nav item's column.).
- PART `astryx-component-app-shell` - The shell: a column holding the skip link and the layout, painted by its variant | states: data-variant=elevated|wash|surface|section (always); data-height=fill|auto (always); data-breakpoint=sm|md|lg|xl|2xl (mobile_nav: true - below its width the phone form shows); data-has-banner (set when the banner slot is filled; data-has-top-nav and data-has-side-nav likewise)
- PART `astryx-component-app-shell-skip-link` - The skip link, first in the page, shown while focused; it focuses main
- PART `astryx-component-app-shell-header` - The header region (role=banner): the banner, then the bar
- PART `astryx-component-app-shell-banner` - The banner slot's wrapper
- PART `astryx-component-app-shell-bar` - The top bar's row: the top navigation, then the toggle
- PART `astryx-component-app-shell-side` - The start panel holding the side navigation; the phone bar when there is no top bar
- PART `astryx-component-app-shell-content` - The content region's box, painted the surface; the elevated corner is drawn under it
- PART `astryx-component-app-shell-main` - The <main> landmark, focusable from the skip link
- PART `astryx-component-app-shell-drawer-heading` - In the drawer, over its header row: the heading moved there while it is open
- PART `astryx-component-app-shell-drawer` - The drawer's body, a <nav> named Navigation
- PART `astryx-component-app-shell-drawer-items` - The bar's page links, moved here as rows while the drawer is open
- PART `astryx-component-app-shell-drawer-divider` - The rule between the bar's links and the side navigation
- PART `astryx-component-app-shell-drawer-side` - The side navigation, moved here while the drawer is open
- WIRING root: `community--astryx-component-app-shell` registers; values breakpoint (if phone?)
- WIRING skip_link: `community--astryx-component-app-shell` actions skip on click
- WIRING header: `community--astryx-component-app-shell` targets header
- WIRING main: `community--astryx-component-app-shell` targets main
- WIRING toggle: `community--astryx-component-app-shell` actions fill on click; targets toggle
- WIRING drawer_heading: `community--astryx-component-app-shell` targets heading
- WIRING drawer: `community--astryx-component-app-shell` actions activate on click; targets drawer
- WIRING drawer_items: `community--astryx-component-app-shell` targets items
- WIRING drawer_side: `community--astryx-component-app-shell` targets sideHolder
- RULE: Use one app shell as the page's root: with_top_nav holds the astryx-component-top-nav item's bar, with_side_nav the astryx-component-side-nav item's column, with_banner a full-width banner; the block is the page's main content.
- RULE: The shell renders the <main> landmark and the skip link; never add another <main> inside it.
- RULE: height: :fill (the default) is the viewport's height with main scrolling on its own; inside a bounded box, pass class: "h-full min-h-0".
- RULE: content_padding: takes a step of the spacing scale (6 is 24px); unset, main has no padding.
- RULE: Below breakpoint: (md by default) the side navigation and the bar's page links move into a drawer behind a menu toggle; mobile_nav: false keeps the wide layout at every width.
