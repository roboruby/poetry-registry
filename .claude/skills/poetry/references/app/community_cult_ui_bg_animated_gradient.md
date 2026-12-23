# community_cult_ui_bg_animated_gradient - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_bg_animated_gradient (`cult_ui_bg_animated_gradient`)

Class: Community::CultUiBgAnimatedGradient::Component - BEM block `community-cult_ui_bg_animated_gradient`.
- `animation_duration:` (float) - default 5.0 - Seconds to pass from the first gradient to the last; the way back takes as long.
- `gradients:` (any) - default [{"center_x" => 30, "center_y" => 70, "stops" => [{"color" => "#3498DB", "position" => 0}, {"color" => "#2980B9", "position" => 25}, {"color" => "#1ABC9C", "position" => 50}, {"color" => "transparent", "position" => 75}]}, {"center_x" => 70, "center_y" => 30, "stops" => [{"color" => "#16A085", "position" => 0}, {"color" => "#2980B9", "position" => 25}, {"color" => "#3498DB", "position" => 50}, {"color" => "transparent", "position" => 75}]}] - The gradients the background moves through, in order: each { center_x:, center_y:, stops: [{ color:, position: }] }, numbers in percent of the box. The original demo's two blue and teal gradients by default.
- PART `cult-ui-bg-animated-gradient` - The positioned box the gradient fills; its height comes from class:
- PART `cult-ui-bg-animated-gradient-layer` - The decorative layer over the whole box, painted with the gradient
- PART `cult-ui-bg-animated-gradient-content` - The content above the gradient
- WIRING root: `community--cult-ui-bg-animated-gradient` registers; values gradients, animation_duration; actions command on command
- WIRING layer: `community--cult-ui-bg-animated-gradient` targets layer
- RULE: A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and a surface under its transparent stops (bg-background), and put the page's content in its block.
- RULE: gradients: is a list of { center_x:, center_y:, stops: [{ color:, position: }] } in percent; colours take any CSS colour, theme tokens such as var(--chart-1) included. Gradients with as many colours mix as the background moves between them; a different count switches at once.
- RULE: With an id:, controls on the page edit it at once (data-cult-ui-bg-animated-gradient-for: the id and -option: animation_duration, center_x, center_y, color or position), and buttons with commandfor: the id run --add-gradient, --remove-gradient, --add-stop, --remove-stop and --copy.
