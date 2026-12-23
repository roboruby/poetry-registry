# community_cult_ui_dither_image - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_dither_image (`cult_ui_dither_image`)

Class: Community::CultUiDitherImage::Component - BEM block `community-cult_ui_dither_image`.
- `alt:` (string) - default "" - The image's description; blank when it is decoration.
- `aspect_ratio:` (any) - :square, :video, :portrait, :wide, any aspect-ratio string ("4 / 3") or a number; none by default.
- `blur:` (any) - A number (pixels) or any CSS length; 0 when unset.
- `brightness:` (float) - The filter's brightness, unitless; 1 when unset.
- `contrast:` (float) - The filter's contrast, unitless; 120 when unset, which crushes the picture to dots.
- `grayscale:` (float) - 0 (colour) to 1 (greyscale); 1 when unset.
- `invert_on_dark:` (boolean) - default false - Inverts the frame in the dark scheme so the dots flip, and inverts the image back.
- `opacity:` (float) - The dot matrix's opacity, 0 to 1; 1 when unset.
- `reveal:` (any) - A hash { direction:, from:, to:, class: } that stacks a masked clean copy over the dither; class: styles the stage that holds both.
- `rounded:` (any) - default true - true is rounded-xl, false none, a string is the class to use.
- `size:` (symbol) - one of xs|sm|md|lg|xl|2xl, default "lg" - The dot cell: :xs 8px, :sm 12px, :md 16px, :lg 20px, :xl 28px or :"2xl" 40px.
- `src:` (string) - required - The image's address.
- PART `cult-ui-dither-image` - The figure: the frame (or the stage) and the caption
- PART `cult-ui-dither-image-invert` - Wraps the frame when invert_on_dark: inverts it in the dark scheme
- PART `cult-ui-dither-image-frame` - The dithered surface: the filter, a black ground and the dot matrix over the image | states: data-size=xs|sm|md|lg|xl|2xl (always - size:) | vars: --cult-ui-dither-image-gray (grayscale:); --cult-ui-dither-image-contrast (contrast:); --cult-ui-dither-image-bright (brightness:); --cult-ui-dither-image-blur (blur:); --cult-ui-dither-image-opacity (opacity:)
- PART `cult-ui-dither-image-image` - The picture inside the frame
- PART `cult-ui-dither-image-stage` - With reveal: the box that stacks the frame and the clean copy
- PART `cult-ui-dither-image-overlay` - With reveal: the clean copy, masked along the direction | states: data-direction=r|l|t|b|tl-br|tr-bl|bl-tr|br-tl|radial (with reveal:)
- PART `cult-ui-dither-image-caption` - The caption, outside the filter
- RULE: src: is required; alt: describes the picture (blank for decoration). The block is the caption, outside the filter.
- RULE: size: is the dot cell (:xs 8px, :sm 12px, :md 16px, :lg 20px by default, :xl 28px, :"2xl" 40px). Give aspect_ratio: (:square, :video, :portrait, :wide, or any ratio) so the frame has a height to fill.
- RULE: grayscale: 0 keeps colour, contrast: below 120 softens the dots, opacity: fades them, blur: and brightness: tune the filter.
- RULE: reveal: { direction:, from:, to:, class: } masks a clean copy over the dither; class: sizes and rounds the stage.
