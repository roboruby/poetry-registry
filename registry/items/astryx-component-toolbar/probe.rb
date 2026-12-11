# frozen_string_literal: true

# A toolbar is one Tab stop: Tab enters it once and the next Tab leaves.
# The arrows move focus and the stop across the lanes in order and wrap,
# Home and End go to the ends, and a vertical bar moves with Up and Down.
# A disabled control is passed over, a text input keeps its arrows until
# its caret reaches the edge, and a segmented control keeps its own. The
# first keyboard entry shows the hint below the focused control until an
# arrow, and it does not come back. The center lane sits at the middle,
# and a ghost button at a lane's edge reaches out to 8px from the card.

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
focused = -> { js("(document.activeElement.getAttribute('aria-label') || document.activeElement.innerText || '').trim()") }
stops = ->(bar) { js("[...document.querySelectorAll(#{"#{bar} :is(button, a[href], input, [tabindex])".to_json})].map((e) => e.getAttribute('tabindex')).join(',')") }
hint_open = ->(bar) { js("document.querySelector(#{"#{bar} [data-slot='astryx-component-toolbar-hint']".to_json}).matches(':popover-open')") }
# A plain button before a bar, to Tab in from.
before = lambda do |bar|
  js(%(void (() => { document.getElementById("astryx-component-toolbar-probe-before")?.remove();
    const button = document.createElement("button"); button.id = "astryx-component-toolbar-probe-before"; button.textContent = "Before";
    const section = document.querySelector(#{bar.to_json}).closest("[data-slot='astryx-component-section']");
    section.parentElement.insertBefore(button, section); button.scrollIntoView({ block: "center" }); button.focus(); })()))
  wait 0.3
end

document = "#astryx-component-toolbar-document"
expect("the row is a toolbar named by its label, horizontal") do
  attr(document, "role") == "toolbar" && attr(document, "aria-label") == "Document toolbar" && attr(document, "aria-orientation") == "horizontal"
end
expect("its controls share one Tab stop, the first") { soon.call { stops.(document) == "0,-1,-1" } }
expect("the center lane holds the row's middle") do
  js(%((() => { const row = document.querySelector(#{document.to_json}).getBoundingClientRect();
    const center = document.querySelector(#{"#{document} > [data-slot='astryx-component-toolbar-center']".to_json}).getBoundingClientRect();
    return Math.abs((center.left + center.right) / 2 - (row.left + row.right) / 2) < 1.5 })()))
end
expect("the ghost Back button reaches out to 8px from the card's edge") do
  js(%((() => { const back = document.querySelector(#{"#{document} [aria-label='Back']".to_json}).getBoundingClientRect();
    const card = document.querySelector(#{document.to_json}).closest("[data-slot='card']").getBoundingClientRect();
    return Math.abs(back.left - card.left - 8) < 1 })()))
end

before.(document)
press "Tab"
expect("Tab enters the bar at Back") { soon.call { focused.() == "Back" } }
expect("the first keyboard entry shows the hint below it") { soon.call { hint_open.(document) } }
expect("the hint reads the arrow keys and \"to navigate\"") do
  text("#{document} [data-slot='astryx-component-toolbar-hint']") == "← → to navigate"
end
expect("the hint sits below Back, at its start") do
  js(%((() => { const back = document.querySelector(#{"#{document} [aria-label='Back']".to_json}).getBoundingClientRect();
    const hint = document.querySelector(#{"#{document} [data-slot='astryx-component-toolbar-hint']".to_json}).getBoundingClientRect();
    return Math.abs(hint.top - back.bottom - 8) < 1.5 && Math.abs(hint.left - Math.max(16, back.left)) < 1.5 })()))
end
press "ArrowRight"
expect("ArrowRight moves to Discard") { soon.call { focused.() == "Discard" } }
expect("an arrow closes the hint") { soon.call { !hint_open.(document) } }
press "ArrowRight"
expect("and on to Save in the end lane") { soon.call { focused.() == "Save" } }
press "ArrowRight"
expect("ArrowRight at the end wraps to Back") { soon.call { focused.() == "Back" } }
press "ArrowLeft"
expect("ArrowLeft at the start wraps to Save") { soon.call { focused.() == "Save" } }
press "Home"
expect("Home goes to Back") { soon.call { focused.() == "Back" } }
press "End"
expect("End goes to Save") { soon.call { focused.() == "Save" } }
press "ArrowDown"
expect("ArrowDown does nothing in a horizontal bar") { stays.call { focused.() == "Save" } }
expect("the stop moved with the keys") { stops.(document) == "-1,-1,0" }
press "Tab"
expect("the next Tab leaves the bar") do
  soon.call { js("!document.querySelector(#{document.to_json}).contains(document.activeElement)") }
end
before.(document)
press "Tab"
expect("Tab comes back in at Save, where the stop was left") { soon.call { focused.() == "Save" } }
expect("the hint does not come back") { stays.call { !hint_open.(document) } }

js(%(void document.querySelector(#{"#{document} [aria-label='Back']".to_json}).focus()))
js(%(void document.querySelector(#{"#{document} > [data-slot='astryx-component-toolbar-end'] button".to_json}).setAttribute("disabled", "")))
press "ArrowRight"
expect("a disabled control is passed over") { soon.call { focused.() == "Save" } }
js(%(void document.querySelector(#{"#{document} > [data-slot='astryx-component-toolbar-end'] button".to_json}).removeAttribute("disabled")))

# A text input in the start lane keeps its arrows until the caret reaches its end.
js(%(void (() => { const input = document.createElement("input"); input.id = "astryx-component-toolbar-probe-input"; input.type = "text";
  input.value = "hello"; input.setAttribute("aria-label", "Query");
  document.querySelector(#{"#{document} > [data-slot='astryx-component-toolbar-start']".to_json}).append(input);
  input.focus(); input.setSelectionRange(2, 2); })()))
press "ArrowRight"
expect("an arrow mid-line moves the input's caret, not the focus") do
  soon.call { focused.() == "Query" && js("document.activeElement.selectionStart") == 3 }
end
js("void document.activeElement.setSelectionRange(5, 5)")
press "ArrowRight"
expect("at the input's end the arrow moves on to Discard") { soon.call { focused.() == "Discard" } }
js(%(void document.getElementById("astryx-component-toolbar-probe-input").remove()))

users = "#astryx-component-toolbar-users"
click "#{users} [aria-label='Add user']"
expect("a click focuses a control without moving the stop") do
  soon.call { focused.() == "Add user" } && stops.(users) == "0,-1"
end

sizes = { sm: 44, md: 48, lg: 52 }
sizes.each do |size, height|
  expect("the #{size} bar is #{height}px tall: its controls and 8px above and below") do
    js("Math.round(document.querySelector(#{"#astryx-component-toolbar-#{size}".to_json}).closest(\"[data-slot='astryx-component-section']\").getBoundingClientRect().height)") == height
  end
end

table = "#astryx-component-toolbar-table"
expect("a bar holding a segmented control and a selector keeps one Tab stop") { soon.call { stops.(table).split(",").count("0") == 1 } }
focus "#{table} [role='radio'][aria-checked='true']"
press "ArrowRight"
expect("the segmented control keeps its arrows: Grid is chosen") do
  soon.call { focused.() == "Grid" && text("#{table} [role='radio'][aria-checked='true']") == "Grid" }
end
press "ArrowRight"
expect("and wraps inside the control, not on to the selector") { soon.call { focused.() == "List" } }
press "End"
expect("End inside the segmented control is the control's: its last segment") { soon.call { focused.() == "Grid" } }
focus "#{table} [data-slot='astryx-component-toolbar-end'] > [data-slot='button']"
press "ArrowLeft"
expect("ArrowLeft from New item moves to the selector's trigger") do
  soon.call { js("document.activeElement.id") == "astryx-component-toolbar-status" }
end
press "Home"
expect("Home on the shut selector is the selector's, as in the original: focus stays") do
  stays.call { js("document.activeElement.id") == "astryx-component-toolbar-status" }
end
press "ArrowRight"
press "Home"
expect("Home from New item goes to the bar's first control, the first segment") { soon.call { focused.() == "List" } }
focus "#{table} [data-slot='astryx-component-toolbar-end'] > [data-slot='button']"
press "End"
expect("End stays on New item, the bar's last control") { stays.call { focused.() == "New item" } }
expect("the stop follows: one tabindex=0 in the bar") { stops.(table).split(",").count("0") == 1 }

vertical = "#astryx-component-toolbar-vertical"
expect("a vertical bar says so") { attr(vertical, "aria-orientation") == "vertical" }
focus "#{vertical} [aria-label='Bold']"
press "ArrowDown"
expect("ArrowDown moves to Italic") { soon.call { focused.() == "Italic" } }
press "ArrowUp"
press "ArrowUp"
expect("ArrowUp wraps from Bold to Clear formatting") { soon.call { focused.() == "Clear formatting" } }
press "ArrowRight"
expect("ArrowRight does nothing in a vertical bar") { stays.call { focused.() == "Clear formatting" } }
js(%(void document.getElementById("astryx-component-toolbar-probe-before")?.remove()))
