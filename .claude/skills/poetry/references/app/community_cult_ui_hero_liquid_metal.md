# community_cult_ui_hero_liquid_metal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hero_liquid_metal (`cult_ui_hero_liquid_metal`)

Class: Community::CultUiHeroLiquidMetal::Component - BEM block `community-cult_ui_hero_liquid_metal`.
- `angle:` (float) - The stripes' direction, in degrees (0).
- `color_back:` (string) - The colour round the image's shapes, a CSS colour (clear).
- `color_tint:` (string) - The colour the chrome is burnt with, a CSS colour (#2c5d72).
- `contour:` (float) - How strongly the stripes follow the shapes' edges, 0 to 1 (0.4).
- `cta:` (any) - default {} - The call to action over the original's: label:, href:, target: and rel: (nil drops target or rel).
- `description:` (string) - The paragraph under the heading; the original's words when blank, and with_description for markup.
- `desktop_shader:` (any) - default {} - The desktop column's settings, over the root's.
- `distortion:` (float) - How much noise bends the stripes, 0 to 1 (0.4).
- `height:` (integer) - The height of the desktop shader's box in pixels (720), centred on the column.
- `image:` (string) - required - The picture the shader turns to metal: its opaque shapes on a clear ground. It must answer CORS for the shader to read it, and shows plain until then.
- `mobile_shader:` (any) - default {} - The phone's visual's settings, over the root's.
- `repetition:` (float) - How many stripes cross the shapes (6).
- `scale:` (float) - The image's size in its box: 0.6 on the desktop column, 0.68 on the phone.
- `shift_blue:` (float) - How far the blue fringe shifts from the stripes, -1 to 1 (-1).
- `shift_red:` (float) - How far the red fringe shifts from the stripes, -1 to 1 (1).
- `show_badges:` (boolean) - default true - Whether the tech-stack badges show (from the desktop breakpoint up).
- `show_cta:` (boolean) - default true - Whether the call to action shows.
- `softness:` (float) - How soft the stripes' edges are, 0 to 1 (0.8).
- `speed:` (float) - How fast the stripes flow (1); 0 holds them.
- `sr_title:` (string) - default "AI SDK Agents" - The page heading for assistive technology (a hidden h1).
- `subtitle:` (string) - default "Copy and Paste" - The heading's second line.
- `tech_stack:` (any) - default [{"name" => "Next.js", "version" => "v16", "logo" => "nextjs"}, {"name" => "AI SDK", "version" => "v6", "logo" => "ai_sdk"}] - The badges: name:, an optional version:, and logo: :nextjs or :ai_sdk for the original's logos.
- `title:` (string) - default "AI SDK Agents" - The heading's first line.
- `width:` (integer) - The width of the desktop shader's box in pixels (1280), never more than the column.
- PART `cult-ui-hero-liquid-metal` - The section: the copy above, the phone's visual behind it (isolate)
- PART `cult-ui-hero-liquid-metal-container` - The grid: one column, then the copy beside the visual from lg: up
- PART `cult-ui-hero-liquid-metal-content` - The copy's column
- PART `cult-ui-hero-liquid-metal-heading-wrap` - The heading's box
- PART `cult-ui-hero-liquid-metal-heading` - The visible heading: title:, a break, subtitle:
- PART `cult-ui-hero-liquid-metal-description-wrap` - The paragraph's box
- PART `cult-ui-hero-liquid-metal-description` - The paragraph
- PART `cult-ui-hero-liquid-metal-cta-wrap` - The call to action's row
- PART `cult-ui-hero-liquid-metal-cta` - The box round Poetry's button
- PART `cult-ui-hero-liquid-metal-badges-wrap` - The badges' row, shown from lg: up
- PART `cult-ui-hero-liquid-metal-badges` - The badges, Poetry's outline badge wearing the original's card look
- PART `cult-ui-hero-liquid-metal-badge-icon` - A badge's logo
- PART `cult-ui-hero-liquid-metal-visual` - The desktop visual's column, shown from lg: up
- PART `cult-ui-hero-liquid-metal-desktop` - The desktop visual, rounded full; data-drawn once the shader has drawn
- PART `cult-ui-hero-liquid-metal-mobile` - The phone's visual behind the hero's foot, hidden from lg: up; data-drawn once the shader has drawn
- PART `cult-ui-hero-liquid-metal-fade` - The page's background fading the phone's visual in at its top
- PART `cult-ui-hero-liquid-metal-fallback` - Under a canvas: the back colour and the plain image, hidden once drawn
- PART `cult-ui-hero-liquid-metal-image` - The plain image in the fallback
- PART `cult-ui-hero-liquid-metal-canvas` - The canvas the shader draws on
- WIRING desktop: `community--cult-ui-hero-liquid-metal` registers; values image, tint, back, speed, params, box
- WIRING mobile: `community--cult-ui-hero-liquid-metal` registers; values image, tint, back, speed, params
- WIRING canvas: `community--cult-ui-hero-liquid-metal` targets canvas
- RULE: A split hero: image: (required) is the picture the shader turns to metal, a logo whose shapes stand on a clear ground (the shader reads the image's transparency), and it must answer CORS for the shader to read it (an asset of the app's own does).
- RULE: Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: [{ name:, version:, logo: :nextjs or :ai_sdk }].
- RULE: The shader's settings (width, height, image, color_back, color_tint, repetition, softness, shift_red, shift_blue, distortion, contour, angle, speed, scale) go at the root for both visuals, or in desktop_shader: / mobile_shader: for one; each visual's own defaults come first. width: and height: size only the desktop column's box.
