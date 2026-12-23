# community_cult_ui_feature_voting - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_feature_voting (`cult_ui_feature_voting`)

Class: Community::CultUiFeatureVoting::Component - BEM block `community-cult_ui_feature_voting`.
Slot REQUIRED: with_item (at least one item) - a call without it raises.
- `disabled:` (boolean) - default false - Locks every row: the buttons do nothing.
- `label:` (string) - default "Feature voting list" - The list's accessible name.
- `layout:` (symbol) - one of upvote|inline|compact, default "upvote" - `:upvote` (arrow and count stacked in a button), `:inline`, or `:compact` (borderless rows, title and a small arrow-and-count button; no description).
- `sort:` (symbol) - one of desc|asc|none, default "desc" - Row order by votes: :desc, :asc, or :none for the order given.
Slots: items (One feature: value: (its id), title:, description:, votes: (its count), voted: (the person has voted), disabled: (cannot be voted on); class: lands on the row.; many).
- PART `cult-ui-feature-voting` - The ul of rows | states: data-disabled (present while the list is locked)
- PART `cult-ui-feature-voting-item` - One feature row (an li) | states: data-voted (present while the person has voted); data-disabled (present while locked)
- PART `cult-ui-feature-voting-trigger` - The vote button; aria-pressed follows the vote | states: data-state=idle|voted (always)
- PART `cult-ui-feature-voting-arrow` - The arrow in the upvote and compact layouts
- PART `cult-ui-feature-voting-count` - The row's vote count
- PART `cult-ui-feature-voting-text` - The column holding the title and description
- PART `cult-ui-feature-voting-title` - The feature's title
- PART `cult-ui-feature-voting-description` - The feature's description
- PART `cult-ui-feature-voting-actions` - The inline layout's count and button
- WIRING root: `community--cult-ui-feature-voting` registers; values sort, disabled, vote_label, remove_label
- WIRING item: `community--cult-ui-feature-voting` targets item
- WIRING trigger: `community--cult-ui-feature-voting` actions toggle on click; targets trigger
- WIRING count: `community--cult-ui-feature-voting` targets count
- RULE: Items via with_item(value:, title:, description:, votes:, voted:, disabled:); votes: and voted: are the state the server renders and the order sort: gives (:desc, :asc, or :none to keep the given order).
- RULE: A click on an item's button votes (+1) or removes the vote (-1, never below 0), re-sorts the rows and dispatches community--cult-ui-feature-voting:change with detail { value, voted, votes }.
- RULE: layout: :compact shows the title and a small arrow-and-count button in a borderless row; a description is not shown.
- RULE: There is no url:; record votes by listening for the change event.
