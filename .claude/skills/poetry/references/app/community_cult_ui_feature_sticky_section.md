# community_cult_ui_feature_sticky_section - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_feature_sticky_section (`cult_ui_feature_sticky_section`)

Class: Community::CultUiFeatureStickySection::Component - BEM block `community-cult_ui_feature_sticky_section`.
Slot REQUIRED: with_section (at least one section) - a call without it raises.
- `value:` (integer) - default 0 - The index of the section marked active on load.
Slots: sections (One section: title: (the trigger's words and the panel's heading); the block is the panel's content; class: lands on the panel.; many; with_section yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-feature-sticky-section` - The row: the list's column and the panels' column | vars: --cult-ui-feature-sticky-section-panel-min-height (the panels' minimum height, 50vh by default)
- PART `cult-ui-feature-sticky-section-aside` - The column holding the sticky list
- PART `cult-ui-feature-sticky-section-list` - The sticky list of triggers
- PART `cult-ui-feature-sticky-section-item` - One list item | states: data-state=active|inactive (always)
- PART `cult-ui-feature-sticky-section-trigger` - The button that scrolls to a panel; aria-current is true on the active one | states: data-state=active|inactive (always)
- PART `cult-ui-feature-sticky-section-content` - The column of panels
- PART `cult-ui-feature-sticky-section-panel` - One section's card | states: data-index (the section's index)
- PART `cult-ui-feature-sticky-section-title` - The panel's heading
- PART `cult-ui-feature-sticky-section-body` - The panel's content, in muted text
- WIRING root: `community--cult-ui-feature-sticky-section` registers; values value
- WIRING trigger: `community--cult-ui-feature-sticky-section` actions show on click; targets trigger
- WIRING panel: `community--cult-ui-feature-sticky-section` targets panel
- RULE: Sections via with_section(title:) { body }; the title names the trigger and heads the panel, the block is the panel's content.
- RULE: value: is the index of the section marked active on load (0 by default); the controller moves it as the page scrolls.
- RULE: Panels are at least 50vh tall. Set the custom property --cult-ui-feature-sticky-section-panel-min-height (for example with a class [--cult-ui-feature-sticky-section-panel-min-height:400px]) where the page has no viewport height to measure, as in a frame.
- RULE: Listen for community--cult-ui-feature-sticky-section:change (detail.index) to follow the active section.
