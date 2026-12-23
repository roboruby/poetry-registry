# community_cult_ui_hero_dithering - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hero_dithering (`cult_ui_hero_dithering`)

Class: Community::CultUiHeroDithering::Component - BEM block `community-cult_ui_hero_dithering`.
- `cta:` (any) - default {} - The call to action over the original's: label:, href:, target: and rel: (nil drops target or rel).
- `description:` (string) - The paragraph under the heading; the original's words when blank, and with_description for markup.
- `desktop_shader:` (any) - default {} - The desktop pill's settings over its defaults: width: and height: (the box, 1280 by 720), color_back:, color_front:, shape:, type:, size:, speed:, scale:.
- `mobile_shader:` (any) - default {} - The phone's visual's settings over its defaults.
- `show_badges:` (boolean) - default true - Whether the tech-stack badges show.
- `show_cta:` (boolean) - default true - Whether the call to action shows.
- `sr_title:` (string) - default "AI SDK Agents" - The page heading for assistive technology (a hidden h1).
- `subtitle:` (string) - default "Copy and Paste" - The heading's second line.
- `tech_stack:` (any) - default [{"name" => "Next.js", "version" => "v16", "logo" => "nextjs"}, {"name" => "AI SDK", "version" => "v6", "logo" => "ai_sdk"}] - The badges: name:, an optional version:, and logo: :nextjs or :ai_sdk for the original's logos.
- `title:` (string) - The heading's first line; the original's AI SDK Agents in the square pixel face when blank.
- PART `cult-ui-hero-dithering` - The section: the copy above, the phone's visual behind it (isolate)
- PART `cult-ui-hero-dithering-container` - The grid: one column, then the copy beside the pill from lg: up
- PART `cult-ui-hero-dithering-content` - The copy's column
- PART `cult-ui-hero-dithering-heading-wrap` - The heading's box
- PART `cult-ui-hero-dithering-heading` - The visible heading in the circle pixel face: title:, a break, subtitle:
- PART `cult-ui-hero-dithering-title` - The default title in the square pixel face
- PART `cult-ui-hero-dithering-description-wrap` - The paragraph's box
- PART `cult-ui-hero-dithering-description` - The paragraph
- PART `cult-ui-hero-dithering-cta-wrap` - The call to action's row
- PART `cult-ui-hero-dithering-cta` - The box round Poetry's button, which wears the square pixel face
- PART `cult-ui-hero-dithering-badges-wrap` - The badges' row
- PART `cult-ui-hero-dithering-badges` - The badges, Poetry's outline badge wearing the original's card look
- PART `cult-ui-hero-dithering-badge-icon` - A badge's logo
- PART `cult-ui-hero-dithering-visual` - The desktop pill's column, shown from lg: up
- PART `cult-ui-hero-dithering-desktop` - The pill; data-drawn once the shader has drawn
- PART `cult-ui-hero-dithering-mobile` - The phone's visual behind the hero's foot, hidden from lg: up; data-drawn once the shader has drawn
- PART `cult-ui-hero-dithering-fade` - The page's background fading the phone's visual in at its top
- PART `cult-ui-hero-dithering-fallback` - Under a canvas: the back colour washed with the front, hidden once drawn
- PART `cult-ui-hero-dithering-canvas` - The canvas the shader draws on: the pill's box centred on it, or the phone's visual
- WIRING desktop: `community--cult-ui-hero-dithering` registers; values front, back, speed, params, box
- WIRING mobile: `community--cult-ui-hero-dithering` registers; values front, back, speed, params
- WIRING canvas: `community--cult-ui-hero-dithering` targets canvas
- RULE: A split hero with a dithered shader: the desktop pill and the phone's band behind the hero's foot.
- RULE: Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: [{ name:, version:, logo: :nextjs or :ai_sdk }].
- RULE: The shader's settings (width, height, color_back, color_front, shape, type, size, speed, scale) go in desktop_shader: or mobile_shader:, over each visual's own defaults. width: and height: size only the desktop pill's box.
- RULE: The pixel faces (font-pixel-circle, font-pixel-square) need --font-pixel-circle and --font-pixel-square in the host's theme; without them the theme's font shows.
