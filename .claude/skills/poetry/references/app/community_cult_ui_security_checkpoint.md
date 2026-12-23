# community_cult_ui_security_checkpoint - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_security_checkpoint (`cult_ui_security_checkpoint`)

Class: Community::CultUiSecurityCheckpoint::Component - BEM block `community-cult_ui_security_checkpoint`.
- `lines:` (any) - default ["blue", "red", "blue", "red", "blue", "red"] - The rows from top to bottom: an array of :blue and :red.
- `message:` (string) - default "To ensure a smooth and safe experience, we're taking a few moments to verify your browser." - The sentence under the heading.
- `subtitle:` (string) - default "Security Checkpoint" - The words after the title.
- `title:` (string) - default "Vercel" - The bold name at the start of the card's heading.
- PART `cult-ui-security-checkpoint` - The 444 by 200 box that holds the lines and the card
- PART `cult-ui-security-checkpoint-blue-lines` - The layer of blue rows, each running the full width under the card
- PART `cult-ui-security-checkpoint-blue-row` - One row of the blue layer; a red position leaves it empty
- PART `cult-ui-security-checkpoint-blue-fill` - A blue line
- PART `cult-ui-security-checkpoint-red-lines` - The layer of red rows, each ending at the card's left edge
- PART `cult-ui-security-checkpoint-red-row` - One row of the red layer; a blue position leaves it empty
- PART `cult-ui-security-checkpoint-red-fill` - A red line
- PART `cult-ui-security-checkpoint-glow` - The soft light round the end of a red line
- PART `cult-ui-security-checkpoint-dot` - The dot at the end of a red line
- PART `cult-ui-security-checkpoint-card` - The 300px card
- PART `cult-ui-security-checkpoint-header` - The card's heading row
- PART `cult-ui-security-checkpoint-accent` - The blue bar before the heading
- PART `cult-ui-security-checkpoint-title` - The heading: the title in bold and the subtitle
- PART `cult-ui-security-checkpoint-dots` - The three dots at the heading's end
- PART `cult-ui-security-checkpoint-message` - The message, set off by a line on its left
- RULE: lines: is an array of :blue and :red, one per row from top to bottom; a blue row runs the full width, a red row stops at the card.
- RULE: The blue and red of the lines, the red dots and the card's accent bar are the item's own colours; the rest follows the theme.
