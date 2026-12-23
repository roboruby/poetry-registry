# community_assistant_ui_tooltip_icon_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_tooltip_icon_button (`assistant_ui_tooltip_icon_button`)

Class: Community::AssistantUiTooltipIconButton::Component - BEM block `community-assistant_ui_tooltip_icon_button`.
Content block REQUIRED (the icon, such as a poetry_icon) - a blockless call raises.
- `disabled:` (boolean) - default false - Disables the button.
- `href:` (string) - A link target; the button renders as a link.
- `side:` (symbol) - one of top|right|bottom|left, default "bottom" - Where the bubble opens: top, right, bottom or left.
- `tooltip:` (string) - required - The action's name: the button's accessible name and the bubble's text.
- `type:` (symbol) - default "button" - The native button type: button, submit or reset.
- `variant:` (symbol) - default "ghost" - The Button variant.
- PART `assistant-ui-tooltip-icon-button` - The tooltip's root around the button and its bubble, with no box of its own
- RULE: tooltip: is the action's short name (Copy, Refresh, Send message): it names the button and fills the bubble.
- RULE: The block is the icon alone, a poetry_icon. class:, data and aria attributes land on the button, and a data-action there joins the tooltip's own wiring.
