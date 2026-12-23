# community_kibo_ui_image_crop - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_image_crop (`kibo_ui_image_crop`)

Class: Community::KiboUiImageCrop::Component - BEM block `community-kibo_ui_image_crop`.
- `alt:` (string) - The image's alternative text; "Image to crop" when blank.
- `aspect:` (float) - The box's width over its height (1 for a square, 16.0 / 9 for wide); free when blank.
- `circular:` (boolean) - default false - Shows the box and the dimmed outside as a circle (an oval when aspect: is not 1). The PNG stays a rectangle.
- `content_class:` (string) - Classes for the crop surface, such as its widest size (max-w-md).
- `controls:` (boolean) - default true - Renders Apply and Reset (and with picker:, the button back to the field) as ghost icon buttons; false leaves the row to the block's buttons.
- `keep_selection:` (boolean) - default false - A drag outside the box does not draw a new one.
- `max_height:` (integer) - The box's largest height, in pixels of the image as shown.
- `max_image_size:` (integer) - default 5242880 - The PNG's largest size in bytes; a larger one is drawn smaller until it fits.
- `max_width:` (integer) - The box's largest width, in pixels of the image as shown.
- `min_height:` (integer) - The box's smallest height, in pixels of the image as shown.
- `min_width:` (integer) - The box's smallest width, in pixels of the image as shown.
- `name:` (string) - The form parameter a hidden input submits the cropped PNG as, a data URL.
- `picker:` (boolean) - default false - Renders a file field while there is no image, the cropped result after Apply, and a button that goes back to the field.
- `src:` (string) - The image's URL: the host's own file, or an Active Storage URL. An image from another address must answer with CORS headers for Apply to read it.
- PART `kibo-ui-image-crop` - The column holding the file field, the crop surface or the result, and the buttons | states: data-state (empty (no image), cropping, or cropped (the result shown, with picker:)); data-circular (set when circular:); data-fixed-aspect (set when aspect: (the edge handles are hidden)); data-invisible (set while there is no box to show (before the image loads, or a press outside the box that drew nothing)); data-drawing (set while a new box is being drawn (the handles are hidden)); data-dragging (set while the box is being moved or resized) | vars: --kibo-ui-image-crop-x (the box's distance from the image's left edge, in percent); --kibo-ui-image-crop-y (the box's distance from the image's top edge, in percent); --kibo-ui-image-crop-width (the box's width, in percent of the image's); --kibo-ui-image-crop-height (the box's height, in percent of the image's)
- PART `kibo-ui-image-crop-picker` - The file field, while there is no image (picker:)
- PART `kibo-ui-image-crop-content` - The crop surface: the image, the dimmed outside and the box
- PART `kibo-ui-image-crop-media` - The image's frame, where a press outside the box draws a new one
- PART `kibo-ui-image-crop-image` - The image being cropped
- PART `kibo-ui-image-crop-shade` - The dimmed outside: a shadow round a hole the box's shape
- PART `kibo-ui-image-crop-selection` - The box: moved by a drag or the arrow keys
- PART `kibo-ui-image-crop-bar` - An edge's invisible grip, which a drag resizes along one axis
- PART `kibo-ui-image-crop-handle` - A corner or edge handle: a drag or the arrow keys resize the box from it
- PART `kibo-ui-image-crop-result` - The cropped PNG, after Apply (picker:)
- PART `kibo-ui-image-crop-actions` - The row of buttons under the surface
- PART `kibo-ui-image-crop-apply` - The ghost icon button that crops
- PART `kibo-ui-image-crop-reset` - The ghost icon button that puts the first box back
- PART `kibo-ui-image-crop-clear` - The ghost icon button that goes back to the file field (picker:)
- PART `kibo-ui-image-crop-input` - The hidden input that carries the cropped PNG for a form, with name:
- WIRING root: `community--kibo-ui-image-crop` registers; values aspect (if aspect), circular (if circular), min_width (if min_width), min_height (if min_height), max_width (if max_width), max_height (if max_height), keep_selection (if keep_selection), max_image_size, picker (if picker), alt, result_alt; actions command on command
- WIRING content: `community--kibo-ui-image-crop` targets content
- WIRING media: `community--kibo-ui-image-crop` actions draw on pointerdown; targets media
- WIRING image: `community--kibo-ui-image-crop` targets image
- WIRING selection: `community--kibo-ui-image-crop` actions press on pointerdown, nudge on keydown; targets selection
- WIRING handle: `community--kibo-ui-image-crop` actions nudgeHandle on keydown
- WIRING apply: `community--kibo-ui-image-crop` actions apply on click
- WIRING reset: `community--kibo-ui-image-crop` actions reset on click
- WIRING clear: `community--kibo-ui-image-crop` actions clear on click
- WIRING picker: `community--kibo-ui-image-crop` actions choose on change; targets picker
- WIRING result: `community--kibo-ui-image-crop` targets result
- WIRING input: `community--kibo-ui-image-crop` targets input
- RULE: src: is the image's URL; an image from another address must answer with CORS headers, or Apply cannot read it.
- RULE: picker: true renders a file field while there is no image and the cropped result after Apply.
- RULE: Listen for community--kibo-ui-image-crop:crop (detail { dataUrl }, a PNG) to act on Apply; give it name: inside a form and a hidden input submits the data URL.
- RULE: Buttons of the page's own command it by its id: command: "--apply", "--reset" or "--clear" with commandfor: the cropper's id.
