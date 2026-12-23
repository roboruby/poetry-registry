# community_manifest_quick_reply - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_quick_reply (`manifest_quick_reply`)

Class: Community::ManifestQuickReply::Component - BEM block `community-manifest_quick_reply`.
- `replies:` (any) - The replies as a list of { label:, icon: } hashes.
- PART `manifest-quick-reply` - The card holding the reply pills
- PART `manifest-quick-reply-reply` - One reply pill
- WIRING root: `community--manifest-quick-reply` registers
- WIRING reply: `community--manifest-quick-reply` actions select on click
- RULE: replies: is a list of { label:, icon: } hashes; icon: is a lucide name. With no replies: the demo replies show.
- RULE: A click only dispatches community--manifest-quick-reply:select with { reply }; the host page posts the choice.
