# community_neobrutalism_saas_email_capture - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_neobrutalism_saas_email_capture (`neobrutalism_saas_email_capture`)

Class: Community::NeobrutalismSaasEmailCapture::Component - BEM block `community-neobrutalism_saas_email_capture`.
- `layout:` (symbol) - one of form|line, default "dynamic"
- `cta:` (string) - default "Get started" - The button's words.
- `name:` (string) - default "email" - The email field's name, so a host can nest it (subscriber[email]).
- `submitted:` (boolean) - default false - Draws the thank-you line in place of the form.
- `url:` (string) - required - The address the form posts to.
- `variant:` (symbol) - default "default" - The button's fill: default (the main blue) or neutral (the white surface).
- PART `neobrutalism-saas-email-capture` - The form, or the thank-you line
- RULE: url: is required: the form posts the email field there, with the authenticity token. Render submitted: true on the page the host returns after the post.
- RULE: variant: :neutral draws the button on the white surface; :default draws it in the main blue.
