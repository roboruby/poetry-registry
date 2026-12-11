# frozen_string_literal: true

# The first list loads sorted with Dark Mode voted; a vote and its removal
# change the count and the pressed state at once and keep the order; the
# basic list counts a first vote; Enter on a focused button votes; a vote
# that passes the next row moves the row.
sorted = "#feature-voting-sorted"
basic = "#feature-voting-basic"
by_votes = "#feature-voting-by-votes"
button = ->(list, feature) { %(#{list} [data-feature="#{feature}"] button) }
titles = ->(list) { js(%([...document.querySelectorAll('#{list} [data-slot="cult-ui-feature-voting-title"]')].map((t) => t.textContent))) }
count = ->(list, feature) { text(%(#{list} [data-feature="#{feature}"] [data-slot="cult-ui-feature-voting-count"])).strip }

expect("the list reads in order of votes") { titles.call(sorted) == [ "API Access", "Mobile App", "Dark Mode", "Keyboard Shortcuts", "Export to PDF" ] }
expect("Dark Mode is pressed on load") { attr(button.call(sorted, "dark-mode"), "aria-pressed") == "true" }
expect("and its button offers to remove the vote") { attr(button.call(sorted, "dark-mode"), "aria-label") == "Remove vote for feature" }
expect("a button not voted is named Vote for feature") { attr(button.call(sorted, "api-access"), "aria-label") == "Vote for feature" }

click button.call(sorted, "api-access")
expect("a click on API Access makes it 204") { count.call(sorted, "api-access") == "204" }
expect("and pressed") { attr(button.call(sorted, "api-access"), "aria-pressed") == "true" }
expect("with its name, state and row data following") do
  attr(button.call(sorted, "api-access"), "aria-label") == "Remove vote for feature" &&
    attr(button.call(sorted, "api-access"), "data-state") == "voted" &&
    attr(%(#{sorted} [data-feature="api-access"]), "data-vote-count") == "204" &&
    !attr(%(#{sorted} [data-feature="api-access"]), "data-voted").nil?
end
click button.call(sorted, "api-access")
expect("a second click makes it 203") { count.call(sorted, "api-access") == "203" }
expect("and not pressed") { attr(button.call(sorted, "api-access"), "aria-pressed") == "false" }
expect("the row no longer reads voted") { attr(%(#{sorted} [data-feature="api-access"]), "data-voted").nil? }

click button.call(sorted, "dark-mode")
expect("a click on Dark Mode makes it 141") { count.call(sorted, "dark-mode") == "141" }
expect("and not pressed") { attr(button.call(sorted, "dark-mode"), "aria-pressed") == "false" }
expect("the list stays sorted") { titles.call(sorted) == [ "API Access", "Mobile App", "Dark Mode", "Keyboard Shortcuts", "Export to PDF" ] }

expect("the basic list starts at 0") { count.call(basic, "dark-mode") == "0" }
click button.call(basic, "dark-mode")
expect("a vote in the basic list makes it 1") { count.call(basic, "dark-mode") == "1" }
expect("and pressed") { attr(button.call(basic, "dark-mode"), "aria-pressed") == "true" }
expect("the basic list keeps its order") { titles.call(basic) == [ "Dark mode", "Keyboard shortcuts" ] }

focus button.call(basic, "keyboard-shortcuts")
press "Enter"
expect("Enter on a focused button votes") { count.call(basic, "keyboard-shortcuts") == "1" }
press "Enter"
expect("and Enter again takes it back") { count.call(basic, "keyboard-shortcuts") == "0" }

expect("the third list reads B, A, C") { titles.call(by_votes) == [ "Option B", "Option A", "Option C" ] }
click button.call(by_votes, "c")
expect("a vote on Option C makes it 2") { count.call(by_votes, "c") == "2" }
expect("a tie keeps the order given") { titles.call(by_votes) == [ "Option B", "Option A", "Option C" ] }
# Put Option A one vote below Option B, then vote it level (a tie keeps the
# order given, so A leads).
js(%(document.querySelector('#{by_votes} [data-feature="a"]').dataset.voteCount = "4"))
click button.call(by_votes, "a")
moved = false
40.times do
  moved = titles.call(by_votes) == [ "Option A", "Option B", "Option C" ]
  break if moved
  wait 0.05
end
expect("a row that reaches another's count moves above it") { moved }
expect("and shows its new count 5") { count.call(by_votes, "a") == "5" }
click button.call(by_votes, "a")
expect("taking the vote back moves it down again") { titles.call(by_votes) == [ "Option B", "Option A", "Option C" ] && count.call(by_votes, "a") == "4" }
js(%(window.__fv = []))
js(%(document.querySelector('#{by_votes}').addEventListener("community--cult-ui-feature-voting:change", (e) => window.__fv.push(e.detail))))
click button.call(by_votes, "c")
expect("a click dispatches change with value, voted and votes") do
  js("JSON.stringify(window.__fv)") == %([{"value":"c","voted":false,"votes":1}])
end

# The compact list: a click on a trigger counts a vote, tints its row and
# presses the button; the rows keep their order; a second click takes it back.
compact = "#feature-voting-compact"
compact_order = %w[Inline\ editing Batch\ operations Auto-save\ drafts]
expect("the compact list reads in the order given with 12, 8 and 24") do
  titles.call(compact) == compact_order &&
    %w[feature-a feature-b feature-c].map { |f| count.call(compact, f) } == %w[12 8 24]
end
expect("no compact row is pressed on load") { attr(button.call(compact, "feature-a"), "aria-pressed") == "false" && attr(%(#{compact} [data-feature="feature-a"]), "data-voted").nil? }
click button.call(compact, "feature-a")
compact_voted = false
40.times do
  compact_voted = count.call(compact, "feature-a") == "13"
  break if compact_voted
  wait 0.05
end
expect("a click on a compact trigger moves 12 to 13") { compact_voted }
expect("and presses it") { attr(button.call(compact, "feature-a"), "aria-pressed") == "true" }
expect("and tints its row") { !attr(%(#{compact} [data-feature="feature-a"]), "data-voted").nil? }
expect("the compact rows keep their order") { titles.call(compact) == compact_order }
click button.call(compact, "feature-a")
compact_back = false
40.times do
  compact_back = count.call(compact, "feature-a") == "12"
  break if compact_back
  wait 0.05
end
expect("a second click returns it to 12") { compact_back }
expect("and releases the press and the tint") do
  attr(button.call(compact, "feature-a"), "aria-pressed") == "false" && attr(%(#{compact} [data-feature="feature-a"]), "data-voted").nil?
end
expect("the compact rows still keep their order") { titles.call(compact) == compact_order }
