# frozen_string_literal: true

# The highlight is the host's and the arrow keys', as in the original: the
# pointer only tints a row, a keystroke keeps the highlight on its row, and
# a row the query hides takes the highlight out of sight and brings it back.
palette = '[data-slot="assistant-ui-elements-command-palette"]'
# The demo's first palette runs its commands and opens on Open settings.
runnable = "#{palette}:has(form)"
input = %(#{runnable} [data-slot="command-input"])
rows = %(#{runnable} [data-slot="command-item"])
row = ->(id) { %(#{runnable} [data-slot="command-item"][data-value="#{id}"]) }

# What a palette shows as highlighted and the row its input names to a
# screen reader, each by the command's id. A row the filter hides keeps
# data-highlighted, so the highlight that shows is the one not hidden.
lit = lambda do |scope|
  shown = %(#{scope} [data-slot="command-item"][data-highlighted]:not([hidden]))
  js(%(Array.from(document.querySelectorAll(#{shown.to_json})).map((item) => item.dataset.value)))
end
named = lambda do |scope|
  field = %(#{scope} [data-slot="command-input"])
  js(<<~JS.tr("\n", " "))
    (() => {
      const id = document.querySelector(#{field.to_json}).getAttribute("aria-activedescendant");
      return id ? document.getElementById(id).dataset.value : null;
    })()
  JS
end
# How strong a row's fill is, from 0 (none) to 255.
fill = lambda do |selector|
  js(<<~JS.tr("\n", " "))
    (() => {
      const canvas = document.createElement("canvas");
      canvas.width = canvas.height = 1;
      const pen = canvas.getContext("2d");
      pen.fillStyle = getComputedStyle(document.querySelector(#{selector.to_json})).backgroundColor;
      pen.fillRect(0, 0, 1, 1);
      return pen.getImageData(0, 0, 1, 1).data[3];
    })()
  JS
end

# The demo has no host to answer a run: the post is held back and its id
# kept, and Poetry's filter passes are counted.
js(<<~JS.tr("\n", " "))
  (() => {
    window.paletteRuns = [];
    window.palettePasses = 0;
    document.addEventListener("submit", (event) => {
      event.preventDefault();
      window.paletteRuns.push(event.target.querySelector('input[name="id"]').value);
    }, true);
    document.addEventListener("poetry:command:filter", () => { window.palettePasses += 1; });
  })()
JS
runs = -> { js("window.paletteRuns") }

note "rows at rest", count(rows)
expect("it opens with the highlight on Open settings, named by the input") { lit.(runnable) == [ "settings" ] && named.(runnable) == "settings" }

hover row.("history")
wait 0.4
expect("hovering Go to history leaves the highlight on Open settings") { lit.(runnable) == [ "settings" ] && named.(runnable) == "settings" }
note "fills of the hovered row, the highlighted row and a row at rest", [ fill.(row.("history")), fill.(row.("settings")), fill.(row.("search")) ]
expect("and tints it, lighter than the highlight, where a row at rest has no fill") do
  fill.(row.("history")).between?(1, fill.(row.("settings")) - 1) && fill.(row.("search")).zero?
end
click row.("search")
expect("a click runs the row under the pointer") { runs.call == [ "search" ] }
expect("and leaves the highlight where it was") { lit.(runnable) == [ "settings" ] && named.(runnable) == "settings" }

focus input
press "ArrowDown"
expect("ArrowDown moves the highlight to Go to history") { lit.(runnable) == [ "history" ] && named.(runnable) == "history" }
type "o"
wait 0.3
expect("typing o keeps it there, though Open settings is the better match") { count(rows) == 4 && lit.(runnable) == [ "history" ] && named.(runnable) == "history" }
type "p"
wait 0.3
expect("typing on to op hides its row: no row is highlighted and the input names none") { count(rows) == 1 && lit.(runnable).empty? && named.(runnable).nil? }
press "Enter"
expect("Enter runs nothing while it is hidden") { runs.call == [ "search" ] }
press "Backspace"
wait 0.3
expect("Backspace shows the row again, highlighted as before") { lit.(runnable) == [ "history" ] && named.(runnable) == "history" }
press "Enter"
expect("and Enter runs it") { runs.call == [ "search", "history" ] }

# The filter reads a row's label and never its key chips: a letter that
# appears only on a chip matches nothing.
press "Backspace"
type "th"
wait 0.5
expect("typing th leaves the four rows whose labels hold it, none of them highlighted") { count(rows) == 4 && lit.(runnable).empty? }
press "ArrowUp"
expect("ArrowUp from there starts at the last row") { lit.(runnable) == [ "archive" ] && named.(runnable) == "archive" }
press "ArrowDown"
expect("and ArrowDown wraps to the first") { lit.(runnable) == [ "search" ] && named.(runnable) == "search" }
2.times { press "Backspace" }
js("window.palettePasses = 0")
type "k"
wait 0.5
expect("typing k, a letter only the key chips carry, leaves no row") { count(rows).zero? }
expect("the empty message carries the query") { text(%(#{runnable} [data-slot="command-empty"])) == "No command matches “k”" }
expect("in one filter pass: writing the query into the list wakes no second one") { js("window.palettePasses") == 1 }

# The second palette is rendered with a query nothing matches and Search
# threads active: the server hides its row with the highlight kept on it.
emptied = "#{palette}:not(:has(form))"
field = %(#{emptied} [data-slot="command-input"])
expect("a palette rendered with no match shows no row, and its input names none") do
  count(%(#{emptied} [data-slot="command-item"])).zero? && lit.(emptied).empty? && named.(emptied).nil?
end
focus field
js(%(document.querySelector(#{field.to_json}).select()))
press "Backspace"
wait 0.3
expect("emptying its query brings the rows back, the active one highlighted again") do
  count(%(#{emptied} [data-slot="command-item"])) == 8 && lit.(emptied) == [ "search" ] && named.(emptied) == "search"
end
hover %(#{emptied} [data-slot="command-item"][data-value="history"])
wait 0.4
expect("a palette that runs nothing tints no row on hover") { fill.(%(#{emptied} [data-slot="command-item"][data-value="history"])).zero? }
