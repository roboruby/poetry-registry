# community_astryx_component_file_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_file_input (`astryx_component_file_input`)

Class: Community::AstryxComponentFileInput::Component - BEM block `community-astryx_component_file_input`.
- `accept:` (string) - The accepted types in the native accept grammar: ".pdf,.docx", "image/*", "image/png".
- `description:` (string) - Help text under the label, above the box.
- `disabled:` (boolean) - default false - Dims the box, which keeps its tab stop (aria-disabled), opens nothing and posts nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the box on hover and focus, and its description.
- `id:` (string) - required - The native file input's DOM id: the label's for, and the start of every other id the field renders.
- `label:` (string) - required - The field's label, always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:); any status it writes wins over a rejection.
- `loading:` (boolean) - default false - Shows a spinner, sets aria-busy, and holds picking and dropping.
- `max_files:` (integer) - With multiple:, the most files: the ones past it are left out with an error.
- `max_size:` (integer) - The largest file, in bytes: a larger one is left out with an error.
- `mode:` (symbol) - one of input|dropzone, default "input" - input, a box the height of a text input; dropzone, a taller dashed area that takes dragged files.
- `multiple:` (boolean) - default false - Whether several files can be chosen; the names show joined by ", ".
- `name:` (string) - The form param the files post under; multiple: adds [] when it is not there.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `placeholder:` (string) - What the box says with no file chosen ("Choose file", "Choose files" with multiple:). A host's script can change it in the browser by writing the root's placeholder value.
- `required:` (boolean) - default false - Shows the Required mark and describes the box's button as required.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the box's edge and the status message's tint.
- `status_message:` (string) - The status's message.
- `status_variant:` (symbol) - one of attached|detached|tooltip - attached tucks the message under the box with a glyph in it (the input mode's default); detached floats it below (the dropzone's default); tooltip shows only the glyph, a button.
- `width:` (any) - The whole field's width: a number of pixels, or a number with px, rem, em, %, ch or vw; it never outgrows its container.
- PART `astryx-component-file-input` - The control: the box, the hidden required and disabled words, and the width's style | states: data-mode=input|dropzone (always); data-status=error|warning|success (set when status: is); data-disabled (set when disabled: is); data-loading (set when loading: is); data-has-files (files are chosen (the controller sets it)); data-rejected (the last choice left files out (the controller sets it)); data-dragging (files are dragged over a dropzone (the controller sets it))
- PART `astryx-component-file-input-box` - The bordered box; a press anywhere on it opens the picker
- PART `astryx-component-file-input-trigger` - The visually hidden button: the tab stop, named by the label and the names
- PART `astryx-component-file-input-input` - The native file input, hidden from assistive technology; it holds and posts the files
- PART `astryx-component-file-input-glyph` - The upload glyph, 16px in the box, 20px in a dropzone
- PART `astryx-component-file-input-prompt` - The placeholder, shown while no file is chosen; the controller rewrites it when the root's placeholder value changes
- PART `astryx-component-file-input-hint` - A dropzone's "Drop files here", shown while files are dragged over it
- PART `astryx-component-file-input-names` - The chosen names, joined by ", "
- PART `astryx-component-file-input-spinner` - With loading: the spinner
- PART `astryx-component-file-input-status` - The status glyph (a button with the tooltip variant)
- PART `astryx-component-file-input-glyph-template` - With live_status: the status glyph of one status, which the field's controller stamps in the glyph's place | states: data-status=error|warning|success (always - the status it holds); data-plain (the tooltip variant's glyph for a status with no message)
- PART `astryx-component-file-input-rejection-glyph` - The error glyph a rejection shows in the status glyph's place
- PART `astryx-component-file-input-clear` - The clear button's wrapper, shown while files are chosen
- PART `astryx-component-file-input-rejection` - The status a rejection shows: the field's status box, hidden until then
- PART `astryx-component-file-input-required` - The hidden "Required" the button is described by
- PART `astryx-component-file-input-reason` - The disabled message's hidden copy, named by the button's aria-describedby
- PART `astryx-component-file-input-width` - The width's <style> block, scoped to the field
- WIRING root: `community--astryx-component-file-input` registers; values rules, messages, live, placeholder; actions morphed on turbo:morph-element | `community--astryx-component-field` targets edge (if live_status)
- WIRING status: `community--astryx-component-field` targets glyph (if live_status)
- WIRING glyph_template: `community--astryx-component-field` targets glyphTemplate
- WIRING box: `community--astryx-component-file-input` actions press on click, dragEnter on dragenter (if dropzone?), dragOver on dragover (if dropzone?), dragLeave on dragleave (if dropzone?), drop on drop (if dropzone?); targets box
- WIRING trigger: `community--astryx-component-file-input` actions open on click; targets trigger
- WIRING input: `community--astryx-component-file-input` actions picked on change, guard on click; targets input
- WIRING prompt: `community--astryx-component-file-input` targets prompt
- WIRING names: `community--astryx-component-file-input` targets names
- WIRING clear: `community--astryx-component-file-input` actions hold on mousedown, clear on click
- RULE: name: posts the chosen files from the native input; with multiple: true it posts name[] (wrap it in a multipart form).
- RULE: Listen for community--astryx-component-file-input:change (detail { files, names }) to upload on choice; it fires on clear too.
- RULE: max_size: is in bytes; max_files: counts only with multiple: true. A rejection shows as the field's error unless status: is set.
- RULE: A dropzone's status floats detached under it by default; pass status_variant: :attached only for the input mode's box.
