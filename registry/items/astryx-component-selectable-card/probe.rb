# frozen_string_literal: true

# A click on a card's body toggles its checkbox, the change event and the
# posted value follow; a nested button or link acts alone; Space and Enter
# toggle with keyboard focus and the ring is drawn on the card; a disabled
# card keeps its tab stop and takes no click, Space or Enter; a radio stays
# selected on a second click; selected cards ring in the accent or their hue
# on top of their elevation.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
input = ->(id) { "#astryx-component-selectable-card-#{id} .astryx-component-selectable-card-input" }
card = ->(id) { "#astryx-component-selectable-card-#{id} [data-slot='card']" }
checked = ->(id) { js(%(document.querySelector(#{input.(id).to_json}).checked)) == true }
style = lambda do |sel, prop|
  js(%(((s) => s.getPropertyValue(#{prop.to_json}) || s[#{prop.to_json}])(getComputedStyle(document.querySelector(#{sel.to_json}))))).to_s.strip
end
posted = ->(form, key) { js(%(new FormData(document.getElementById(#{"astryx-component-selectable-card-#{form}-form".to_json})).getAll(#{key.to_json}).join(","))) }

# Hold submits and links, and record what the cards tell the page.
js(<<~JS)
  (() => {
  window.__changes = []
  window.__native = 0
  window.__clicks = { preview: 0, terms: 0 }
  document.addEventListener("submit", (event) => event.preventDefault(), true)
  document.addEventListener("click", (event) => {
    const t = event.target
    if (t.closest("#astryx-component-selectable-card-preview")) window.__clicks.preview += 1
    if (t.closest("#astryx-component-selectable-card-terms")) window.__clicks.terms += 1
    if (t.closest("a[href]")) event.preventDefault()
  }, true)
  document.addEventListener("community--astryx-component-selectable-card:change", (event) => {
    window.__changes.push(event.detail)
  })
  document.addEventListener("change", () => { window.__native += 1 })
  })()
JS
changes = -> { js("JSON.stringify(window.__changes)") }
reset = -> { js("void (window.__changes = [], window.__native = 0)") }

expect("each card's input is a checkbox named by its label, with no role on the surface") do
  js(%(((i, c) => [i.type, i.getAttribute("aria-label"), c.hasAttribute("role"), c.hasAttribute("tabindex")].join("|"))(document.querySelector(#{input.("storage").to_json}), document.querySelector(#{card.("storage").to_json})))) == "checkbox|Extra storage|false|false"
end
expect("Daily backups renders selected and posts with the form") { checked.("backups") && posted.("addons", "addons[]") == "backups" }
primary = js(%((() => { const probe = document.createElement("span"); probe.style.color = "var(--primary)"; document.body.append(probe); const color = getComputedStyle(probe).color; probe.remove(); return color })()))
expect("a selected card rings in the accent inside its border") do
  style.(card.("backups"), "boxShadow").include?("inset") && style.(card.("backups"), "borderTopColor") == primary
end
expect("an unselected card draws no ring") { !style.(card.("storage"), "boxShadow").include?("inset") }

# A click on the body toggles the card.
click text: "100 GB more space"
expect("a click on a card's text selects it") { soon.call { checked.("storage") } }
expect("and dispatches the change with its selection and value") { soon.call { changes.call == %([{"selected":true,"value":"storage"}]) } }
expect("and the native change still fires") { js("window.__native").to_i == 1 }
expect("the posted value follows") { posted.("addons", "addons[]") == "storage,backups" }
click text: "Kept for 30 days"
expect("a second card's click deselects it") { soon.call { !checked.("backups") } }
expect("the posted value follows the deselection") { posted.("addons", "addons[]") == "storage" }
expect("the deselection dispatches selected: false") { soon.call { changes.call.include?(%({"selected":false,"value":"backups"})) } }

# Nested controls act on their own.
reset.call
click "#astryx-component-selectable-card-preview"
expect("a click on the nested button runs the button") { soon.call { js("window.__clicks.preview").to_i == 1 } }
expect("and does not toggle the card") { stays.call { !checked.("analytics") && changes.call == "[]" } }
click "#astryx-component-selectable-card-terms"
expect("a click on the nested link follows the link only") { soon.call { js("window.__clicks.terms").to_i == 1 } }
expect("and does not toggle the card") { stays.call { !checked.("analytics") } }
click text: "Dashboards for traffic and conversions."
expect("a click beside the nested controls still toggles the card") { soon.call { checked.("analytics") } }

# Keyboard: Tab reaches the input, Space and Enter toggle.
js(%(void document.querySelector(#{input.("storage").to_json}).scrollIntoView({ block: "center" })))
wait 0.2
focus input.("storage")
press "Tab"
expect("Tab moves to the next card's input") { js("document.activeElement.getAttribute('aria-label')") == "Priority support" }
expect("a focused input draws the ring on its card") do
  soon.call { style.(card.("support"), "outlineStyle") == "solid" && style.(card.("support"), "outlineWidth") == "2px" }
end
reset.call
press " "
expect("Space selects the focused card") { soon.call { checked.("support") } }
press "Enter"
expect("Enter deselects it") { soon.call { !checked.("support") } }
expect("each key dispatched one change, and one native change") do
  soon.call { js("window.__changes.length").to_i == 2 && js("window.__native").to_i == 2 }
end
press "Enter"
expect("Enter selects it again") { soon.call { checked.("support") } }

# Disabled cards: a tab stop, dimmed, and inert.
seats = input.("seats")
expect("a disabled card keeps its tab stop and is marked aria-disabled") do
  js(%(((i) => [i.tabIndex, i.getAttribute("aria-disabled"), i.disabled].join("|"))(document.querySelector(#{seats.to_json})))) == "0|true|false"
end
expect("a disabled card is half strength with the default cursor") do
  style.(card.("seats"), "opacity") == "0.5" && style.(card.("seats"), "cursor") == "default"
end
reset.call
click text: "Team seats are unavailable"
expect("a click on a disabled card does not select it") { stays.call { !checked.("seats") && changes.call == "[]" } }
click text: "Audit log is included"
expect("a click on a disabled selected card does not deselect it") { stays.call { checked.("audit") } }
js(%(void document.querySelector(#{seats.to_json}).scrollIntoView({ block: "center" })))
wait 0.2
focus seats
press " "
expect("Space on a disabled card does nothing") { stays.call { !checked.("seats") } }
press "Enter"
expect("Enter on a disabled card does nothing") { stays.call { !checked.("seats") && changes.call == "[]" } }

# A radio pair sharing a name.
expect("a radio card renders as a radio, Yearly chosen") do
  js(%(document.querySelector(#{input.("monthly").to_json}).type)) == "radio" && posted.("plan", "plan") == "yearly"
end
reset.call
click text: "$12 a month"
expect("a click chooses Monthly and unchooses Yearly") { soon.call { checked.("monthly") && !checked.("yearly") } }
expect("the plan posts monthly") { posted.("plan", "plan") == "monthly" }
click text: "$12 a month"
expect("a second click leaves the radio selected") { stays.call { checked.("monthly") } }
expect("and dispatches nothing more") { changes.call == %([{"selected":true,"value":"monthly"}]) }
focus input.("monthly")
press "Enter"
expect("Enter on a chosen radio keeps it chosen") { stays.call { checked.("monthly") && posted.("plan", "plan") == "monthly" } }

# Rings: a palette card in its hue, an elevated card keeps its shadow.
expect("a palette card rings in its own hue") do
  style.(card.("react"), "boxShadow").start_with?("rgb(0, 100, 224) 0px 0px 0px 2px inset")
end
expect("a selected elevated card keeps its shadow under the ring") do
  shadow = style.(card.("digest"), "boxShadow")
  shadow.include?("inset") && shadow.scan("px").size > 8
end

# Hover paints the overlay where the device hovers; this run's does.
hover card.("storage")
wait 0.4
hovering = js(%(matchMedia("(hover: hover)").matches))
overlay = style.(card.("storage"), "--astryx-component-selectable-card-overlay")
expect("hover tints the card only under (hover: hover)") { hovering ? overlay.include?("5%") : overlay == "transparent" }
hover card.("seats")
wait 0.4
expect("a disabled card paints no hover") { style.(card.("seats"), "--astryx-component-selectable-card-overlay") == "transparent" }
note("hover media", hovering)

# At padding 0 the content fills the card: its height is the card's.
expect("a card at no padding has its content fill the card's height") do
  soon.call do
    js(%(((c, k) => Math.abs(c.getBoundingClientRect().height - k.getBoundingClientRect().height) <= 2 && k.getBoundingClientRect().height > 100)(document.querySelector(#{card.("bleed").to_json}), document.querySelector(#{(card.("bleed") + " [data-slot='card-content']").to_json})))) == true
  end
end
shot("selectable-card-bleed")
