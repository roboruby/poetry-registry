# community_cult_ui_logo_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_logo_carousel (`cult_ui_logo_carousel`)

Class: Community::CultUiLogoCarousel::Component - BEM block `community-cult_ui_logo_carousel`.
- `column_count:` (integer) - default 2 - How many columns the board has, 1 to 12.
- `logos:` (any) - The logo keys to show, in order, dealt round robin into the columns; all fourteen when blank.
- PART `cult-ui-logo-carousel` - The row of columns
- PART `cult-ui-logo-carousel-column` - One column: a clipped box in which its logos take turns | states: data-index=0|1|2 (always - the column's place in the row)
- PART `cult-ui-logo-carousel-logo` - One logo of a column; hidden unless it is the one showing
- PART `cult-ui-logo-carousel-graphic` - The logo's own <svg>
- WIRING root: `community--cult-ui-logo-carousel` registers
- WIRING column: `community--cult-ui-logo-carousel` targets column
- RULE: logos: takes keys of the logos the item carries (:apple, :supabase, :vercel, :lowes, :ally, :pierre, :bmw, :claude, :nextjs, :tailwind, :upstash, :typescript, :stripe, :openai); a host reorders or subsets them. The item draws no other logo.
- RULE: Logos keep their own colours in both schemes; the OpenAI mark is black.
