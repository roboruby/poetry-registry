# community_cult_ui_hero_heatmap - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hero_heatmap (`cult_ui_hero_heatmap`)

Class: Community::CultUiHeroHeatmap::Component - BEM block `community-cult_ui_hero_heatmap`.
- `angle:` (float) - The direction the heat sweeps, in degrees (0).
- `color_back:` (string) - The colour round the image: black on the desktop pill, clear on the phone.
- `colors:` (any) - The heat palette, one to ten CSS colours from cold to hot.
- `contour:` (float) - How bright the image's own edges glow, 0 to 1 (0.5).
- `cta:` (any) - default {} - The call to action over the original's: label:, href:, target: and rel: (nil drops target or rel).
- `description:` (string) - The paragraph under the heading; the original's words when blank, and with_description for markup.
- `desktop_shader:` (any) - default {} - The desktop pill's settings, over the root's.
- `height:` (integer) - The height of the desktop shader's box in pixels (720), centred on the pill.
- `image:` (string) - required - The picture the shader lights, best a dark logo on a light or clear ground; it must answer CORS for the shader to read it, and shows plain until then.
- `inner_glow:` (float) - How far the heat fills the image's shapes, 0 to 1.
- `mobile_shader:` (any) - default {} - The phone's visual's settings, over the root's.
- `noise:` (float) - Grain over the heat, 0 to 1 (0).
- `outer_glow:` (float) - How far the heat spills round the image, 0 to 1.
- `scale:` (float) - The image's size in its box: 0.55 on the desktop pill, 0.68 on the phone.
- `show_badges:` (boolean) - default true - Whether the tech-stack badges show (from the desktop breakpoint up).
- `show_cta:` (boolean) - default true - Whether the call to action shows.
- `speed:` (float) - How fast the heat moves: 1 on the desktop pill, 0.85 on the phone; 0 holds it.
- `sr_title:` (string) - default "AI SDK Agents" - The page heading for assistive technology (a hidden h1).
- `subtitle:` (string) - default "Copy and Paste" - The heading's second line.
- `tech_stack:` (any) - default [{"name" => "Next.js", "version" => "v16", "logo" => "nextjs"}, {"name" => "AI SDK", "version" => "v6", "logo" => "ai_sdk"}] - The badges: name:, an optional version:, and logo: :nextjs or :ai_sdk for the original's logos.
- `title:` (string) - default "AI SDK Agents" - The heading's first line.
- `width:` (integer) - The width of the desktop shader's box in pixels (1280), never more than the pill.
- PART `cult-ui-hero-heatmap` - The section: the copy above, the phone's visual behind it (isolate)
- PART `cult-ui-hero-heatmap-container` - The grid: one column, then the copy beside the pill from lg: up
- PART `cult-ui-hero-heatmap-content` - The copy's column
- PART `cult-ui-hero-heatmap-heading-wrap` - The heading's box
- PART `cult-ui-hero-heatmap-heading` - The visible heading: title:, a break, subtitle:
- PART `cult-ui-hero-heatmap-description-wrap` - The paragraph's box
- PART `cult-ui-hero-heatmap-description` - The paragraph
- PART `cult-ui-hero-heatmap-cta-wrap` - The call to action's row
- PART `cult-ui-hero-heatmap-cta` - The box round Poetry's button
- PART `cult-ui-hero-heatmap-badges-wrap` - The badges' row, shown from lg: up
- PART `cult-ui-hero-heatmap-badges` - The badges, Poetry's outline badge wearing the original's card look
- PART `cult-ui-hero-heatmap-badge-icon` - A badge's logo
- PART `cult-ui-hero-heatmap-visual` - The desktop pill's column, shown from lg: up
- PART `cult-ui-hero-heatmap-desktop` - The pill; data-drawn once the shader has drawn
- PART `cult-ui-hero-heatmap-mobile` - The phone's visual behind the hero's foot, hidden from lg: up; data-drawn once the shader has drawn
- PART `cult-ui-hero-heatmap-fade` - The page's background fading the phone's visual in at its top
- PART `cult-ui-hero-heatmap-fallback` - Under a canvas: the back colour and the plain image, hidden once drawn
- PART `cult-ui-hero-heatmap-image` - The plain image in the fallback
- PART `cult-ui-hero-heatmap-canvas` - The canvas the shader draws on
- WIRING desktop: `community--cult-ui-hero-heatmap` registers; values image, colors, back, speed, params, box
- WIRING mobile: `community--cult-ui-hero-heatmap` registers; values image, colors, back, speed, params
- WIRING canvas: `community--cult-ui-hero-heatmap` targets canvas
- RULE: A split hero: image: (required) is the picture the shader lights, a dark logo on a light or clear ground, and it must answer CORS for the shader to read it (an asset of the app's own does).
- RULE: Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: [{ name:, version:, logo: :nextjs or :ai_sdk }].
- RULE: The shader's settings (width, height, image, colors, color_back, contour, angle, noise, inner_glow, outer_glow, speed, scale) go at the root for both visuals, or in desktop_shader: / mobile_shader: for one; each visual's own defaults come first. width: and height: size only the desktop pill's box.
