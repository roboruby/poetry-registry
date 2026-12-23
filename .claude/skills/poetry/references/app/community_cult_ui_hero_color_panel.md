# community_cult_ui_hero_color_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hero_color_panel (`cult_ui_hero_color_panel`)

Class: Community::CultUiHeroColorPanel::Component - BEM block `community-cult_ui_hero_color_panel`.
- `cta:` (any) - default {} - The call to action over the original's: label:, href:, target: and rel: (nil drops target or rel).
- `description:` (string) - The paragraph under the heading; the original's words when blank, and with_description for markup.
- `desktop_shader:` (any) - default {} - The desktop pill's shader settings, over its defaults: width, height, colors, color_back, density, angle1, angle2, length, edges, blur, fade_in, fade_out, gradient, speed, scale, rotation.
- `mobile_shader:` (any) - default {} - The phone's visual's shader settings, over its defaults (the same keys but width and height).
- `show_badges:` (boolean) - default true - Whether the tech-stack badges show.
- `show_cta:` (boolean) - default true - Whether the call to action shows.
- `sr_title:` (string) - default "AI SDK Agents" - The page heading for assistive technology (a hidden h1).
- `subtitle:` (string) - default "Copy and Paste" - The heading's second line.
- `tech_stack:` (any) - default [{"name" => "Next.js", "version" => "v16", "logo" => "nextjs"}, {"name" => "AI SDK", "version" => "v6", "logo" => "ai_sdk"}] - The badges: name:, an optional version:, and logo: :nextjs or :ai_sdk for the original's logos.
- `title:` (string) - default "AI SDK Agents" - The heading's first line.
- PART `cult-ui-hero-color-panel` - The section: the copy above, the phone's visual behind it (isolate)
- PART `cult-ui-hero-color-panel-container` - The grid: one column, then the copy beside the pill from lg: up
- PART `cult-ui-hero-color-panel-content` - The copy's column
- PART `cult-ui-hero-color-panel-heading-wrap` - The heading's box
- PART `cult-ui-hero-color-panel-heading` - The visible heading: title:, a break, subtitle:
- PART `cult-ui-hero-color-panel-description-wrap` - The paragraph's box
- PART `cult-ui-hero-color-panel-description` - The paragraph
- PART `cult-ui-hero-color-panel-cta-wrap` - The call to action's row
- PART `cult-ui-hero-color-panel-cta` - The box round Poetry's button
- PART `cult-ui-hero-color-panel-badges-wrap` - The badges' row
- PART `cult-ui-hero-color-panel-badges` - The badges, Poetry's outline badge wearing the original's card look
- PART `cult-ui-hero-color-panel-badge-icon` - A badge's logo
- PART `cult-ui-hero-color-panel-visual` - The desktop pill's column, shown from lg: up
- PART `cult-ui-hero-color-panel-desktop` - The pill; data-drawn once the shader has drawn
- PART `cult-ui-hero-color-panel-mobile` - The phone's visual behind the hero's foot, hidden from lg: up; data-drawn once the shader has drawn
- PART `cult-ui-hero-color-panel-fade` - The page's background fading the phone's visual in at its top
- PART `cult-ui-hero-color-panel-fallback` - Under a canvas: the back colour and a soft chevron of the palette, hidden once drawn
- PART `cult-ui-hero-color-panel-panels` - The fallback's chevron, a gradient of the palette
- PART `cult-ui-hero-color-panel-canvas` - The canvas the shader draws on
- WIRING desktop: `community--cult-ui-hero-color-panel` registers; values colors, back, speed, params, box
- WIRING mobile: `community--cult-ui-hero-color-panel` registers; values colors, back, speed, params
- WIRING canvas: `community--cult-ui-hero-color-panel` targets canvas
- RULE: A split hero: copy and badges beside a pill of stacked colour panels (Paper's Color Panels shader) from lg: up, and a band of panels behind the hero's foot below it.
- RULE: Words: sr_title:, title:, subtitle:, description: (or a with_description block for markup); show_cta: and cta: { label:, href:, target:, rel: } over the original's; show_badges: and tech_stack: [{ name:, version:, logo: :nextjs or :ai_sdk }].
- RULE: The shader's settings (width, height, colors, color_back, density, angle1, angle2, length, edges, blur, fade_in, fade_out, gradient, speed, scale, rotation) go in desktop_shader: or mobile_shader:, over that visual's defaults. width: and height: size only the desktop pill's box.
