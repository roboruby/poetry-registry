# community_tool_ui_stats_display - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_stats_display (`tool_ui_stats_display`)

Class: Community::ToolUiStatsDisplay::Component - BEM block `community-tool_ui_stats_display`.
- `description:` (string) - Muted line under the heading.
- `id:` (string) - required - A stable id for the card.
- `locale:` (string) - The locale numbers and currencies are formatted for ("de", "en-GB"); the request's when blank, or when the host has no such locale.
- `stats:` (any) - default [] - Stats as { key:, label:, value: } hashes with optional format:, diff:, sparkline:.
- `title:` (string) - Heading above the stats.
- PART `tool-ui-stats-display` - The article holding the card
- PART `tool-ui-stats-display-card` - The bordered card
- RULE: stats: is a list of { key:, label:, value: } hashes with optional format:, diff: and sparkline: hashes.
- RULE: format kinds are text, number (decimals:, compact:), currency (currency:, decimals:) and percent (decimals:, basis: fraction or unit).
