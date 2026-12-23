# community_cult_ui_merging_bubbles - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_merging_bubbles (`cult_ui_merging_bubbles`)

Class: Community::CultUiMergingBubbles::Component - BEM block `community-cult_ui_merging_bubbles`.
- `end_logo:` (symbol) - one of nextjs|vercel - The right bubble's mark: :nextjs or :vercel. The end_icon slot wins.
- `show_plus:` (boolean) - default true - The faint plus between the two bubbles.
- `size:` (symbol) - one of xs|sm|md|lg, default "md" - xs 160 by 72 px, sm 200 by 88, md 280 by 124 or lg 400 by 176.
- `start_logo:` (symbol) - one of nextjs|vercel - The left bubble's mark: :nextjs or :vercel. The start_icon slot wins.
Slots: start_icon (SVG markup for the left bubble, stretched to fill its box.), end_icon (SVG markup for the right bubble, stretched to fill its box.).
- PART `cult-ui-merging-bubbles` - The bubble
- PART `cult-ui-merging-bubbles-drawing` - The dumbbell outline
- PART `cult-ui-merging-bubbles-plus` - The plus between the bubbles
- PART `cult-ui-merging-bubbles-start-icon` - The left bubble's icon
- PART `cult-ui-merging-bubbles-end-icon` - The right bubble's icon
- RULE: size: is :xs, :sm, :md (the default) or :lg; the bubble shrinks with its container, never wider than it.
- RULE: start_logo: and end_logo: take :nextjs or :vercel; the start_icon and end_icon slots take any SVG and win over them.
- RULE: A slot's SVG is stretched to fill its box; give it a viewBox.
