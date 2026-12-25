# community_supabase_dropzone_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_dropzone_nextjs (`supabase_dropzone_nextjs`)

Class: Community::SupabaseDropzoneNextjs::Component - BEM block `community-supabase_dropzone_nextjs`.
- `allowed_mime_types:` (any) - default [] - Accepted MIME types (image/png, image/*); all by default.
- `max_file_size:` (integer) - The largest file accepted, in bytes (10.megabytes); none by default.
- `max_files:` (integer) - default 1 - The most files one upload takes.
- `name:` (string) - default "files[]" - The files' param name (a name ending in [] for several).
- `upload_url:` (string) - Where the form posts the chosen files (a host route).
- `uploaded:` (integer) - default 0 - How many files the host just stored; above zero, the success state shows.
- PART `supabase-dropzone-nextjs` - The upload card: the dropzone form, or the success line
- PART `supabase-dropzone-nextjs-actions` - The Upload files row, shown once a file is chosen and while no refused file is listed
- PART `supabase-dropzone-nextjs-success` - The success line after the host stored the files
- RULE: upload_url: is a host route that takes the files as params[name] (multipart) and stores them; the component never talks to Supabase.
- RULE: After storing the files, redirect back and pass uploaded: (the count) to show the success state.
- RULE: Size, type and count limits are advisory in the browser: validate the files on the server too.
