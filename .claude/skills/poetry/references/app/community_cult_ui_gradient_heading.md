# community_cult_ui_gradient_heading - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_gradient_heading (`cult_ui_gradient_heading`)

Class: Community::CultUiGradientHeading::Component - BEM block `community-cult_ui_gradient_heading`.
Content block REQUIRED (the heading text) - a blockless call raises.
- `size:` (symbol) - one of default|xxs|xs|sm|md|lg|xl|xll|xxl|xxxl, default "default" - The type step, :xxs to :xxxl; :default matches :md.
- `tag:` (symbol) - one of h1|h2|h3|h4|h5|h6|p|div|span, default "h3" - The element the heading renders as, h1 to h6, p, div or span.
- `variant:` (symbol) - one of default|pink|light|secondary, default "default" - The tone: :default, :pink (the theme's primary colour), :light or :secondary.
- `weight:` (symbol) - one of default|thin|base|semi|bold|black, default "default" - The weight: :thin, :base, :semi, :bold or :black; :default is bold.
- PART `cult-ui-gradient-heading` - The heading element; class: and other attributes land here | states: data-variant=default|pink|light|secondary (always - the resolved tone)
- PART `cult-ui-gradient-heading-text` - The text span carrying the gradient, the size and the weight
- RULE: The text is the content block; pick tag: for the document outline (h3 by default), size: for the look.
- RULE: variant: :light is for dark surfaces and imagery; it stays light in both color schemes.
