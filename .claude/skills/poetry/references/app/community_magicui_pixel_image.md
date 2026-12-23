# community_magicui_pixel_image - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_pixel_image (`magicui_pixel_image`)

Class: Community::MagicuiPixelImage::Component - BEM block `community-magicui_pixel_image`.
- `alt:` (string) - default "" - What the image shows, for screen readers.
- `color_reveal_delay:` (integer) - default 1300 - When the grayscale lifts, in ms.
- `custom_cols:` (integer) - default nil - Custom column count, 1 to 16.
- `custom_rows:` (integer) - default nil - Custom row count, 1 to 16.
- `grayscale_animation:` (boolean) - default true - Start grayscale and turn to color.
- `grid:` (string) - default "6x4" - Preset grid: 6x4, 8x8, 8x3, 4x6 or 3x8 (columns x rows).
- `max_animation_delay:` (integer) - default 1200 - The latest a tile starts, in ms.
- `pixel_fade_in_duration:` (integer) - default 1000 - Each tile's fade-in, in ms.
- `src:` (string) - The image URL.
- PART `magicui-pixel-image` - The square frame
- PART `magicui-pixel-image-tile` - One clipped tile holding a copy of the image
- PART `magicui-pixel-image-img` - The image inside a tile
- RULE: src: is required and is never bundled; pass a URL or an asset path.
- RULE: grid: takes a preset name; custom_rows: and custom_cols: (1 to 16 each) override it when both are valid.
