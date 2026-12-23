# community_manifest_hero - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_hero (`manifest_hero`)

Class: Community::ManifestHero::Component - BEM block `community-manifest_hero`.
- `logo1:` (any) - Primary logo: { text: } or { url:, url_light:, alt: }.
- `logo2:` (any) - Secondary logo, shown after the separator.
- `logo_separator:` (string) - default "x" - Text between two logos.
- `primary_button:` (any) - Outline button: { label:, icon:, href: }.
- `secondary_button:` (any) - Filled button: { label:, icon:, href: }.
- `subtitle:` (string) - The text under the heading.
- `tech_logos:` (any) - default [] - A list of { url:, name:, alt: } hashes.
- `tech_logos_label:` (string) - Caption above the technology logos.
- `title:` (string) - The heading.
- PART `manifest-hero` - The card
- PART `manifest-hero-logos` - The logo row
- PART `manifest-hero-tech` - The technology logos footer
- RULE: logo1:/logo2: are { text: } or { url:, url_light:, alt: } hashes; buttons are { label:, icon:, href: } hashes with a lucide icon name.
- RULE: Images are never bundled: pass url: addresses.
