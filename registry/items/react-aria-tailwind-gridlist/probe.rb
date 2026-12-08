# frozen_string_literal: true

# The Files list has actions on and rows with their own content: a second
# line and an About button. While nothing is selected a click or Enter on a
# row performs its action (dispatched as
# community--react-aria-tailwind-gridlist:action); once a row is selected a
# click toggles instead. The button keeps its own click, sits out of the Tab
# order, and is reached from its row with Right.
files = %([role="grid"][aria-label="Files"])
row = ->(value) { %(#{files} [data-value="#{value}"]) }
# The row's text, left of its button: a press there is a press on the row.
text_of = ->(value) { %(#{row.call(value)} .flex-col) }
about = ->(value) { %(#{row.call(value)} button[aria-label^="About"]) }
actions = -> { js("window.__probeActions.join(',')") }
selected = ->(value) { attr(row.call(value), "aria-selected") == "true" }

js(<<~JS)
  (() => {
    window.__probeActions = []
    document.addEventListener("community--react-aria-tailwind-gridlist:action", (event) => window.__probeActions.push(event.detail.value))
  })()
JS

expect("each Files row shows its second line") { text(row.call("budget")).include?("Sheet, 88 KB") }
expect("and is still named by its label alone") { attr(row.call("budget"), "aria-label") == "Budget" }
expect("the About button sits out of the Tab order") { attr(about.call("budget"), "tabindex") == "-1" }

click text_of.call("budget")
expect("with nothing selected, a click on a row performs its action") { actions.call == "budget" }
expect("and does not select it") { !selected.call("budget") }
expect("the row takes focus") { js(%(document.activeElement === document.querySelector('#{row.call("budget")}'))) }

press "Enter"
expect("Enter on the row performs it again") { actions.call == "budget,budget" }

press "ArrowRight"
expect("Right moves from the row into its About button") { js(%(document.activeElement === document.querySelector('#{about.call("budget")}'))) }
press "Enter"
expect("Enter on the button is the button's: no action, no selection") { actions.call == "budget,budget" && !selected.call("budget") }
press "ArrowLeft"
expect("Left moves back out to the row") { js(%(document.activeElement === document.querySelector('#{row.call("budget")}'))) }

click about.call("photos")
expect("a click on a row's button neither acts on nor selects the row") { actions.call == "budget,budget" && !selected.call("photos") }

press "ArrowLeft"
press " "
expect("Space toggles a row even with actions on") { selected.call("photos") && actions.call == "budget,budget" }

click text_of.call("report")
expect("once a row is selected, a click toggles instead of acting") { selected.call("report") && actions.call == "budget,budget" }
press "Enter"
expect("and Enter neither acts nor toggles, as the original's") { selected.call("report") && actions.call == "budget,budget" }

press "Escape"
expect("Escape clears the selection") { !selected.call("report") && !selected.call("photos") }
press "Enter"
expect("and with nothing selected Enter acts again") { actions.call == "budget,budget,report" }

# A list without actions toggles as before.
click %([role="grid"][aria-label="Ice cream flavors"] [data-value="chocolate"])
expect("a list without actions still toggles on a click") do
  attr(%([role="grid"][aria-label="Ice cream flavors"] [data-value="chocolate"]), "aria-selected") == "true"
end
expect("and dispatches no action") { actions.call == "budget,budget,report" }
