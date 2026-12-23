# community_cult_ui_intro_disclosure - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_intro_disclosure (`cult_ui_intro_disclosure`)

Class: Community::CultUiIntroDisclosure::Component - BEM block `community-cult_ui_intro_disclosure`.
- `feature_id:` (string) - required - Names the localStorage key feature_<id>_<desktop|mobile> that "Don't show this again" sets to false.
- `force_variant:` (symbol) - one of desktop|mobile - :desktop for the dialog or :mobile for the drawer at every width; by the window's width (768 px) when blank.
- `open:` (boolean) - default false - Opens the tour when the page arrives, unless the person chose "Don't show this again".
- `show_progress_bar:` (boolean) - default true - Shows the bar of the steps done (in the dialog's header and above the drawer's title).
- `steps:` (any) - required - The steps, each { title:, short_description:, full_description:, action: { label:, href: }, media: { type: :image or :video, src:, alt: } }; action and media are optional.
- PART `cult-ui-intro-disclosure` - The root: no box of its own; it holds the dialog and the drawer | states: data-feature-hidden=desktop|mobile|desktop mobile (the person chose "Don't show this again": the variants turned off, space-separated (written by the controller))
- PART `cult-ui-intro-disclosure-panel` - One presentation: Poetry's dialog or Poetry's drawer | states: data-variant=desktop|mobile (always); data-swiping (a horizontal swipe is following the pointer) | vars: --cult-ui-intro-disclosure-swipe (how far a swipe has moved the drawer's content (written by the controller))
- PART `cult-ui-intro-disclosure-band` - The dialog's progress bar, under its title on the muted header
- PART `cult-ui-intro-disclosure-body` - The dialog's two columns
- PART `cult-ui-intro-disclosure-aside` - The left column
- PART `cult-ui-intro-disclosure-column` - The left column's stack: the tabs over the step's controls
- PART `cult-ui-intro-disclosure-tabs-frame` - The room round the dialog's tabs
- PART `cult-ui-intro-disclosure-tabs` - The step tabs; in the dialog they rise in as it opens
- PART `cult-ui-intro-disclosure-tab` - A step's tab: it goes to the step | states: data-active (the step shown); data-completed (the step is done: its check shows)
- PART `cult-ui-intro-disclosure-tab-title` - A tab's title
- PART `cult-ui-intro-disclosure-tab-description` - A tab's short description, from 768 px
- PART `cult-ui-intro-disclosure-check` - A done tab's check, at its top right
- PART `cult-ui-intro-disclosure-check-dot` - The check's round mark
- PART `cult-ui-intro-disclosure-check-icon` - The check's glyph
- PART `cult-ui-intro-disclosure-block` - The dialog's step controls; they slide out and in on a step change | states: data-transition=leaving|entering (while a step change runs); data-direction=forward|back (while a step change runs)
- PART `cult-ui-intro-disclosure-actions` - Holds each step's action
- PART `cult-ui-intro-disclosure-action` - A step's action, hidden unless it is the step shown
- PART `cult-ui-intro-disclosure-spacer` - The room a step with no action keeps in the dialog
- PART `cult-ui-intro-disclosure-action-label` - A link action's words and its glyph
- PART `cult-ui-intro-disclosure-nav` - Skip all, then Previous and Next
- PART `cult-ui-intro-disclosure-moves` - Previous and Next
- PART `cult-ui-intro-disclosure-next-label` - Next's words, hidden on the last step
- PART `cult-ui-intro-disclosure-done-label` - Done's words, shown on the last step
- PART `cult-ui-intro-disclosure-remember` - The dialog's "Don't show this again" checkbox and its label
- PART `cult-ui-intro-disclosure-foot-remember` - The drawer's "Don't show this again" checkbox and its label
- PART `cult-ui-intro-disclosure-remember-label` - The checkbox's label
- PART `cult-ui-intro-disclosure-stage` - The dialog's right column, where the step's picture shows
- PART `cult-ui-intro-disclosure-preview` - A step's picture and words, hidden unless it is the step shown | states: data-transition=leaving|entering (while it comes or goes); data-direction=forward|back (while it comes or goes)
- PART `cult-ui-intro-disclosure-media` - A picture's dark pane
- PART `cult-ui-intro-disclosure-rise` - The picture's box; it rises into place after a step comes in
- PART `cult-ui-intro-disclosure-image` - A step's image, covering the pane
- PART `cult-ui-intro-disclosure-video` - A step's video, covering the pane
- PART `cult-ui-intro-disclosure-scrim` - The dark gradient over the picture
- PART `cult-ui-intro-disclosure-caption` - The title and full description over the picture; they rise in with it
- PART `cult-ui-intro-disclosure-caption-title` - The step's title over the picture
- PART `cult-ui-intro-disclosure-caption-text` - The full description over the picture, from 768 px
- PART `cult-ui-intro-disclosure-plain` - A step with no picture: its words centred
- PART `cult-ui-intro-disclosure-plain-words` - The centred words; they rise in after a step comes in
- PART `cult-ui-intro-disclosure-plain-title` - The centred title
- PART `cult-ui-intro-disclosure-plain-text` - The centred full description
- PART `cult-ui-intro-disclosure-frame` - The drawer's content, 768 px at most and centred
- PART `cult-ui-intro-disclosure-head` - The drawer's progress bar and title
- PART `cult-ui-intro-disclosure-heading` - The drawer's title, the step's; it names the drawer
- PART `cult-ui-intro-disclosure-title` - One step's title in the drawer's heading, hidden unless shown
- PART `cult-ui-intro-disclosure-scroller` - The drawer's scrolling middle
- PART `cult-ui-intro-disclosure-sheet` - The drawer's tabs, picture and step card
- PART `cult-ui-intro-disclosure-grid` - The drawer's tabs, two to a row
- PART `cult-ui-intro-disclosure-window` - The drawer's 16:9 frame round the picture
- PART `cult-ui-intro-disclosure-card` - A step's short description and action in the drawer
- PART `cult-ui-intro-disclosure-card-text` - The card's short description
- PART `cult-ui-intro-disclosure-foot` - The drawer's buttons and checkbox along its foot
- PART `cult-ui-intro-disclosure-foot-nav` - The drawer's Skip all, then Previous and Next
- WIRING root: `community--cult-ui-intro-disclosure` registers; values feature_id, variant (if), server_open (if open); actions command on command
- WIRING panel: `community--cult-ui-intro-disclosure` actions key on keydown, remember on poetry:checkbox:change; targets panel
- WIRING tab: `community--cult-ui-intro-disclosure` actions select on click; targets tab
- WIRING block: `community--cult-ui-intro-disclosure` targets block
- WIRING heading: `community--cult-ui-intro-disclosure` targets heading
- WIRING action: `community--cult-ui-intro-disclosure` targets step
- WIRING spacer: `community--cult-ui-intro-disclosure` targets step
- WIRING preview: `community--cult-ui-intro-disclosure` targets step
- WIRING card: `community--cult-ui-intro-disclosure` targets step
- WIRING title: `community--cult-ui-intro-disclosure` targets step
- WIRING next: `community--cult-ui-intro-disclosure` actions next on click; targets next
- WIRING previous: `community--cult-ui-intro-disclosure` actions previous on click; targets previous
- WIRING skip: `community--cult-ui-intro-disclosure` actions skip on click
- WIRING act: `community--cult-ui-intro-disclosure` actions act on click
- RULE: steps: is an array of { title:, short_description:, full_description: }, each with an optional action: { label:, href: } and media: { type: :image or :video, src:, alt: }.
- RULE: feature_id: names the localStorage key feature_<id>_<desktop|mobile> that "Don't show this again" sets.
- RULE: Open it with a button's command: poetry_button(command: "--open", commandfor: "<its id>"); open: true opens it when the page arrives. Neither opens it once the person chose "Don't show this again"; command: "--forget" clears that choice (value: "desktop" or "mobile" clears one).
- RULE: It is a dialog at 768 px and wider and a drawer below; force_variant: :desktop or :mobile pins one.
- RULE: Done dispatches community--cult-ui-intro-disclosure:complete, Skip all :skip, and an action with no href: :action with { step }.
