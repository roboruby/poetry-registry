# community_manifest_contact_form - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_contact_form (`manifest_contact_form`)

Class: Community::ManifestContactForm::Component - BEM block `community-manifest_contact_form`.
- `initial_values:` (any) - default {} - Pre-filled values: first_name, last_name, country_id, phone_number, email, message.
- `loading:` (boolean) - default false - Disables the submit button and shows Sending...
- `show_title:` (boolean) - default true - Whether the title and subtitle render.
- `submit_label:` (string) - default "Submit" - The submit button's text.
- `subtitle:` (string) - Muted copy under the title.
- `title:` (string) - The heading at the top of the card.
- `url:` (string) - Where the form posts (multipart, params under contact[...]).
- PART `manifest-contact-form` - The card around the heading and the form
- PART `manifest-contact-form-header` - The title and subtitle
- PART `manifest-contact-form-phone` - The country-code picker beside the phone number
- PART `manifest-contact-form-actions` - The attach button or file chip, and the submit button
- PART `manifest-contact-form-chip` - The chosen file's name with its remove button
- WIRING root: `community--manifest-contact-form` registers
- WIRING file: `community--manifest-contact-form` actions changed on change; targets file
- WIRING attach: `community--manifest-contact-form` actions pick on click; targets attach
- WIRING chip: `community--manifest-contact-form` targets chip
- WIRING chip_name: `community--manifest-contact-form` targets name
- WIRING remove: `community--manifest-contact-form` actions remove on click
- RULE: url: is where the form posts; params arrive under contact[...] with country_id as a COUNTRIES id ('us', 'fr').
- RULE: initial_values: pre-fills fields by key: first_name, last_name, country_id, phone_number, email, message.
- RULE: Pass loading: true while a submission is in flight; show_title: false hides the heading.
