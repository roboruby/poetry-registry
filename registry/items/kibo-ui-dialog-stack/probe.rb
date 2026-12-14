# frozen_string_literal: true

# The default stack and the clickable one: opening, Next and Previous with
# the panels' places, Escape, the dimmed window, a click on a panel behind,
# and the change details. Every state that follows an event is polled until
# it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
js_html = ->(code) { js(%((() => { #{code} })())) }
root = ->(name) { "#kibo-ui-dialog-stack-#{name}" }
dialog = ->(name) { "#{root.(name)} dialog" }
panel = ->(name, number) { "#{root.(name)} [data-slot='kibo-ui-dialog-stack-panel']:nth-of-type(#{number})" }
open_state = ->(name) { js_html.(%(return document.querySelector("#{dialog.(name)}").open)) }
places = ->(name) { js_html.(%(return [...document.querySelectorAll("#{root.(name)} [data-slot='kibo-ui-dialog-stack-panel']")].map((p) => p.dataset.position).join(","))) }
transform = lambda do |name, number|
  js_html.(%(return getComputedStyle(document.querySelector("#{panel.(name, number)}")).transform))
end
focused_title = -> { js_html.(%(return document.activeElement.closest("h2")?.textContent || document.activeElement.textContent)) }
click_dialog_corner = lambda do |name|
  js_html.(%(
    const rect = document.querySelector("#{dialog.(name)}").getBoundingClientRect();
    return [rect.left + 8, rect.top + 8];
  ))
end
events = lambda do |name|
  js_html.(%(
    window.__stackEvents = []
    document.querySelector("#{root.(name)}").addEventListener("community--kibo-ui-dialog-stack:change", (event) => window.__stackEvents.push(event.detail))
    return true
  ))
end
seen = -> { js_html.(%(return JSON.stringify(window.__stackEvents))) }

# Default stack.
trigger = "#{root.("default")} button"
expect("the stack starts closed") { !open_state.("default") }
expect("the panels are in the page, the first active") { places.("default") == "active,after,after" }
events.("default")
click trigger
expect("a click on the trigger opens the dialog as a modal") do
  soon.call { open_state.("default") && js_html.(%(return document.querySelector("#{dialog.("default")}").matches(":modal"))) }
end
expect("focus lands on the first title") { soon.call { focused_title.() == "I'm the first dialog" } }
expect("the dialog is named by the first title") do
  js_html.(%(const d = document.querySelector("#{dialog.("default")}"); return document.getElementById(d.getAttribute("aria-labelledby")).textContent)) == "I'm the first dialog"
end
expect("the first panel is in front, in the flow") { js_html.(%(return getComputedStyle(document.querySelector("#{panel.("default", 1)}")).position)) == "relative" }
expect("the panels after it are clear") do
  js_html.(%(return getComputedStyle(document.querySelector("#{panel.("default", 2)}")).opacity)) == "0"
end
expect("the first panel has no Previous and the third no Next") do
  js_html.(%(return document.querySelectorAll("#{panel.("default", 1)} button").length)) == 1 &&
    js_html.(%(return document.querySelector("#{panel.("default", 3)} button").textContent.trim())) == "Previous"
end

# Next.
next_first = "#{panel.("default", 1)} button"
click next_first
expect("Next makes the second panel active and the first its step behind") do
  soon.call { places.("default") == "before,active,after" }
end
expect("the first panel moves 10px up behind it") { soon.call { transform.("default", 1) == "matrix(1, 0, 0, 1, 0, -10)" } }
expect("the panel behind is 10px narrower") do
  soon.call do
    js_html.(%(
      const a = document.querySelector("#{panel.("default", 1)}").getBoundingClientRect().width;
      const b = document.querySelector("#{panel.("default", 2)}").getBoundingClientRect().width;
      return Math.round(b - a)
    )) == 10
  end
end
expect("the words of the panel behind are clear and inert") do
  js_html.(%(const body = document.querySelector("#{panel.("default", 1)}").firstElementChild; return body.hasAttribute("inert") && getComputedStyle(body).opacity)) == "0"
end
expect("the second title has focus and names the dialog") do
  soon.call { focused_title.() == "I'm the second dialog" } &&
    js_html.(%(const d = document.querySelector("#{dialog.("default")}"); return document.getElementById(d.getAttribute("aria-labelledby")).textContent)) == "I'm the second dialog"
end
click "#{panel.("default", 2)} button:last-of-type"
expect("a second Next reaches the third panel, two steps up for the first") do
  soon.call { places.("default") == "before,before,active" && transform.("default", 1) == "matrix(1, 0, 0, 1, 0, -20)" }
end
expect("the last panel's Next is not there to press: Previous only") do
  js_html.(%(return document.querySelectorAll("#{panel.("default", 3)} button").length)) == 1
end
click "#{panel.("default", 3)} button"
expect("Previous goes back to the second panel") { soon.call { places.("default") == "before,active,after" } }
expect("a click on a panel behind does nothing without clickable") do
  js_html.(%(
    const rect = document.querySelector("#{panel.("default", 1)}").getBoundingClientRect();
    return [rect.left + rect.width / 2, rect.top + 3]
  ))
  true
end
point = js_html.(%(const rect = document.querySelector("#{panel.("default", 1)}").getBoundingClientRect(); return [rect.left + rect.width / 2, rect.top + 3]))
@page.mouse.move(x: point[0], y: point[1])
@page.mouse.click(x: point[0], y: point[1])
sleep 0.4
expect("so the stack stays on the second panel") { places.("default") == "before,active,after" }

# Escape.
press "Escape"
expect("Escape closes the stack") { soon.call { !open_state.("default") } }
expect("focus returns to the trigger") { soon.call { js_html.(%(return document.activeElement === document.querySelector("#{trigger}"))) } }
expect("the panels keep their place across a close") { places.("default") == "before,active,after" }
expect("the changes a person made were reported with open and index") do
  seen.() == '[{"open":true,"index":0},{"open":true,"index":1},{"open":true,"index":2},{"open":true,"index":1},{"open":false,"index":1}]'
end
click trigger
expect("reopening shows the second panel") { soon.call { open_state.("default") && focused_title.() == "I'm the second dialog" } }

# A click on the dimmed window.
point = click_dialog_corner.("default")
@page.mouse.move(x: point[0], y: point[1])
@page.mouse.click(x: point[0], y: point[1])
expect("a click on the dimmed window closes it") { soon.call { !open_state.("default") } }
expect("focus returns to the trigger after the window click") do
  soon.call { js_html.(%(return document.activeElement === document.querySelector("#{trigger}"))) }
end

# A script writes the value: it repaints and says nothing.
js_html.(%(window.__stackEvents.length = 0; document.querySelector("#{root.("default")}").setAttribute("data-community--kibo-ui-dialog-stack-index-value", "0"); return true))
expect("a script writing the index moves the panels") { soon.call { places.("default") == "active,after,after" } }
js_html.(%(document.querySelector("#{root.("default")}").setAttribute("data-community--kibo-ui-dialog-stack-open-value", "true"); return true))
expect("a script writing open opens it") { soon.call { open_state.("default") } }
js_html.(%(document.querySelector("#{root.("default")}").setAttribute("data-community--kibo-ui-dialog-stack-open-value", "false"); return true))
expect("and closes it") { soon.call { !open_state.("default") } }
expect("with no change event") { seen.() == "[]" }

# The clickable stack.
trigger = "#{root.("clickable")} button"
click trigger
expect("the clickable stack opens") { soon.call { open_state.("clickable") } }
click "#{panel.("clickable", 1)} button"
click "#{panel.("clickable", 2)} button:last-of-type"
expect("it reaches the third panel") { soon.call { places.("clickable") == "before,before,active" } }
expect("a panel behind shows the pointer") do
  js_html.(%(return getComputedStyle(document.querySelector("#{panel.("clickable", 1)}")).cursor)) == "pointer"
end
point = js_html.(%(const rect = document.querySelector("#{panel.("clickable", 2)}").getBoundingClientRect(); return [rect.left + rect.width / 2, rect.top + 3]))
@page.mouse.move(x: point[0], y: point[1])
@page.mouse.click(x: point[0], y: point[1])
expect("a click on the second panel behind goes back to it") { soon.call { places.("clickable") == "before,active,after" } }
point = js_html.(%(const rect = document.querySelector("#{panel.("clickable", 1)}").getBoundingClientRect(); return [rect.left + rect.width / 2, rect.top + 3]))
@page.mouse.move(x: point[0], y: point[1])
@page.mouse.click(x: point[0], y: point[1])
expect("a click on the first goes back to it") { soon.call { places.("clickable") == "active,after,after" } }
press "Escape"
expect("Escape closes the clickable stack") { soon.call { !open_state.("clickable") } }
