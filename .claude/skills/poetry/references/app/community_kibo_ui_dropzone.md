# community_kibo_ui_dropzone - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_dropzone (`kibo_ui_dropzone`)

Class: Community::KiboUiDropzone::Component - BEM block `community-kibo_ui_dropzone`.
- `accept:` (any) - Accepted files: a map of MIME types to extensions ({ "image/*" => [".png"] }), a list, or "image/*,.pdf". The caption names the types.
- `disabled:` (boolean) - default false - Dims the button and takes no click, key or drop.
- `max_files:` (integer) - default 1 - The most files one choice may hold; 0 takes any number.
- `max_size:` (integer) - The largest file accepted, in bytes (10.megabytes).
- `min_size:` (integer) - The smallest file accepted, in bytes (1.kilobyte).
- `name:` (string) - The file input's name, the param a form posts (ending in [] when max_files: is not 1).
- `preview:` (boolean) - default false - Once an image is chosen, it covers the button in place of the names.
- `surface_class:` (string) - Classes for the button itself, as the original's className.
Slots: empty_state (Replaces the empty state inside the button: the original's DropzoneEmptyState children.).
- PART `kibo-ui-dropzone` - The dropzone: the button and the file input beside it; drags and drops land here
- PART `kibo-ui-dropzone-surface` - The outline Button the whole dropzone is | states: data-dragging (set while files are dragged over the dropzone (the ring))
- PART `kibo-ui-dropzone-input` - The hidden native file input that holds the shown files for a form
- PART `kibo-ui-dropzone-empty` - The empty state: icon, title, prompt and caption, or with_empty_state
- PART `kibo-ui-dropzone-content` - The chosen files' state: icon, their names and the replace prompt
- PART `kibo-ui-dropzone-names` - The chosen files' names, three at most and how many more
- PART `kibo-ui-dropzone-preview` - With preview:, the box the first chosen image covers the button from
- PART `kibo-ui-dropzone-badge` - The muted square holding the upload icon
- PART `kibo-ui-dropzone-title` - The empty state's title: Upload a file, or Upload files
- PART `kibo-ui-dropzone-prompt` - Drag and drop or click to upload
- PART `kibo-ui-dropzone-caption` - The accepted types and sizes, when there are limits
- PART `kibo-ui-dropzone-replace` - Drag and drop or click to replace, under the names
- PART `kibo-ui-dropzone-template` - With preview:, the image the controller copies into the preview box
- PART `kibo-ui-dropzone-image` - With preview:, the chosen image, covering the button
- WIRING root: `community--kibo-ui-dropzone` registers; values accept, max_files, min_size (if min_size), max_size (if max_size), messages, more, preview (if preview); actions enter on dragenter, over on dragover, leave on dragleave, drop on drop
- WIRING surface: `community--kibo-ui-dropzone` actions open on click; targets surface
- WIRING input: `community--kibo-ui-dropzone` actions pick on change; targets input
- WIRING empty: `community--kibo-ui-dropzone` targets empty
- WIRING content: `community--kibo-ui-dropzone` targets content
- WIRING names: `community--kibo-ui-dropzone` targets names
- WIRING preview: `community--kibo-ui-dropzone` targets preview
- WIRING template: `community--kibo-ui-dropzone` targets template
- RULE: Render it inside the form that sends the files and give it name: (ending in [] when max_files: is not 1).
- RULE: accept: is the original's map of MIME types to extensions ({ "image/*" => [".png"] }), or a list of types.
- RULE: Listen for community--kibo-ui-dropzone:drop (detail { files }) and :error (detail { message }); the limits are checked in the browser only, so validate the files on the server too.
