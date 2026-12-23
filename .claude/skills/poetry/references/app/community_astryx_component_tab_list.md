# community_astryx_component_tab_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_tab_list (`astryx_component_tab_list`)

Class: Community::AstryxComponentTabList::Component - BEM block `community-astryx_component_tab_list`.
Content block REQUIRED (the tabs: list.tab(value:, label:) for each) - a blockless call raises.
- `controlled:` (boolean) - default false - A press only dispatches :change; the page moves the selection with a "--value" command or the value attribute, as the original's value and onChange.
- `divider:` (boolean) - default false - A 1px border-colour rule under the strip, 4px below the tabs, the indicator on it.
- `full_bleed:` (boolean) - default false - Reaches out through the container's --astryx-container-padding-inline-* to its edges.
- `label:` (string) - The strip's accessible name; "Tabs" when blank.
- `layout:` (symbol) - one of hug|fill, default "hug" - hug sizes each tab to its content; fill stretches the tabs equally across the strip.
- `overflow:` (symbol) - one of auto|scroll|visible, default "auto" - auto and scroll scroll a strip narrower than its tabs; visible lets them spill out.
- `role:` (string) - tablist for the tabs pattern; unset, a <nav> landmark; any other role is kept on the <nav>.
- `size:` (symbol) - one of sm|md|lg, default "md" - sm, md or lg: tabs at least 28, 32 or 36px tall.
- `value:` (string) - The selected tab's value: a list.tab's value: or a list.menu option's.
- PART `astryx-component-tab-list` - The <nav> named by label: (a <div> with role: :tablist), holding the strip and, when it scrolls, its two arrows | states: data-size=sm|md|lg (always); data-layout=hug|fill (always); data-overflow=scroll|visible (always); data-divider (set when divider: is true); data-full-bleed (set when full_bleed: is true)
- PART `astryx-component-tab-list-strip` - The row of tabs, which scrolls sideways (role="tablist" with role: :tablist) | states: data-overflow-start (set by the controller while tabs hide past the start edge, which then fades); data-overflow-end (set by the controller while tabs hide past the end edge, which then fades)
- PART `astryx-component-tab-list-scroll-start` - The arrow that scrolls back, hidden from assistive technology, shown while tabs hide past the start
- PART `astryx-component-tab-list-scroll-end` - The arrow that scrolls on, hidden from assistive technology, shown while tabs hide past the end
- PART `astryx-component-tab-list-tab` - A tab: a <button>, an <a> with href:, or role="tab" in a tablist | states: data-value (the tab's value:); data-selected (set on the selected tab (aria-current="true", or aria-selected="true" in a tablist))
- PART `astryx-component-tab-list-tab-hover` - The tab's hover and press layer under its content
- PART `astryx-component-tab-list-tab-icon` - The icon before the label, 14, 16 or 18px by size | states: data-icon-state=rest|selected (with selected_icon:)
- PART `astryx-component-tab-list-tab-label` - The label and its semibold sizer in one cell, so selection never moves it
- PART `astryx-component-tab-list-tab-label-text` - The label's text
- PART `astryx-component-tab-list-tab-label-sizer` - The semibold copy that holds the label's width, hidden
- PART `astryx-component-tab-list-tab-end` - The tab's end content
- PART `astryx-component-tab-list-tab-indicator` - The 2px bar on the selected tab's bottom edge
- PART `astryx-component-tab-list-menu-chevron` - The menu trigger's chevron, turned up while the menu is open
- PART `astryx-component-tab-list-menu-option` - A menu row's icon and label
- PART `astryx-component-tab-list-menu-icon` - A menu row's icon, 16px in the muted colour
- PART `astryx-component-tab-list-menu-check` - The check at the chosen row's end, in the primary colour
- WIRING root: `community--astryx-component-tab-list` registers; values tabs, scrolls, value, controlled (if controlled); actions press on click, key on keydown, focused on focusin, chosen on poetry:menu:change, morphed on turbo:morph-element, command on command
- WIRING strip: `community--astryx-component-tab-list` actions edges on scroll; targets strip
- WIRING scroll_start: `community--astryx-component-tab-list` actions hold on mousedown, back on click; targets startArrow
- WIRING scroll_end: `community--astryx-component-tab-list` actions hold on mousedown, ahead on click; targets endArrow
- RULE: Write the tabs in the block with list.tab(value:, label:); its block is non-interactive end content (a badge, a status dot).
- RULE: value: selects the tab (or menu option) with that value; listen for community--astryx-component-tab-list:change for a press.
- RULE: controlled: true when the page decides what a press selects: the press only dispatches :change, and the page sets the value with a "--value" command (commandfor the list's id:) or the value attribute, which dispatch nothing.
- RULE: Use role: :tablist only when the strip switches panels in place, with panel_id: on every tab; only tabs may sit in a tablist, so no list.menu or other controls there.
- RULE: list.menu(label:, options: [{ value:, label:, icon: }]) gathers extra tabs in a menu; never put a link or button in a tab.
