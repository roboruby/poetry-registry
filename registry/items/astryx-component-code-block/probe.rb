# frozen_string_literal: true

# The restyle is held by what the browser computes: the card is the muted
# fill inside a 1px border at 8px corners, the code 14px on a 20px line, the
# gutter's numbers in the muted colour before a 1px rule, a keyword, a
# function and a string in the original's hues, the title 12px mono. Copy
# shows at rest, on hover and on keyboard focus, beside the code when there
# is no header, and takes a 2px ring 3px off. Under the item's controller
# it is named "Copy code", and that tooltip opens on hover and on keyboard
# focus; a click copies, names it "Copied" and holds the check for two
# seconds; a refused write names it and its tooltip with the failed words
# and shows the cross for two seconds. A highlighted line has the primary
# at 20%; a diff's changed rows draw their glyph; the section container
# has no border and no fill.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
# One computed property of the first element a selector names (pseudo for ::before).
style = lambda do |selector, property, pseudo = nil|
  js(%((() => { const element = document.querySelector(#{selector.to_json});
    return element && getComputedStyle(element, #{pseudo.to_json}).getPropertyValue(#{property.to_json}); })()))
end
# What a value resolves to in a scope's own scheme, read off a probe element.
token = lambda do |property, value, scope = ".astryx-component-code-block"|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(#{scope.to_json}).append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
box = ->(selector) { js(%((() => { const r = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [r.left, r.top, r.right, r.bottom, r.width, r.height]; })())) }

showcase = "#astryx-component-code-block-showcase"
expect("the card is the muted fill") { style.(showcase, "background-color") == token.("background-color", "var(--muted)") }
expect("inside a 1px border in the border colour at 8px corners") do
  style.(showcase, "border-top-width") == "1px" && style.(showcase, "border-top-color") == token.("color", "var(--border)") &&
    style.(showcase, "border-top-left-radius") == "8px"
end
expect("no ring round the card at rest") { [ "none", "rgba(0, 0, 0, 0) 0px 0px 0px 0px" ].include?(style.(showcase, "box-shadow")) }
expect("a keyword, a function and a string take the original's hues") do
  style.("#{showcase} .k", "color") == "rgb(0, 100, 224)" && style.("#{showcase} .nf", "color") == "rgb(4, 47, 151)" &&
    style.("#{showcase} .s1", "color") == "rgb(9, 68, 31)"
end
expect("plain code is the foreground and punctuation the muted foreground") do
  style.("#{showcase} .nx", "color") == token.("color", "var(--foreground)") &&
    style.("#{showcase} .p", "color") == token.("color", "var(--muted-foreground)")
end
content = "#{showcase} [data-slot='code-block-content']"
expect("the code is 14px on a 20px line, padded 12px by 16px") do
  style.(content, "font-size") == "14px" && style.(content, "line-height") == "20px" &&
    style.(content, "padding-top") == "12px" && style.(content, "padding-left") == "16px" &&
    box.("#{showcase} [data-slot='code-block-line']")[5] == 20
end
line = "#{showcase} [data-slot='code-block-line']"
expect("the gutter's numbers are the muted foreground before a 1px rule, 12px off it") do
  style.(line, "color", "::before") == token.("color", "var(--muted-foreground)") &&
    style.(line, "border-right-width", "::before") == "1px" && style.(line, "padding-right", "::before") == "12px" &&
    style.(line, "text-align", "::before") == "end"
end
title = "#{showcase} [data-slot='code-block-title']"
expect("the title is 12px mono, medium, in the muted foreground") do
  style.(title, "font-size") == "12px" && style.(title, "font-weight") == "500" &&
    style.(title, "font-family") == token.("font-family", "var(--font-mono)") &&
    style.(title, "color") == token.("color", "var(--muted-foreground)")
end
expect("a numbered block's header is ruled off, 8px by 16px") do
  header = "#{showcase} [data-slot='code-block-header']"
  style.(header, "border-bottom-width") == "1px" && style.(header, "padding-top") == "8px" && style.(header, "padding-left") == "16px"
end
copy = "#{showcase} [data-slot='code-block-copy-button']"
expect("Copy in the header is a 28px ghost button with a 16px glyph at stroke 1.5, shown at rest") do
  size = box.(copy)
  size[4] == 28 && size[5] == 28 && style.("#{showcase} [data-slot='code-block-actions']", "opacity") == "1" &&
    style.(copy, "background-color") == "rgba(0, 0, 0, 0)" && style.("#{copy} svg", "width") == "16px" &&
    style.("#{copy} svg", "stroke-width") == "1.5px"
end
expect("the block is as wide as its longest line, not the row") { box.(showcase)[4] < box.("#astryx-component-code-block-demo")[4] }

# With no header, Copy has its own column beside the code and always shows.
npm = "#astryx-component-code-block-npm"
actions = "#{npm} > [data-slot='code-block-actions']"
expect("without a header, Copy sits beside the code, never over it") do
  box.(actions)[0] >= box.("#{npm} [data-slot='code-block-content']")[2]
end
expect("and shows at rest") { style.(actions, "opacity") == "1" && style.(actions, "position") == "relative" }
expect("its column is as tall as the first row, Copy centred in it") do
  column = box.(actions)
  button = box.("#{npm} [data-slot='code-block-copy-button']")
  column[5].round == 44 && ((button[1] + button[3]) / 2 - (column[1] + column[3]) / 2).abs < 1
end
# Copy's words, under the controller on the demo's root.
copy_code = "Copy code"
copied_words = "Copied"
failed_words = "Failed to copy value to clipboard."
npm_copy = "#{npm} [data-slot='code-block-copy-button']"
names = -> { js(%([...document.querySelectorAll("[data-slot='code-block-copy-button']")].map((button) => button.getAttribute("aria-label")))) }
# The tooltip round a copy button: open, its words, and whether it sits above the button.
tip = lambda do |button|
  js(<<~JS)
    (() => {
      const button = document.querySelector(#{button.to_json});
      const trigger = button && button.parentElement.closest('[data-slot="tooltip-trigger"]');
      const content = trigger && document.getElementById(trigger.id.replace(/-trigger$/, "-content"));
      if (!content) return null;
      const box = content.getBoundingClientRect();
      const words = Array.from(content.childNodes).filter((node) => node.nodeType === 3).map((node) => node.data).join("").replace(/\\s+/g, " ").trim();
      return { open: content.hasAttribute("data-open") && !content.hidden && box.width > 0, words, above: box.bottom <= button.getBoundingClientRect().top };
    })()
  JS
end
# The computed opacity of the copy, check and cross glyphs, in that order.
glyphs = -> { js(%([...document.querySelectorAll(#{"#{npm_copy} svg".to_json})].map((svg) => getComputedStyle(svg).opacity).join(","))) }
since = ->(start) { Process.clock_gettime(Process::CLOCK_MONOTONIC) - start }

expect("every copy button is named Copy code, in the tooltip's trigger with its own slot kept") do
  soon.call do
    names.call.uniq == [ copy_code ] && names.call.size >= 10 &&
      js(%([...document.querySelectorAll("[data-slot='code-block-copy-button']")].every((button) => button.parentElement.matches("[data-slot='tooltip-trigger']"))))
  end
end
expect("the tooltip waits the original's 200ms") { attr("#{npm} [data-slot='tooltip']", "data-poetry--core--tooltip-delay-duration-value") == "200" }
js(%(void document.querySelector(#{npm.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
hover npm_copy
expect("hovering Copy opens its tooltip, Copy code, above it") do
  soon.call { (shown = tip.(npm_copy)) && shown["open"] && shown["words"] == copy_code && shown["above"] }
end
expect("and the bubble wears the tooltip restyle") do
  js(%((() => { const content = document.getElementById(document.querySelector(#{npm_copy.to_json}).parentElement.id.replace(/-trigger$/, "-content"));
    return content.classList.contains("astryx-component-tooltip") && getComputedStyle(content).maxWidth === "300px"; })()))
end
hover "#{npm} [data-slot='code-block-content']"
expect("hovering the code keeps Copy shown") { soon.call { style.(actions, "opacity") == "1" } }
expect("and closes the tooltip") { soon.call { !tip.(npm_copy)["open"] } }
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-code-block-probe-before"; before.textContent = "Before";
  const block = document.querySelector(#{npm.to_json}); block.parentElement.insertBefore(before, block);
  block.scrollIntoView({ block: "center" }); })()))
wait 0.3
focus "#astryx-component-code-block-probe-before"
press "Tab"
expect("Tab reaches Copy") { soon.call { js("document.activeElement && document.activeElement.matches(#{npm_copy.to_json})") } }
expect("which shows, with a 2px ring 3px off") do
  soon.call do
    style.(actions, "opacity") == "1" && style.(npm_copy, "outline-style") == "solid" &&
      style.(npm_copy, "outline-width") == "2px" && style.(npm_copy, "outline-offset") == "3px"
  end
end
expect("and opens its tooltip, Copy code") { soon.call { (shown = tip.(npm_copy)) && shown["open"] && shown["words"] == copy_code } }
expect("and it stays shown while focused") { stays.call { style.(actions, "opacity") == "1" } }
press "Shift+Tab"
expect("focus leaving Copy closes its tooltip") { soon.call { !tip.(npm_copy)["open"] } }
js(%(void document.getElementById("astryx-component-code-block-probe-before").remove()))

clicked = Process.clock_gettime(Process::CLOCK_MONOTONIC)
click npm_copy
outcome = nil
soon.call { [ copied_words, failed_words ].include?(outcome = attr(npm_copy, "aria-label")) }
note("headless Chrome's clipboard answered", outcome)
if outcome == failed_words
  expect("a click on Copy says the write was refused, in its name and its tooltip, with the cross") do
    soon.call { tip.(npm_copy)["words"] == failed_words && glyphs.call == "0,0,1" }
  end
else
  expect("a click on Copy copies, names it Copied and swaps the glyph for the check") do
    soon.call { attr(npm_copy, "aria-label") == copied_words && js(%(document.querySelector(#{npm.to_json}).hasAttribute("data-copied"))) && glyphs.call == "0,1,0" }
  end
  expect("while its tooltip keeps the words Copy code") { tip.(npm_copy)["words"] == copy_code }
  expect("the engine announces the same word") { attr(npm, "data-poetry--core--clipboard-text-message-value") == copied_words }
end
expect("after the click the tooltip is closed") { !tip.(npm_copy)["open"] }
sleep [ 1.85 - since.(clicked), 0 ].max
expect("1.7s on, past Poetry's own 1.5s, the name and the glyph still say so") do
  attr(npm_copy, "aria-label") == outcome && glyphs.call != "1,0,0"
end
expect("and they return to Copy code within the original's two seconds") do
  soon.call { attr(npm_copy, "aria-label") == copy_code && glyphs.call == "1,0,0" } && since.(clicked).between?(2.0, 2.9)
end

# A refused write: the clipboard and the fallback both say no.
js(%(void (() => { navigator.clipboard.writeText = () => Promise.reject(new Error("refused")); document.execCommand = () => false; })()))
refused = Process.clock_gettime(Process::CLOCK_MONOTONIC)
click npm_copy
expect("a refused write names Copy with the failed words and shows the cross alone") do
  soon.call { attr(npm_copy, "aria-label") == failed_words && glyphs.call == "0,0,1" }
end
expect("and is announced assertively") do
  soon.call { js(%([...document.querySelectorAll('[aria-live="assertive"]')].some((region) => region.textContent.includes(#{failed_words.to_json})))) }
end
hover "#{npm} [data-slot='code-block-content']"
hover npm_copy
expect("hovering Copy then shows the failed words in its tooltip") do
  soon.call { (shown = tip.(npm_copy)) && shown["open"] && shown["words"] == failed_words }
end
js(%(void (() => { delete navigator.clipboard.writeText; delete document.execCommand; })()))
hover "#{npm} [data-slot='code-block-content']"
expect("two seconds on, the name, the tooltip and the glyph are Copy's again") do
  soon.call { attr(npm_copy, "aria-label") == copy_code && tip.(npm_copy)["words"] == copy_code && glyphs.call == "1,0,0" } &&
    since.(refused).between?(2.0, 3.0)
end

highlighted = "#astryx-component-code-block-highlighted"
band = "#{highlighted} [data-slot='code-block-line']:nth-child(8)"
expect("a highlighted line has the primary at 20%, edge to edge") do
  style.(band, "background-color") == token.("background-color", "color-mix(in oklab, var(--primary) 20%, transparent)") &&
    box.(band)[0] == box.(highlighted)[0] + 1 && box.(band)[2] == box.(highlighted)[2] - 1
end
expect("its neighbour has none") { style.("#{highlighted} [data-slot='code-block-line']:nth-child(7)", "background-color") == "rgba(0, 0, 0, 0)" }

diff = "#astryx-component-code-block-diff"
expect("a diff draws + and - in their own column before the code") do
  style.("#{diff} [data-variant='added'] [data-slot='code-block-line-content']", "content", "::before") == '"+"' &&
    style.("#{diff} [data-variant='removed'] [data-slot='code-block-line-content']", "content", "::before") == '"-"' &&
    style.("#{diff} [data-variant='added']", "content", "::after") == "none"
end
expect("and numbers from start_line:") { attr("#{diff} [data-slot='code-block-content']", "style").to_s.include?("counter-reset: line 2") }

terminal = "#astryx-component-code-block-terminal"
expect("on a dark surface the card takes the dark muted fill") do
  style.(terminal, "background-color") == token.("background-color", "var(--muted)", ".dark")
end
expect("and its title the dark muted foreground") { style.("#{terminal} [data-slot='code-block-title']", "color") == token.("color", "var(--muted-foreground)", ".dark") }

section = "#astryx-component-code-block-section"
expect("the section container has no border, corners or fill") do
  style.(section, "border-top-width") == "0px" && style.(section, "border-top-left-radius") == "0px" &&
    style.(section, "background-color") == "rgba(0, 0, 0, 0)"
end
expect("the small size is 12px code on the same 20px line") do
  small = "#{section} [data-slot='code-block-content']"
  style.(small, "font-size") == "12px" && style.(small, "line-height") == "20px"
end
