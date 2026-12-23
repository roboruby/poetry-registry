# community_manifest_status_badge - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_status_badge (`manifest_status_badge`)

Class: Community::ManifestStatusBadge::Component - BEM block `community-manifest_status_badge`.
- `icon:` (boolean) - default true - Whether to show the status icon.
- `label:` (string) - Text that replaces the status's default label.
- `size:` (symbol) - one of sm|md|lg, default "md" - The pill size: sm, md or lg.
- `status:` (symbol) - one of success|pending|processing|warning|error|shipped|delivered|cancelled, default "pending" - The state: success, pending, processing, warning, error, shipped, delivered or cancelled.
- PART `manifest-status-badge` - The status pill
- RULE: status: picks the state, its icon and default label; label: overrides only the text.
- RULE: icon: false hides the icon; size: is :sm, :md or :lg.
