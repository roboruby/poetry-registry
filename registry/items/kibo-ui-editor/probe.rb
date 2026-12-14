# The editor loads its engine over the network, so every check of what it
# does polls with a deadline.
soon = lambda do |seconds = 8, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

root = "#kibo-ui-editor-demo"
doc = "#kibo-ui-editor-demo-document"
count = %(#{root} [data-slot="kibo-ui-editor-count-value"])
bubble = '[data-slot="kibo-ui-editor-bubble-menu"]'
floating = '[data-slot="kibo-ui-editor-floating-menu"]'
slash = '[data-slot="kibo-ui-editor-slash-menu"]'
panel = ->(selector) { %([data-slot="popover-content"]:not([hidden]) #{selector}) }
shown = ->(menu) { js("(() => { const m = document.querySelector(#{menu.to_json}); return !!m && m.isConnected && !m.hidden && getComputedStyle(m).visibility === 'visible'; })()") }
# Puts the selection on a text node of the document: its first `length`
# characters, or the caret at its end.
select = lambda do |words, length = nil|
  js("(() => { const d = document.querySelector(#{doc.to_json}); d.focus(); const w = document.createTreeWalker(d, NodeFilter.SHOW_TEXT); " \
     "let n; while ((n = w.nextNode())) { if (n.textContent === #{words.to_json}) break; } if (!n) return false; " \
     "const r = document.createRange(); r.setStart(n, #{length ? 0 : words.length}); r.setEnd(n, #{length || words.length}); " \
     "const s = getSelection(); s.removeAllRanges(); s.addRange(r); return true; })()")
end
# Puts the caret in the nth empty paragraph of the document.
empty_line = lambda do |nth|
  js("(() => { const d = document.querySelector(#{doc.to_json}); d.focus(); const p = Array.from(d.querySelectorAll(':scope > p')).filter((e) => e.textContent === '')[#{nth}]; " \
     "p.scrollIntoView({ block: 'center' }); const r = document.createRange(); r.setStart(p, 0); r.collapse(true); " \
     "const s = getSelection(); s.removeAllRanges(); s.addRange(r); return true; })()")
end

expect("the server draws the word count of the docs example") { text(count) == "91" }
expect("the engine mounts on the server's document") { soon.call(60) { !attr(root, "data-ready").nil? && attr(doc, "contenteditable") == "true" } }
expect("the editable area is a named textbox") { attr(doc, "role") == "textbox" && attr(doc, "aria-label") == "Editor" }
expect("the engine keeps the server's document") { count("#{doc} > h1") == 1 && count("#{doc} table") == 1 && count("#{doc} ul[data-type=\"taskList\"] input[type=\"checkbox\"]") == 2 }
js("void (window.probeUpdates = [], document.addEventListener('community--kibo-ui-editor:update', (event) => window.probeUpdates.push(event.detail)))")

expect("the caret goes to the end of a line") { select.call("Hello, world.") }
type " Again"
expect("typing writes into the document") { soon.call { js("Array.from(document.querySelectorAll(#{"#{doc} p".to_json})).some((p) => p.textContent === 'Hello, world. Again')") } }
expect("the word count follows the typing") { soon.call { text(count) == "92" } }
expect("the hidden field holds the document's JSON") { soon.call { value("#{root} input[name=\"content\"]").to_s.include?("Hello, world. Again") } }
expect("each change dispatches update with the JSON and the HTML") do
  soon.call { js("window.probeUpdates.some((d) => d.html.includes('Again') && JSON.stringify(d.json).includes('Again'))") }
end

# The bubble menu places itself 250 ms after the selection moves: a
# person's pointer reaches it after that.
expect("a word is selected") { select.call("Hello, world. Again", 5) }
expect("the bubble menu opens over the selection") { soon.call { shown.call(bubble) } }
wait 0.6
shot("bubble")
click '[data-kibo-ui-editor-selector="format"]'
expect("the Format selector opens") { soon.call { visible?(panel.call('[data-kibo-ui-editor-mark="bold"]')) } }
shot("format")
click panel.call('[data-kibo-ui-editor-mark="bold"]')
expect("Bold makes the selection strong") { soon.call { text("#{doc} strong") == "Hello" } }
expect("the Format selector closes and focus is back in the editor") do
  soon.call { count(panel.call('[data-kibo-ui-editor-mark="bold"]')).zero? && js("document.activeElement === document.querySelector(#{doc.to_json})") }
end

expect("the bubble menu shows again") { soon.call { shown.call(bubble) } }
wait 0.6
click '[data-kibo-ui-editor-selector="format"]'
expect("Bold shows its check now") { soon.call { count(panel.call('[data-kibo-ui-editor-mark="bold"][aria-pressed="true"]')) == 1 && visible?(panel.call('[data-kibo-ui-editor-mark="bold"] [data-kibo-ui-editor-check]')) } }
press "Escape"
expect("Escape closes the selector") { soon.call { count(panel.call('[data-kibo-ui-editor-mark="bold"]')).zero? } }

select.call("Hello", 5)
expect("the bubble menu shows for the link") { soon.call { shown.call(bubble) } }
wait 0.6
click '[data-kibo-ui-editor-selector="link"]'
field = panel.call("[data-kibo-ui-editor-link-field]")
expect("the link popover opens with its field focused") { soon.call { visible?(field) && js("document.activeElement && document.activeElement.hasAttribute('data-kibo-ui-editor-link-field')") } }
shot("link")
type "example.com"
press "Enter"
expect("Enter links the selection to the address, https:// added") { soon.call { attr("#{doc} a", "href") == "https://example.com/" && text("#{doc} a") == "Hello" } }
expect("the link popover closes") { soon.call { count(field).zero? } }

select.call("Hello", 5)
expect("the bubble menu is back") { soon.call { shown.call(bubble) } }
wait 0.6
click '[data-kibo-ui-editor-selector="text"]'
expect("the Text selector opens") { soon.call { visible?(panel.call('[data-kibo-ui-editor-node="heading_1"]')) } }
click panel.call('[data-kibo-ui-editor-node="heading_1"]')
expect("Heading 1 turns the paragraph into a heading") { soon.call { count("#{doc} > h1") == 2 && text("#{doc} > h1:nth-of-type(2)") == "Hello, world. Again" } }

empty_line.call(0)
expect("the floating menu shows on an empty line") { soon.call { shown.call(floating) } }
shot("floating")
type "/"
expect("\"/\" opens the slash menu with every command") do
  soon.call { shown.call(slash) && count("#{slash} [data-slot=\"command-item\"]:not([hidden])") == 10 }
end
shot("slash")
type "head"
expect("the query filters the commands") do
  soon.call { js("Array.from(document.querySelectorAll(#{"#{slash} [data-slot=\"command-item\"]:not([hidden])".to_json})).map((i) => i.dataset.value).join(',')") == "heading_1,heading_2,heading_3" }
end
expect("the first command is highlighted") { soon.call { !attr("#{slash} [data-value=\"heading_1\"]", "data-highlighted").nil? } }
press "ArrowDown"
expect("ArrowDown moves the highlight") { soon.call { !attr("#{slash} [data-value=\"heading_2\"]", "data-highlighted").nil? } }
press "Enter"
expect("Enter runs it: the line becomes a heading and the query goes") do
  soon.call { count("#{doc} > h2") == 2 && !text(doc).include?("/head") && !shown.call(slash) }
end

empty_line.call(0)
type "/"
expect("the slash menu opens again") { soon.call { shown.call(slash) } }
press "Escape"
expect("Escape closes the slash menu") { soon.call { !shown.call(slash) } }
type "zzz"
wait 0.4
expect("it stays closed while the query runs on") { !shown.call(slash) }
