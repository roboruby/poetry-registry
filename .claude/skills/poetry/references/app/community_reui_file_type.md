# community_reui_file_type - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_file_type (`reui_file_type`)

Class: Community::ReuiFileType::Component - BEM block `community-reui_file_type`.
- `color:` (symbol) - one of neutral|yellow|amber|blue|cyan|emerald|fuchsia|green|indigo|orange|pink|purple|red|rose|sky|teal|violet|mono, default "dynamic" - The page's colour tone; the type's own by default, :mono under variant: :mono.
- `size:` (symbol) - one of mini|xs|sm|default|lg|xl, default "default" - mini 18px, xs 24, sm 32, default 40, lg 48 or xl 56.
- `variant:` (symbol) - one of outline|solid|light|mono, default "outline" - outline (a bare page), solid (a filled page), light (a tinted page) or mono (the theme's grey).
- `decorative:` (boolean) - default false - Hides the icon from a screen reader, for one written beside its name.
- `glyph:` (boolean) - default false - Shows the family glyph instead of the label.
- `label:` (any) - Replaces the extension label (a version tag); false or an empty string hides it.
- `label_class:` (string) - Classes for the label band, merged last.
- `name:` (string) - The accessible name, replacing "PDF file".
- `type:` (string) - An extension ("pdf"), a family ("image") or "empty"; anything else is a neutral page.
- PART `reui-file-type` - The icon: a span that is one picture named by its type | states: data-type (the resolved type); data-category (its family); data-variant=outline|solid|light|mono (always); data-size=mini|xs|sm|default|lg|xl (always)
- PART `reui-file-type-icon` - The svg drawing the page, its fold and the glyph
- PART `reui-file-type-glyph` - The family glyph on the page
- PART `reui-file-type-custom-icon` - The block's icon, drawn on the page in place of the glyph and label
- PART `reui-file-type-label` - The extension band (in solid, the text sits on the page)
- RULE: type: is an extension ("pdf"), a family ("image", "folder") or "empty"; resolve a file name, path, URL or MIME type first with Community::ReuiFileType::Component.get_file_type(value).
- RULE: Beside the file's name write the icon with decorative: true (the name is already read); alone it is one picture named "PDF file".
- RULE: A type's colour is the original's brand or family colour; color: takes another tone (:red, :blue, :neutral...) and variant: :mono draws every type in the theme's grey.
