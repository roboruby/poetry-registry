# community_assistant_ui_dot_matrix - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_dot_matrix (`assistant_ui_dot_matrix`)

Class: Community::AssistantUiDotMatrix::Component - BEM block `community-assistant_ui_dot_matrix`.
- `label:` (string) - Screen-reader text; the state name when omitted.
- `state:` (string) - default "loading" - One of the 20 states, as a symbol or string; dashes and underscores both work.
- PART `assistant-ui-dot-matrix` - The root span (role=status) holding the label and the 5x5 grid | states: data-state=idle|loading|thinking|streaming|searching|syncing|connecting|waiting|uploading|downloading|listening|speaking|recording|success|error|warning|info|paused|stopped|offline (always - the resolved state name)
- PART `assistant-ui-dot-matrix-dot` - One of the 25 circles; its opacity and blink timing are set per dot
- RULE: state: is one of the 20 names (idle loading thinking streaming searching syncing connecting waiting uploading downloading listening speaking recording success error warning info paused stopped offline); an unknown name raises.
- RULE: Size it with a class (size-8); the dots take the surrounding text colour unless the state sets one (recording and error are destructive, success, warning and info follow the theme).
