# community_manifest_stat_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_stat_card (`manifest_stat_card`)

Class: Community::ManifestStatCard::Component - BEM block `community-manifest_stat_card`.
- `stats:` (any) - default [] - The stats: an array of { label:, value:, change:, change_label:, icon:, trend: } hashes.
- PART `manifest-stat-card` - The root: a full-width wrapper around the grid
- PART `manifest-stat-card-grid` - The two or three column grid of cards
- PART `manifest-stat-card-item` - One stat's card | states: data-trend=up|down|neutral (when the stat has a change)
- PART `manifest-stat-card-label` - The stat's label
- PART `manifest-stat-card-value` - The stat's value
- PART `manifest-stat-card-change` - The trend arrow and percentage change
- PART `manifest-stat-card-note` - The note under the value
- RULE: stats: is an array of hashes; label:, value:, change:, change_label:, icon: (a lucide name) and trend: (:up, :down, :neutral) are all optional.
- RULE: change: is shown as an absolute percentage; set trend: to say whether it is good, up (success) or down (destructive).
