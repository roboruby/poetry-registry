# frozen_string_literal: true

# The restyle is held by what the browser computes: the card is the muted
# fill inside a 1px border at 8px corners, the code 14px on a 20px line, the
# gutter's numbers in the muted colour before a 1px rule, a keyword, a
# function and a string in the original's hues, the title 12px mono. Copy
# shows at rest, on hover and on keyboard focus, beside the code when there
# is no header, takes a 2px ring 3px off, and a click on it copies and
# shows the check. A highlighted line has the primary at 20%; a diff's
# changed rows draw their glyph; the section container has no border and
# no fill.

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
expect("no ring round the card at rest") { ["none", "rgba(0, 0, 0, 0) 0px 0px 0px 0px"].include?(style.(showcase, "box-shadow")) }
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
js(%(void document.querySelector(#{npm.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
hover "#{npm} [data-slot='code-block-content']"
expect("hovering the code keeps Copy shown") { soon.call { style.(actions, "opacity") == "1" } }
js(%(void (() => { const before = document.createElement("button"); before.id = "astryx-component-code-block-probe-before"; before.textContent = "Before";
  const block = document.querySelector(#{npm.to_json}); block.parentElement.insertBefore(before, block);
  block.scrollIntoView({ block: "center" }); })()))
wait 0.2
focus "#astryx-component-code-block-probe-before"
press "Tab"
expect("Tab reaches Copy") { soon.call { js("document.activeElement && document.activeElement.matches(#{"#{npm} [data-slot='code-block-copy-button']".to_json})") } }
expect("which shows, with a 2px ring 3px off") do
  soon.call do
    focused = "#{npm} [data-slot='code-block-copy-button']"
    style.(actions, "opacity") == "1" && style.(focused, "outline-style") == "solid" &&
      style.(focused, "outline-width") == "2px" && style.(focused, "outline-offset") == "3px"
  end
end
expect("and it stays shown while focused") { stays.call { style.(actions, "opacity") == "1" } }
js(%(void document.getElementById("astryx-component-code-block-probe-before").remove()))
click "#{npm} [data-slot='code-block-copy-button']"
expect("a click on Copy copies, and the check takes the glyph's place") do
  soon.call do
    glyphs = js(%([...document.querySelectorAll(#{"#{npm} [data-slot='code-block-copy-button'] svg".to_json})].map((svg) => getComputedStyle(svg).opacity).join(",")))
    js(%(document.querySelector(#{npm.to_json}).hasAttribute("data-copied"))) && glyphs == "0,1"
  end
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
