# community_cult_ui_halo_dropzone - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_dropzone (`cult_ui_halo_dropzone`)

Class: Community::CultUiHaloDropzone::Component - BEM block `community-cult_ui_halo_dropzone`.
- `accept:` (string) - The file input's accept list ("image/*,application/pdf,.docx"), for the picker.
- `disabled:` (boolean) - default false - Dims the zone and ignores clicks, keys and drops; the input is disabled too.
- `empty_label:` (string) - default "Drop files here or browse" - The line at rest, and the zone's name.
- `format_hint:` (string) - default "PNG, JPG, PDF up to 10MB" - The muted line under the line at rest; a blank string hides it.
- `multiple:` (boolean) - default false - Takes several files at once; else a drop keeps its first file.
- `name:` (string) - The file input's name, as the form sends it (a name ending in [] with multiple: true).
- `show_success_thumbnails:` (boolean) - default true - Shows a thumbnail per file in the success state; false when rows below show the files.
- `success_label:` (string) - default "Upload complete" - The line after a drop or a pick.
- `success_reset_ms:` (integer) - default 2400 - How long the success state shows before the zone returns to rest, in milliseconds; 0 keeps it until the next drop or pick.
- `translucent:` (boolean) - default true - A frosted surface the rim shows through; false paints it solid in the card colour.
Slots: idle_icon (The mark in the round badge at rest; Poetry's upload icon when not given.), uploads (One row of a host's upload: name:, size: in bytes, progress: from 0 to 100, done: true when finished, content_type: and image_url: for its preview, removable: false to hide the remove button; id: and data: ride onto the row.; many).
- PART `cult-ui-halo-dropzone` - The root: the input, the zone, the thumbnails' templates and the upload rows | states: data-translucent=true|false (always - translucent:); data-disabled (disabled: true); data-dragging (files are dragged over the zone (controller-written, enter and leave counted)); data-state=success|idle (after the first drop or pick (controller-written))
- PART `cult-ui-halo-dropzone-input` - The visually hidden file input, the form's value
- PART `cult-ui-halo-dropzone-zone` - The label the picker opens from; its aria-label names the files after a drop
- PART `cult-ui-halo-dropzone-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-dropzone-rim` - The rim layer, clipped to the frame's corners
- PART `cult-ui-halo-dropzone-glow` - The rim's bottom 58%: its opacity rises while the zone is lit
- PART `cult-ui-halo-dropzone-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-dropzone-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-dropzone-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-halo-dropzone-surface` - The surface holding the state at rest or the success state
- PART `cult-ui-halo-dropzone-trail` - The light along the rim, rendered unless disabled:
- PART `cult-ui-halo-dropzone-trail-band` - The band the light shows in, masked to the frame's border
- PART `cult-ui-halo-dropzone-trail-bloom` - The light's soft bloom
- PART `cult-ui-halo-dropzone-trail-bloom-fill` - The bloom's gradient
- PART `cult-ui-halo-dropzone-trail-core` - The light's brighter core
- PART `cult-ui-halo-dropzone-trail-core-fill` - The core's gradient
- PART `cult-ui-halo-dropzone-idle` - The state at rest: the mark, the line and the hint
- PART `cult-ui-halo-dropzone-idle-icon` - The round badge holding the upload mark
- PART `cult-ui-halo-dropzone-empty-label` - The line at rest
- PART `cult-ui-halo-dropzone-format-hint` - The muted line under it
- PART `cult-ui-halo-dropzone-success` - The success state: the check, the line and the thumbnails
- PART `cult-ui-halo-dropzone-success-badge` - The check and the success line
- PART `cult-ui-halo-dropzone-success-mark` - The round mark holding the check
- PART `cult-ui-halo-dropzone-success-label` - The success line
- PART `cult-ui-halo-dropzone-thumbnails` - The thumbnails' list the controller fills (show_success_thumbnails:)
- PART `cult-ui-halo-dropzone-thumbnail-template` - The <template> of one thumbnail the controller clones per file
- PART `cult-ui-halo-dropzone-thumbnail` - One thumbnail: its tile and the file's name
- PART `cult-ui-halo-dropzone-thumbnail-tile` - The 64px tile holding the preview or the glyph
- PART `cult-ui-halo-dropzone-thumbnail-caption` - The file's name under the tile
- PART `cult-ui-halo-dropzone-glyph-template` - A <template> per file kind (data-kind) the controller clones into a tile
- PART `cult-ui-halo-dropzone-thumbnail-image` - An image file's preview, from an object URL released at rest
- PART `cult-ui-halo-dropzone-glyph-well` - The wash a glyph sits on in a tile | states: data-kind=html|css|pdf|doc|sheet|txt|json|md|ppt|file (always)
- PART `cult-ui-halo-dropzone-uploads` - The list of upload rows, rendered when with_upload gives one
- PART `cult-ui-halo-dropzone-upload` - One upload row | states: data-done (done: true)
- PART `cult-ui-halo-dropzone-upload-tile` - The row's preview or glyph | states: data-kind=html|css|pdf|doc|sheet|txt|json|md|ppt|file (always)
- PART `cult-ui-halo-dropzone-upload-image` - The row's image, from image_url:
- PART `cult-ui-halo-dropzone-upload-name` - The file's name
- PART `cult-ui-halo-dropzone-upload-size` - The file's size
- WIRING root: `community--cult-ui-halo-dropzone` registers; values reset, multiple, disabled, empty_label, success_label; actions morphed on turbo:morph-element
- WIRING input: `community--cult-ui-halo-dropzone` actions pick on change; targets input
- WIRING zone: `community--cult-ui-halo-dropzone` actions enter on dragenter, leave on dragleave, over on dragover, drop on drop, key on keydown; targets zone
- WIRING thumbnails: `community--cult-ui-halo-dropzone` actions keep on turbo:before-morph-element; targets thumbnails
- WIRING thumbnail_template: `community--cult-ui-halo-dropzone` targets thumbnail
- WIRING glyph_template: `community--cult-ui-halo-dropzone` targets glyph
- WIRING upload_remove: `community--cult-ui-halo-dropzone` actions remove on click
- RULE: The dropzone is a hidden native file input with a label over it: give it name: (a name ending in [] with multiple: true), accept: and multiple: as you would file_field, inside the form that sends the files.
- RULE: Dropped and picked files land in the input, so the form posts them; community--cult-ui-halo-dropzone:files carries them (detail.files) for a script that uploads at once.
- RULE: Rows of uploads are with_upload(name:, size:, progress:, done:) from your own records; the remove button takes the row away and dispatches community--cult-ui-halo-dropzone:remove on it (cancel it to keep the row).
- RULE: show_success_thumbnails: false when rows below already show the files; success_reset_ms: 0 keeps the success state until the next drop.
