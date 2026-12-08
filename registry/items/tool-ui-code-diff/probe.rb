# frozen_string_literal: true

# The first two diffs come from two files, so their folds unfold, as the
# original's separators do; the third is a patch, whose folds only count.
diff = ->(index) { "[data-slot=\"tool-ui-code-diff\"]:nth-of-type(#{index})" }
unified = diff.call(1)
split = diff.call(2)
patch = diff.call(3)
hidden_rows = ->(scope) { js(%(Array.from(document.querySelectorAll(#{"#{scope} [data-gap-line]".to_json})).filter((row) => row.hidden).length)) }
shown_rows = ->(scope) { js(%(Array.from(document.querySelectorAll(#{"#{scope} [data-gap-line]".to_json})).filter((row) => !row.hidden).length)) }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeExpands = []
  document.addEventListener("community--tool-ui-code-diff:expand", (event) => window.probeExpands.push(event.detail))
JS

expect("the unified diff folds its last seven lines") { text("#{unified} [data-slot=\"tool-ui-code-diff-gap-count\"]") == "7 unmodified lines" }
expect("with a button that unfolds them downward") { attr("#{unified} [data-slot=\"tool-ui-code-diff-expand\"]", "aria-label") == "Expand down" }
expect("and the lines held hidden") { hidden_rows.call(unified) == 7 }
click "#{unified} [data-slot=\"tool-ui-code-diff-expand\"]"
expect("a press shows them") { hidden_rows.call(unified).zero? && shown_rows.call(unified) == 7 }
expect("numbered on from the last change") { text("#{unified} [data-gap-line] td:first-child") == "10" }
expect("and the fold goes") { !visible?("#{unified} [data-type=\"gap\"]") }
expect("telling the page") { js("JSON.stringify(window.probeExpands[0])") == %({"gap":1,"shown":7,"hidden":0}) }

click "#{split} [data-slot=\"tool-ui-code-diff-expand\"]"
expect("the side by side diff unfolds too") { hidden_rows.call(split).zero? && !visible?("#{split} [data-type=\"gap\"]") }
expect("old and new numbers side by side") { js(%(Array.from(document.querySelector(#{"#{split} [data-gap-line]".to_json}).cells).map((cell) => cell.textContent.trim()).filter((text) => /^\\d+$/.test(text)).join(","))) == "8,10" }

expect("a patch's folds have no buttons") { count("#{patch} [data-slot=\"tool-ui-code-diff-expand\"]").zero? }
expect("but count their lines") { text("#{patch} [data-slot=\"tool-ui-code-diff-gap-count\"]") == "30 unmodified lines" }
