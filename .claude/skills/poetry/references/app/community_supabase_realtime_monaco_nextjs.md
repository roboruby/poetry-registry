# community_supabase_realtime_monaco_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_realtime_monaco_nextjs (`supabase_realtime_monaco_nextjs`)

Class: Community::SupabaseRealtimeMonacoNextjs::Component - BEM block `community-supabase_realtime_monaco_nextjs`.
- `expires_in:` (any) - How long the grant lasts (10.minutes); yrby's default is a month.
- `field:` (string) - The record's collaborative document, as has_collaborative_document names it (:body).
- `height:` (any) - default 550 - The editor's height: pixels as a number, or a CSS length.
- `label:` (string) - The editor's accessible name; "Code editor" when blank.
- `language:` (string) - default "plaintext" - The editor's language id (plaintext, sql, ruby, javascript, ...).
- `name:` (string) - A form field name: the editor writes its text to a hidden input of that name.
- `record:` (any) - The record whose document this is; its model declares has_collaborative_document.
- `refresh:` (string) - A same-origin URL answering { grant: } for this document, fetched when a grant is rejected.
- `theme:` (symbol) - one of auto|light|dark, default "auto" - auto follows the page's scheme; light and dark keep the editor so.
- `user:` (any) - default {} - This person's caret: { name:, color: }, the colour as hsl(h, s%, l%); random when blank.
- `value:` (string) - default "" - The text of a local editor, with no document.
- PART `supabase-realtime-monaco-nextjs` - The root, at the given height | states: data-language, data-collaborative
- PART `supabase-realtime-monaco-nextjs-shell` - The server's text with its line numbers, until the editor is up
- PART `supabase-realtime-monaco-nextjs-gutter` - The shell's line numbers
- PART `supabase-realtime-monaco-nextjs-code` - The shell's text
- RULE: record: and field: grant write access to the record's document: render it only on pages where the user may edit the record.
- RULE: Seed a new document from Ruby (record.collaborative_document(:body).edit { |doc| doc.get_text("monaco").push(text) }), never from the browser: two clients seeding one empty document double its text.
- RULE: Without record: and field:, or without yrby in the host, it is a local editor of value:; name: makes it a form field.
