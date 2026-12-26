# frozen_string_literal: true

# The code block's behaviour on the docs examples. Copy writes the code and
# shows its done state; a pinned copy shows on hover. A fold toggle hides
# and shows its region, an inner fold keeps its state under an outer one,
# and Fold all and Unfold all act (Unfold all disabled when nothing is
# folded). "Fix with AI" shows only on the failing line, by pointer and by
# keyboard, and swaps to the patched block; Undo swaps back. In the chat
# example a click selects lines, the gutter + references the selection,
# the composer shows the chips and the count, a chip highlights its line
# and its X removes it; the listbox takes arrows and Space. Download links
# each file's patch. Replay stream plays the code back and says when it is
# complete. Every state that follows an event is polled until it holds.

# Polls until the block holds or the seconds pass.
soon = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

line = ->(id, number) { "##{id}-L#{number}" }
# The lines of a block a person can see, by number.
shown = lambda do |id|
  js(%(Array.from(document.querySelectorAll("##{id} [data-slot='reui-code-block-line']")).filter((row) => row.checkVisibility()).map((row) => Number(row.dataset.codeLine)).join(",")))
end
opacity = ->(selector) { js(%((() => { const element = document.querySelector(#{selector.to_json}); return element ? getComputedStyle(element).opacity : "none"; })())) }
# Moves the pointer away from every block.
away = -> { @page.mouse.move(x: 2, y: 2) && sleep(0.2) }

js(%(void (() => {
  window.reuiCodeBlockCopied = [];
  window.reuiCodeBlockEvents = [];
  navigator.clipboard.writeText = (text) => { window.reuiCodeBlockCopied.push(text); return Promise.resolve(); };
  for (const name of [ "copy", "fold-change", "selection-change", "reference", "download" ]) {
    document.addEventListener("community--reui-code-block:" + name, (event) => window.reuiCodeBlockEvents.push(name + ":" + JSON.stringify(event.detail)));
  }
  document.addEventListener("click", (event) => { if (event.target.closest("a[download]")) event.preventDefault(); }, true);
})()))
events = -> { js("window.reuiCodeBlockEvents.join(' | ')") }

# Copy, in a header.
copy = '#reui-code-block-totals [data-slot="reui-code-block-copy"]'
click copy
expect("Copy writes the block's code") do
  soon.call { js("window.reuiCodeBlockCopied[0] || ''").start_with?("export function useTotals(items: Item[]) {\n  return useMemo") }
end
expect("Copy shows its done state: data-copied, the check and the name Copied") do
  soon.call { !attr(copy, "data-copied").nil? && attr(copy, "aria-label") == "Copied" && visible?("#{copy} svg.lucide-check, #{copy} svg:last-of-type") }
end
expect("the copy event carries the code") { events.call.include?("copy:{\"value\":\"export function useTotals") }
expect("the done state ends after two seconds") { soon.call(4) { attr(copy, "data-copied").nil? && attr(copy, "aria-label") == "Copy code" } }

# A pinned copy shows on hover.
pinned = '[data-slot="reui-code-block"]:has(> [data-slot="reui-code-block-copy"][data-position="pinned"][aria-label]) > [data-slot="reui-code-block-copy"]'
away.call
expect("a pinned copy is hidden at rest") { soon.call { opacity.call("#reui-code-block-totals ~ * #{pinned}, #{pinned}") == "0" } }

# Folding: line 11 is folded on load, inside the region of line 10.
sync = "reui-code-block-sync"
expect("the inner fold at line 11 hides lines 12 to 15 on load, its marker shown") do
  rows = shown.call(sync).split(",").map(&:to_i)
  !rows.intersect?([ 12, 13, 14, 15 ]) && rows.include?(16) && visible?("#{line.call(sync, 11)} [data-slot='reui-code-block-fold-marker']")
end
outer = "#{line.call(sync, 10)} [data-slot='reui-code-block-fold-toggle']"
js(%(void document.querySelector(#{outer.to_json}).scrollIntoView({ block: "center" })))
click outer
expect("folding line 10 hides 11 to 16 and its toggle reads folded") do
  soon.call { rows = shown.call(sync).split(",").map(&:to_i); !rows.intersect?((11..16).to_a) && rows.include?(17) && attr(outer, "aria-expanded") == "false" }
end
click outer
expect("unfolding line 10 brings 11 back still folded: 12 to 15 stay hidden") do
  soon.call { rows = shown.call(sync).split(",").map(&:to_i); rows.include?(11) && rows.include?(16) && !rows.intersect?((12..15).to_a) }
end
click "#{line.call(sync, 11)} [data-slot='reui-code-block-fold-marker']"
expect("the marker unfolds its line") { soon.call { (12..15).all? { |number| shown.call(sync).split(",").map(&:to_i).include?(number) } } }
expect("fold-change carries the folded starts") { events.call.include?('fold-change:{"folded":[]}') }
unfold_all = %([commandfor="#{sync}"][command="--unfold-all"])
expect("Unfold all is disabled while nothing is folded") { soon.call { js("document.querySelector(#{unfold_all.to_json}).disabled") } }
click %([commandfor="#{sync}"][command="--fold-all"])
expect("Fold all folds the outer region: lines 1 and 20 show") do
  soon.call { shown.call(sync) == "1,20" }
end
click unfold_all
expect("Unfold all shows every line again") { soon.call { shown.call(sync).split(",").size == 20 } }

# Fix with AI, on the failing line only.
invoice = "reui-code-block-invoice"
actions = ->(id, number) { "#{line.call(id, number)} [data-slot='reui-code-block-line-actions']" }
fix = "#{actions.call(invoice, 3)} button"
expect("one line carries an action: the failing line 3") { js(%(document.querySelectorAll("##{invoice} [data-slot='reui-code-block-line-actions']").length)) == 1 && js(%(!!document.querySelector(#{fix.to_json}))) }
away.call
expect("the action is hidden while line 3 is not active") { soon.call { opacity.call(actions.call(invoice, 3)) == "0" } }
hover line.call(invoice, 3)
expect("hovering line 3 shows Fix with AI on it") { soon.call { opacity.call(actions.call(invoice, 3)) == "1" && !attr(line.call(invoice, 3), "data-active").nil? } }
hover line.call(invoice, 1)
expect("another line shows no action") { soon.call { opacity.call(actions.call(invoice, 3)) == "0" } }
away.call
focus fix
expect("Fix with AI shows when it takes focus") { soon.call { opacity.call(actions.call(invoice, 3)) == "1" } }
click fix
expect("Fix with AI swaps in the patched block") do
  soon.call { js(%(document.getElementById("#{invoice}").hidden && !document.getElementById("#{invoice}-fixed").hidden)) }
end
expect("the patched block has the fix and no error line") do
  text("#{line.call("#{invoice}-fixed", 3)} [data-slot='reui-code-block-line-text']").include?("sum + amount, 0)") &&
    js(%(document.querySelectorAll("##{invoice}-fixed [data-level]").length)).zero?
end
click text: "Undo"
expect("Undo swaps the failing block back") { soon.call { js(%(!document.getElementById("#{invoice}").hidden && document.getElementById("#{invoice}-fixed").hidden)) } }

# Reference lines in chat.
mobile = "reui-code-block-mobile"
composer = %([data-reui-code-block-for="#{mobile}"])
chip = ->(number) { %(#{composer} [data-reui-code-block-reference="#{number}"]) }
plus = ->(number) { "#{line.call(mobile, number)} [data-slot='reui-code-block-line-actions'] button" }
js(%(void document.getElementById("#{mobile}").scrollIntoView({ block: "center" })))
click line.call(mobile, 5)
click line.call(mobile, 6)
expect("clicking lines 5 and 6 selects them") do
  soon.call { attr(line.call(mobile, 5), "aria-selected") == "true" && attr(line.call(mobile, 6), "aria-selected") == "true" }
end
expect("selection-change carries the lines") { events.call.include?('selection-change:{"lines":[5,6]}') }
hover line.call(mobile, 6)
expect("the gutter + shows on the hovered line only") { soon.call { opacity.call(actions.call(mobile, 6)) == "1" && opacity.call(actions.call(mobile, 5)) == "0" } }
click plus.call(6)
expect("+ references the selected lines: chips for 5 and 6 show") do
  soon.call { visible?(chip.call(5)) && visible?(chip.call(6)) && !visible?(chip.call(7)) }
end
expect("the selection clears and the composer counts 2 lines, Ask AI enabled") do
  soon.call do
    attr(line.call(mobile, 5), "aria-selected") == "false" && attr(composer, "data-reference-count") == "2" &&
      text(composer).include?("2 lines in context") && !js("document.querySelector(#{"#{composer} [data-reui-code-block-requires-reference]".to_json}).disabled")
  end
end
expect("the reference event carries the lines") { events.call.include?('reference:{"lines":[5,6],"references":[5,6]}') }
hover line.call(mobile, 9)
click plus.call(9)
expect("+ on an unselected line references that line alone") { soon.call { visible?(chip.call(9)) && attr(composer, "data-reference-count") == "3" } }
click "#{chip.call(6)} [command='--highlight']"
expect("a chip highlights its line and reads pressed") do
  soon.call { !attr(line.call(mobile, 6), "data-highlighted").nil? && attr("#{chip.call(6)} [command='--highlight']", "aria-pressed") == "true" }
end
click "#{chip.call(6)} [command='--unreference']"
expect("its X removes the chip and the highlight") do
  soon.call { !visible?(chip.call(6)) && attr(line.call(mobile, 6), "data-highlighted").nil? && attr(composer, "data-reference-count") == "2" }
end
focus "##{mobile} [data-slot='reui-code-block-pre']"
press "Home"
press "ArrowDown"
expect("Home and the arrows move the active line in the listbox") do
  soon.call { attr("##{mobile} [data-slot='reui-code-block-pre']", "aria-activedescendant") == "#{mobile}-L2" }
end
press " "
expect("Space selects the active line") { soon.call { attr(line.call(mobile, 2), "aria-selected") == "true" } }
@page.keyboard.hold(:shift) { @page.keyboard.type(:down) }
sleep 0.2
expect("Shift with an arrow extends the selection") { soon.call { attr(line.call(mobile, 3), "aria-selected") == "true" } }

# Download links each file's patch.
download = '[data-slot="reui-code-block-download"]'
expect("Download is a link saving seats.ts.patch with the file's lines") do
  href = attr(download, "href").to_s
  attr(download, "download") == "seats.ts.patch" && href.start_with?("data:text/plain;charset=utf-8,") &&
    js("decodeURIComponent(#{href.split(",", 2).last.to_json})").include?("const used = members.filter((member) => !member.isGuest).length")
end
expect("the second file downloads as route.ts.patch") { attr(download, "download", nth: 1) == "route.ts.patch" }
click download
expect("a download click says which file") { soon.call { events.call.include?('download:{"filename":"seats.ts.patch"}') } }

# Replay stream.
stream = "#reui-code-block-stream"
click %([commandfor="reui-code-block-stream"][command="--replay"])
expect("Replay streams: the block is busy and Generating shows") do
  soon.call { !attr(stream, "data-streaming").nil? && visible?(text: "Generating") }
end
expect("mid-stream only the first lines show") { shown.call("reui-code-block-stream").split(",").size < 17 }
expect("the stream ends with every line whole, Complete shown and the status said") do
  soon.call(8) do
    attr(stream, "data-streaming").nil? && shown.call("reui-code-block-stream").split(",").size == 17 &&
      text("#{stream} [data-slot='reui-code-block-status']") == "Code generation complete, 17 lines." && visible?(text: "Complete")
  end
end
expect("the replayed code is the code") do
  text("#{line.call("reui-code-block-stream", 17)} [data-slot='reui-code-block-line-text']") == "}" &&
    text("#{line.call("reui-code-block-stream", 5)} [data-slot='reui-code-block-line-text']") == 'model: openai("gpt-5"),'
end
