# frozen_string_literal: true

# The button groups the demo shows: their names, their one Tab stop and the
# arrow keys along each orientation, the joined corners and the dividers,
# the tooltip's trigger as a member, the raised group, and a disabled group
# that Tab still reaches and whose buttons do nothing. Each group is found
# by its id.
group = ->(id) { "#astryx-component-button-group-demo-#{id}" }
stops = ->(id) { js("Array.from(document.querySelector(#{group.(id).to_json}).querySelectorAll('button'), (b) => b.getAttribute('tabindex'))") }
focused = -> { js("((e) => e ? (e.getAttribute('aria-label') || e.innerText || '').trim() : null)(document.activeElement)") }
swatch = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("span")
      probe.style.setProperty(#{property.to_json}, #{value.to_json})
      document.body.append(probe)
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json})
      probe.remove()
      return answer
    })()
  JS
end
# Each member's corners (top-left, top-right, bottom-right, bottom-left)
# and its leading line (left, or top in a column): width and colour.
members = lambda do |id|
  js(<<~JS)
    Array.from(document.querySelector(#{group.(id).to_json}).querySelectorAll("button"), (button) => {
      const s = getComputedStyle(button), box = button.getBoundingClientRect()
      const column = button.closest("[data-orientation]").dataset.orientation === "vertical"
      return {
        corners: [s.borderTopLeftRadius, s.borderTopRightRadius, s.borderBottomRightRadius, s.borderBottomLeftRadius],
        line: column ? [s.borderTopWidth, s.borderTopColor] : [s.borderLeftWidth, s.borderLeftColor],
        width: box.width, height: box.height, opacity: s.opacity, top: box.top, left: box.left
      }
    })
  JS
end
inner = swatch.("border-top-left-radius", "var(--radius-md)")
border = swatch.("color", "var(--border)")
on_primary = swatch.("color", "var(--primary-foreground)")
note("the inner radius", inner)

# Names.
expect("every group is role=group, named by its label") do
  { "clipboard" => "Clipboard actions", "save" => "Save options", "layers" => "Layer order", "zoom" => "Zoom controls",
    "history" => "History", "disabled" => "Text editing actions" }.all? do |id, name|
    attr(group.(id), "role") == "group" && attr(group.(id), "aria-label") == name
  end
end

# One Tab stop: Tab lands on the first member, the arrows move focus and
# the stop and wrap, Home and End go to the ends, Tab leaves.
js("document.activeElement && document.activeElement.blur()")
press "Tab"
expect("Tab enters the clipboard group on its first member, Copy") { focused.() == "Copy" }
expect("one member holds the stop") { stops.("clipboard") == %w[0 -1 -1] }
press "ArrowRight"
expect("ArrowRight moves focus and the stop to Cut") { focused.() == "Cut" && stops.("clipboard") == %w[-1 0 -1] }
press "ArrowRight"
press "ArrowRight"
expect("ArrowRight past Paste wraps to Copy") { focused.() == "Copy" }
press "ArrowLeft"
expect("ArrowLeft from Copy wraps to Paste") { focused.() == "Paste" && stops.("clipboard") == %w[-1 -1 0] }
press "Home"
expect("Home goes to Copy") { focused.() == "Copy" }
press "End"
expect("End goes to Paste") { focused.() == "Paste" }
press "ArrowDown"
expect("a row ignores ArrowDown") { focused.() == "Paste" }
press "Tab"
expect("Tab leaves the group for the next, landing on Save") { focused.() == "Save" }
@page.keyboard.hold(:Shift) { @page.keyboard.type(:Tab) }
wait 0.2
expect("Shift+Tab comes back to the member that holds the stop, Paste") { focused.() == "Paste" }

# Under dir="rtl" Left and Right swap.
js(%(document.querySelector(#{group.("clipboard").to_json}).setAttribute("dir", "rtl")))
press "Home"
press "ArrowLeft"
expect("under dir=rtl ArrowLeft moves to the next member") { focused.() == "Cut" }
js(%(document.querySelector(#{group.("clipboard").to_json}).removeAttribute("dir")))
press "Home"

# The look of a row: square inside, the inner radius at the ends, a 1px
# line in the border colour before every member after the first.
row = members.("clipboard")
note("the clipboard group", row.map { _1.slice("corners", "line") })
expect("the first member's leading corners are the inner radius, its trailing ones square") { row[0]["corners"] == [ inner, "0px", "0px", inner ] }
expect("the middle member is square") { row[1]["corners"] == %w[0px 0px 0px 0px] }
expect("the last member's trailing corners are the inner radius, its leading ones square") { row[2]["corners"] == [ "0px", inner, inner, "0px" ] }
expect("the outer corners are 8px") { inner == "8px" }
expect("the first member draws no line; the others a 1px line in the border colour") do
  row[0]["line"][0] == "0px" && row[1..].all? { _1["line"] == [ "1px", border ] }
end
expect("the members touch, one row 32px tall") do
  row.each_cons(2).all? { |a, b| (b["left"] - (a["left"] + a["width"])).abs < 0.5 } && row.all? { (_1["height"] - 32).abs < 0.5 }
end

# The split button: the chevron is a tooltip's trigger and still a member.
split = members.("save")
expect("the chevron, a tooltip's trigger, wears the button restyle: 32px square") { (split[1]["width"] - 32).abs < 0.5 && (split[1]["height"] - 32).abs < 0.5 }
expect("and joins the group: square inside, the inner radius outside") do
  split[0]["corners"] == [ inner, "0px", "0px", inner ] && split[1]["corners"] == [ "0px", inner, inner, "0px" ]
end
expect("on the primary fill the line is the primary's text colour") { split[1]["line"] == [ "1px", on_primary ] }
focus "#{group.("save")} > button"
press "ArrowRight"
wait 0.3
trigger_id = js(%(document.activeElement.id))
expect("ArrowRight reaches the chevron") { focused.() == "Save options" }
expect("whose tooltip opens on focus") do
  js(%(((b) => b && b.hasAttribute("data-open") ? b.textContent.trim() : null)(document.getElementById(#{trigger_id.sub(/-trigger\z/, "-content").to_json})))) == "More ways to save"
end
press "ArrowRight"
expect("and ArrowRight wraps back to Save") { focused.() == "Save" }

# A column: the vertical arrows, square inside, a line on top of each
# member after the first, every member as wide as the widest.
focus "#{group.("layers")} > button"
press "ArrowDown"
expect("in a column ArrowDown moves to Bring forward") { focused.() == "Bring forward" }
press "ArrowUp"
expect("and ArrowUp back to Bring to front") { focused.() == "Bring to front" }
press "ArrowRight"
expect("a column ignores ArrowRight") { focused.() == "Bring to front" }
column = members.("layers")
expect("the column's top corners and bottom corners are the inner radius, the rest square") do
  column[0]["corners"] == [ inner, inner, "0px", "0px" ] && column[1]["corners"] == %w[0px 0px 0px 0px] &&
    column[2]["corners"] == [ "0px", "0px", inner, inner ]
end
expect("each member after the first draws a 1px line on top") { column[0]["line"][0] == "0px" && column[1..].all? { _1["line"] == [ "1px", border ] } }
expect("every member is as wide as the widest") { column.map { _1["width"] }.uniq.size == 1 }

# The raised group: one shadow under the whole group, round its corners.
lift = js(%(((s) => [s.boxShadow, s.borderTopLeftRadius])(getComputedStyle(document.querySelector(#{group.("zoom").to_json})))))
flat = js(%(getComputedStyle(document.querySelector(#{group.("clipboard").to_json})).boxShadow))
note("the raised group", lift)
expect("elevation: :med puts a two-layer shadow under the group, at the inner radius") do
  lift[0].include?("12px") && lift[0].scan("rgba").size == 2 && lift[1] == inner
end
expect("a group without elevation has none") { flat == "none" }
expect("the raised group's members carry no shadow of their own") do
  js(%(Array.from(document.querySelectorAll(#{"#{group.("zoom")} button".to_json}), (b) => getComputedStyle(b).boxShadow).every((s) => s === "none")))
end

# The small group: each button takes size: :sm.
expect("the small group's buttons are 28px tall") { members.("history").all? { (_1["height"] - 28).abs < 0.5 } }

# Disabled: dimmed, aria-disabled, still one Tab stop, and nothing acts.
expect("the disabled group says so, and each member is aria-disabled") do
  attr(group.("disabled"), "aria-disabled") == "true" &&
    js(%(Array.from(document.querySelectorAll(#{"#{group.("disabled")} button".to_json})).every((b) => b.getAttribute("aria-disabled") === "true" && !b.disabled)))
end
expect("its members are at half strength") { members.("disabled").all? { _1["opacity"] == "0.5" } }
js(<<~JS)
  void (() => {
    window.astryxButtonGroupClicks = 0
    document.querySelectorAll(#{"#{group.("disabled")} button".to_json}).forEach((b) => b.addEventListener("click", () => { window.astryxButtonGroupClicks += 1 }))
  })()
JS
click "#{group.("disabled")} > button:nth-of-type(2)"
expect("a click on a disabled member does nothing") { js("window.astryxButtonGroupClicks").zero? }
focus "#{group.("history")} > button"
press "Tab"
expect("Tab still reaches the disabled group, on its first member") { focused.() == "Copy" && attr(":focus", "aria-disabled") == "true" }
expect("which holds the group's one stop") { stops.("disabled") == %w[0 -1 -1] }
press "Enter"
press " "
expect("Enter and Space on it do nothing") { js("window.astryxButtonGroupClicks").zero? }
press "ArrowRight"
expect("the arrows find no enabled member and stay") { focused.() == "Copy" }
shot "disabled-focus"

# A morph puts the server's attributes back; the controller places the
# stop again. A member that arrives takes no stop of its own.
js(<<~JS)
  void (() => {
    const root = document.querySelector(#{group.("clipboard").to_json})
    root.querySelectorAll("button").forEach((b) => b.removeAttribute("tabindex"))
    root.dispatchEvent(new Event("turbo:morph-element", { bubbles: true }))
  })()
JS
wait 0.2
expect("after a morph strips the stops, one member holds the stop again") { stops.("clipboard") == %w[0 -1 -1] }
js(<<~JS)
  void (() => {
    const root = document.querySelector(#{group.("clipboard").to_json})
    const extra = root.querySelector("button").cloneNode(true)
    extra.removeAttribute("tabindex")
    root.append(extra)
  })()
JS
wait 0.2
expect("a member added later takes tabindex -1") { stops.("clipboard") == %w[0 -1 -1 -1] }
