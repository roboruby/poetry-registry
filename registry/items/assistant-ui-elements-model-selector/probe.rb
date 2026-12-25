# frozen_string_literal: true

# The open selector's search. A query matches a run of letters in a
# model's name or id, or the start of one of its keywords; rows that do
# not match hide and the rest keep their order. Nothing is fuzzy: the
# original re-sorts its rows by a fuzzy score, so "gp5" finds GPT-5 there
# and nothing here.
search = '[data-slot="command-input"]'
# The closed selectors keep a search box too, out of sight: the open one's has a box.
list = %{Array.from(document.querySelectorAll('#{search}')).find((input) => input.getBoundingClientRect().width > 1).closest('[data-slot="command"]')}
rows = lambda do
  js(%{Array.from(#{list}.querySelectorAll("[data-model-selector-item]"))
         .filter((row) => row.getBoundingClientRect().height > 0).map((row) => row.dataset.name)})
end
query = lambda do |words|
  focus search
  value(search).to_s.size.times { press "Backspace" }
  type words unless words.empty?
  wait 0.2
  rows.call
end
every = [ "Claude Opus 4.5", "Claude Haiku 4.5", "GPT-5", "Gemini 2.5 Pro" ]

expect("one selector on the page shows a search box") { count(search) == 1 }
expect("with no query every model shows, in the order given") { rows.call == every }
expect("a run of letters inside an id finds its model") { query.("opus-4") == [ "Claude Opus 4.5" ] }
expect("a run two ids share finds both, in their order") { query.("4-5") == [ "Claude Opus 4.5", "Claude Haiku 4.5" ] }
expect("a name matches as it reads") { query.("4.5") == [ "Claude Opus 4.5", "Claude Haiku 4.5" ] }
expect("the start of a keyword finds its models") { query.("anth") == [ "Claude Opus 4.5", "Claude Haiku 4.5" ] }
expect("the middle of a keyword finds nothing") { query.("thropic").empty? }
expect("a query every model matches shows them all, in the order given") { query.("5") == every }
# GPT-5 matches by a keyword alone and Gemini 2.5 Pro by its name: the closer match stays where it was given.
expect("a closer match stays below the rows given before it") { query.("o") == [ "Claude Opus 4.5", "GPT-5", "Gemini 2.5 Pro" ] }
expect("letters that are apart find nothing, where the original finds GPT-5") { query.("gp5").empty? }
expect("and the empty message shows") { visible?('[data-slot="command-empty"]') }
shot "no-match"
expect("clearing the query brings every model back in order") { query.("") == every }
