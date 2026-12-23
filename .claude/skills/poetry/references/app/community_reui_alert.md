# community_reui_alert - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_alert (`reui_alert`)

Class: Community::ReuiAlert::Component - BEM block `community-reui_alert`.
Content block REQUIRED (the parts: alert.title, alert.description and alert.action, after an optional icon) - a blockless call raises.
- `variant:` (symbol) - one of default|destructive|info|success|warning|invert, default "default", required - The intent. default is a card; info, success, warning and destructive are a faint tint with a border and a coloured icon; invert is the foreground on the background.
- PART `reui-alert` - The alert itself: a grid with role=alert | states: data-variant=default|destructive|info|success|warning|invert (always - variant:)
- PART `reui-alert-title` - alert.title: the heading line, one line long
- PART `reui-alert-description` - alert.description: the message under the title
- PART `reui-alert-action` - alert.action: the row of buttons, right of the text from sm up
- RULE: The block yields the alert: write an optional poetry_icon first, then alert.title { }, alert.description { } and alert.action { } where they should appear. An alert can hold any of them alone.
- RULE: Pick the variant by intent: info, success, warning and destructive name a state; invert is a dark notice on a light page. Buttons in alert.action are poetry_button with size: :xs.
- RULE: The alert is announced as an assertive role=alert whatever the variant: do not use it for content that is on the page from the start.
