# community_astryx_component_lightbox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_lightbox (`astryx_component_lightbox`)

Class: Community::AstryxComponentLightbox::Component - BEM block `community-astryx_component_lightbox`.
- `auto_play:` (boolean) - default false - Plays a video as it is shown.
- `caption_less_label:` (string) - The link that closes it ("less").
- `caption_more_label:` (string) - The link that opens a long caption ("more").
- `close_label:` (string) - Close's name ("Close").
- `image_position_label:` (string) - Heard on moving to an item with no alt, with %{index} and %{total} ("Image %{index} of %{total}").
- `index:` (integer) - default 0 - The item shown first, from 0; a gallery opens there.
- `media:` (any) - required - One item or a list: hashes with src: and alt:, and caption: and type: (:image or :video).
- `media_position_label:` (string) - Heard on moving to an item, with %{alt}, %{index} and %{total} ("%{alt}, %{index} of %{total}").
- `media_viewer_label:` (string) - The viewer's name for an item with no alt ("Media viewer").
- `next_label:` (string) - Next's name ("Next").
- `open:` (boolean) - default false - Opens the viewer as the page loads.
- `previous_label:` (string) - Previous's name ("Previous").
- `zoom:` (boolean) - default false - Lets an image zoom: a double-click, Enter or Space on the photo, + and -, and a trackpad pinch.
- `zoom_label:` (string) - The photo's name as the zoom button ("Zoom").
- `zoomed_in_label:` (string) - What a screen reader hears on zooming in ("Zoomed in, use arrow keys to pan").
- `zoomed_out_label:` (string) - What a screen reader hears on zooming out ("Zoomed out").
- PART `astryx-component-lightbox` - The wrapper, display: contents, round the triggers and the viewer; the controller rides here | states: data-zoomed (the photo is zoomed (the controller sets it))
- PART `astryx-component-lightbox-dialog` - The native modal <dialog>, the whole viewport, named by the current item's alt
- PART `astryx-component-lightbox-viewer` - The dark surface inside the dialog that lays out the stage and the controls
- PART `astryx-component-lightbox-chrome` - A layer of controls over the stage that lets clicks through
- PART `astryx-component-lightbox-close` - The wrapper that places the Close button | states: data-backing (with zoom: the round dark backing the button sits on)
- PART `astryx-component-lightbox-previous` - The wrapper that places Previous, in a gallery; its button is aria-disabled on the first item | states: data-backing (with zoom: the round dark backing the button sits on)
- PART `astryx-component-lightbox-next` - The wrapper that places Next, in a gallery; its button is aria-disabled on the last item | states: data-backing (with zoom: the round dark backing the button sits on)
- PART `astryx-component-lightbox-counter` - The position in a gallery ("2 / 4") | states: data-backing (with zoom: the round dark backing behind the words)
- PART `astryx-component-lightbox-stage` - The area the items show in
- PART `astryx-component-lightbox-viewport` - The clipped box that takes the double-click, the drag and the swipe | states: data-over-photo (a mouse or a pen hovers over the photo (the controller sets it)); data-dragging (a drag pans the zoomed photo (the controller sets it))
- PART `astryx-component-lightbox-track` - The two rows every page shares: the photo's and the caption band's
- PART `astryx-component-lightbox-page` - One item and its caption; only the current one shows | states: data-current (the item shown)
- PART `astryx-component-lightbox-media` - The box the item is fitted and centred in; with zoom, the image's zoom button
- PART `astryx-component-lightbox-image` - An image item
- PART `astryx-component-lightbox-video` - A video item, with the browser's controls
- PART `astryx-component-lightbox-band` - The dark caption band, two lines tall, under every page's item | states: data-bare (this item has no caption, so the band shows no backing)
- PART `astryx-component-lightbox-caption` - The caption, clamped in the band or open over the photo | states: data-open (the whole caption is open over the photo (the controller sets it)); data-clamped (two lines cut the caption short, so the toggle shows (the controller sets it)); data-scrolling (the open caption scrolls (the controller sets it))
- PART `astryx-component-lightbox-caption-text` - The caption's words: the dialog's description
- PART `astryx-component-lightbox-place` - The toggle's room at the end of the caption's last line, hidden from assistive technology
- PART `astryx-component-lightbox-toggle` - The more and less link
- PART `astryx-component-lightbox-status` - The polite live region inside the dialog
- WIRING root: `community--astryx-component-lightbox` registers; values open, index, zoom, auto_play, messages; actions trigger on click, resized on resize@window, morphed on turbo:morph-element
- WIRING dialog: `community--astryx-component-lightbox` actions cancel on cancel, closed on close, press on pointerdown, dismiss on click, keydown on keydown; targets dialog
- WIRING viewport: `community--astryx-component-lightbox` actions zoomAt on dblclick, dragStart on pointerdown, dragMove on pointermove, dragEnd on pointerup/pointercancel; targets viewport
- WIRING page: `community--astryx-component-lightbox` targets page
- WIRING media: `community--astryx-component-lightbox` actions zoomKey on keydown
- WIRING close: `community--astryx-component-lightbox` actions close on click; targets close
- WIRING previous: `community--astryx-component-lightbox` actions previous on click; targets previous
- WIRING next: `community--astryx-component-lightbox` actions next on click; targets next
- WIRING counter: `community--astryx-component-lightbox` targets counter
- WIRING toggle: `community--astryx-component-lightbox` actions toggleCaption on click
- WIRING status: `community--astryx-component-lightbox` targets status
- RULE: media: is one hash or a list of hashes with src: and alt: (required), caption: and type: (:image, the default, or :video).
- RULE: Put each trigger in the block and give it **lightbox.trigger_attributes(index); use a <button> (poetry_button or tag.button).
- RULE: index: is the item it opens at; open: true opens it when the page loads. A script writes the root's open and index values.
- RULE: Listen for community--astryx-component-lightbox:open-change ({ open }) and :index-change ({ index }).
