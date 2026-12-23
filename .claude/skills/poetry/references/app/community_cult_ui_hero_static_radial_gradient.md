# community_cult_ui_hero_static_radial_gradient - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hero_static_radial_gradient (`cult_ui_hero_static_radial_gradient`)

Class: Community::CultUiHeroStaticRadialGradient::Component - BEM block `community-cult_ui_hero_static_radial_gradient`.
- `cta:` (any) - default {} - The call to action over the original's: label:, href:, target: and rel: (nil drops target or rel).
- `description:` (string) - The paragraph under the heading; the original's words when blank, and with_description for markup.
- `desktop_shader:` (any) - default {} - The desktop pill's shader settings, over its defaults: width, height, colors, color_back, radius, focal_distance, focal_angle, falloff, mixing, distortion, distortion_shift, distortion_freq, grain_mixer, grain_overlay.
- `mobile_shader:` (any) - default {} - The phone's visual's shader settings, over its defaults (the same keys but width and height).
- `show_badges:` (boolean) - default true - Whether the tech-stack badges show.
- `show_cta:` (boolean) - default true - Whether the call to action shows.
- `sr_title:` (string) - default "AI SDK Agents" - The page heading for assistive technology (a hidden h1).
- `subtitle:` (string) - default "Copy and Paste" - The heading's second line.
- `tech_stack:` (any) - default [{"name" => "Next.js", "version" => "v16", "logo" => "nextjs"}, {"name" => "AI SDK", "version" => "v6", "logo" => "ai_sdk"}] - The badges: name:, an optional version:, and logo: :nextjs or :ai_sdk for the original's logos.
- `title:` (string) - default "AI SDK Agents" - The heading's first line.
- PART `cult-ui-hero-static-radial-gradient` - The section: the copy above, the phone's visual behind it (isolate)
- PART `cult-ui-hero-static-radial-gradient-container` - The grid: one column, then the copy beside the pill from lg: up
- PART `cult-ui-hero-static-radial-gradient-content` - The copy's column
- PART `cult-ui-hero-static-radial-gradient-heading-wrap` - The heading's box
- PART `cult-ui-hero-static-radial-gradient-heading` - The visible heading: title:, a break, subtitle:
- PART `cult-ui-hero-static-radial-gradient-description-wrap` - The paragraph's box
- PART `cult-ui-hero-static-radial-gradient-description` - The paragraph
- PART `cult-ui-hero-static-radial-gradient-cta-wrap` - The call to action's row
- PART `cult-ui-hero-static-radial-gradient-cta` - The box round Poetry's button
- PART `cult-ui-hero-static-radial-gradient-badges-wrap` - The badges' row
- PART `cult-ui-hero-static-radial-gradient-badges` - The badges, Poetry's outline badge wearing the original's card look
- PART `cult-ui-hero-static-radial-gradient-badge-icon` - A badge's logo
- PART `cult-ui-hero-static-radial-gradient-visual` - The desktop pill's column, shown from lg: up
- PART `cult-ui-hero-static-radial-gradient-desktop` - The pill; data-drawn once the shader has drawn
- PART `cult-ui-hero-static-radial-gradient-mobile` - The phone's visual behind the hero's foot, hidden from lg: up; data-drawn once the shader has drawn
- PART `cult-ui-hero-static-radial-gradient-fade` - The page's background fading the phone's visual in at its top
- PART `cult-ui-hero-static-radial-gradient-fallback` - Under a canvas: the back colour and a soft round blob of the palette, hidden once drawn
- PART `cult-ui-hero-static-radial-gradient-blob` - The fallback's blob, a radial gradient of the palette
- PART `cult-ui-hero-static-radial-gradient-canvas` - The canvas the shader draws on
- WIRING desktop: `community--cult-ui-hero-static-radial-gradient` registers; values colors, back, params, box
- WIRING mobile: `community--cult-ui-hero-static-radial-gradient` registers; values colors, back, params
- WIRING canvas: `community--cult-ui-hero-static-radial-gradient` targets canvas
- RULE: A split hero: copy and badges beside a pill holding a round gradient blob on grain (Paper's Static Radial Gradient shader) from lg: up, and a band of the same gradient behind the hero's foot below it.
- RULE: Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: [{ name:, version:, logo: :nextjs or :ai_sdk }].
- RULE: The shader's settings (width, height, colors, color_back, radius, focal_distance, focal_angle, falloff, mixing, distortion, distortion_shift, distortion_freq, grain_mixer, grain_overlay) go in desktop_shader: or mobile_shader:, over that visual's defaults. width: and height: size only the desktop pill's box.
