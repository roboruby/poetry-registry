# community_amicro_mac_terminal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_amicro_mac_terminal (`amicro_mac_terminal`)

Class: Community::AmicroMacTerminal::Component - BEM block `community-amicro_mac_terminal`.
- `label:` (string) - default "Loading" - What a screen reader announces.
- `prompt:` (string) - default "~ %" - The prompt text before the cursor.
- PART `amicro-mac-terminal` - The status root in the monospace font
- PART `amicro-mac-terminal-cursor` - The blinking block cursor
- RULE: A loading indicator: label: says what is loading, for screen readers; the prompt and cursor are decoration.
- RULE: Remove it when the work finishes; it never carries the result.
