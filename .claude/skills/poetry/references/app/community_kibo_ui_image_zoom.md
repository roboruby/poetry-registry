# community_kibo_ui_image_zoom - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_image_zoom (`kibo_ui_image_zoom`)

Class: Community::KiboUiImageZoom::Component - BEM block `community-kibo_ui_image_zoom`.
Content block REQUIRED (the image: an img with its alt, such as image_tag(url, alt: ...)) - a blockless call raises.
- `backdrop_class:` (string) - Classes for the backdrop behind the zoomed image, such as bg-black/80; they replace the default colour or blur where they conflict.
- `zoom_margin:` (integer) - default 0 - The pixels kept clear round the zoomed image at the window's edges.
- `zoom_src:` (string) - A larger file shown once zoomed; the zoomed image then fills the window, less the margin.
- `zoomed:` (boolean) - default false - Opens zoomed: the controller zooms the image as it connects, with no flight.
- PART `kibo-ui-image-zoom` - The root round the image, the zoom button and the dialog | states: data-found (set by the controller once the image has loaded and can zoom); data-zoomed (set from the start of a zoom until the image is back in its place)
- PART `kibo-ui-image-zoom-content` - Holds the host's image; invisible while it is zoomed
- PART `kibo-ui-image-zoom-ghost` - Laid over the image by the controller; holds the zoom button
- PART `kibo-ui-image-zoom-button` - The zoom button, out of sight until it has focus
- PART `kibo-ui-image-zoom-dialog` - The modal dialog the zoomed image shows in
- PART `kibo-ui-image-zoom-overlay` - The backdrop behind the zoomed image | states: data-state=visible|hidden (visible while zooming or zoomed, hidden on the way back)
- PART `kibo-ui-image-zoom-stage` - The full-window layer over the backdrop; a click on it zooms out
- PART `kibo-ui-image-zoom-image` - The zoomed copy of the image, placed and scaled by the controller
- PART `kibo-ui-image-zoom-close` - The unzoom button at the window's top right
- WIRING root: `community--kibo-ui-image-zoom` registers; values zoomed (if zoomed), zoom_margin (if), zoom_src (if), zoom_label
- WIRING content: `community--kibo-ui-image-zoom` actions zoomImage on click; targets content
- WIRING ghost: `community--kibo-ui-image-zoom` targets ghost
- WIRING button: `community--kibo-ui-image-zoom` actions zoom on click; targets button
- WIRING dialog: `community--kibo-ui-image-zoom` actions dismiss on click, cancel on cancel, closed on close; targets dialog
- WIRING overlay: `community--kibo-ui-image-zoom` targets overlay
- WIRING image: `community--kibo-ui-image-zoom` actions settled on transitionend; targets image
- RULE: The block is the image: an img (image_tag) with its alt; the controller zooms the first img inside.
- RULE: The zoomed image is never larger than the picture's own size; pass zoom_src: for a larger file, which then fills the window less zoom_margin:.
- RULE: Listen for community--kibo-ui-image-zoom:change (detail { zoomed }) to act on a person's zoom; zoomed: true opens it zoomed when the controller connects.
- RULE: backdrop_class: replaces the backdrop's colour or blur, such as bg-black/80.
