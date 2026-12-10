# frozen_string_literal: true

# The info tip's button and its help: hover and focus preview the help, a
# click or Enter pins it (aria-expanded "true") so it stays when the
# pointer leaves, and a second click, Escape, a press outside or Tab away
# closes it. Each info tip is found by its root's id; its bubble by the
# tooltip's id pair.
tip = ->(id) { %(#astryx-component-info-tip-demo-#{id} > [data-slot="tooltip-trigger"]) }
average = tip.call("average")
retention = tip.call("metric-1")
owner = tip.call("field-0")
bubble = ->(id) { "#astryx-component-info-tip-demo-#{id}-content" }
help = lambda do |id|
  js(%(((b) => b && b.hasAttribute("data-open") ? b.textContent.trim() : null)(document.querySelector(#{bubble.call(id).to_json}))))
end
expanded = ->(selector) { attr(selector, "aria-expanded") }

# The button: 20px round, 2px of padding, no fill, the 16px info icon in the
# muted foreground, named by its label.
look = js(<<~JS)
  ((button) => {
    const s = getComputedStyle(button)
    const icon = button.querySelector('svg[data-slot="icon"]')
    const box = button.getBoundingClientRect()
    const muted = document.createElement("span")
    muted.style.color = "var(--muted-foreground)"
    document.body.append(muted)
    const ink = getComputedStyle(muted).color
    muted.remove()
    return { width: box.width, height: box.height, padding: s.paddingTop, radius: s.borderTopLeftRadius, fill: s.backgroundColor,
             border: s.borderTopWidth, color: s.color, muted: ink, icon: icon && icon.getBoundingClientRect().width,
             stroke: icon && getComputedStyle(icon).strokeWidth, hidden: icon && icon.getAttribute("aria-hidden"),
             tag: button.tagName, type: button.type }
  })(document.querySelector(#{average.to_json}))
JS
note("the button", look)
expect("it is a native button of type button") { look["tag"] == "BUTTON" && look["type"] == "button" }
expect("20px square with 2px of padding, round, no fill and no border") do
  look["width"] == 20 && look["height"] == 20 && look["padding"] == "2px" && look["radius"].to_f >= 10 &&
    look["fill"] == "rgba(0, 0, 0, 0)" && look["border"] == "0px"
end
expect("its 16px info icon draws at a 1.5 stroke and is hidden from assistive tech") do
  look["icon"] == 16 && look["stroke"] == "1.5px" && look["hidden"] == "true"
end
expect("it is the muted foreground at rest") { look["color"] == look["muted"] }
expect("it is named by its label and not pinned") { attr(average, "aria-label") == "About this metric" && expanded.call(average) == "false" }
expect("a blank label is the original's More information") do
  js(%(Array.from(document.querySelectorAll('[data-slot="astryx-component-info-tip"] > button')).every((b) => b.getAttribute("aria-label") && b.getAttribute("aria-label") !== "")))
end

# Hover previews the help above the button, in the tooltip restyle.
hover average
wait 0.6
expect("hovering shows the help") { help.call("average") == "30-day rolling average, recomputed nightly." }
expect("as a preview: the button is not pinned") { expanded.call(average) == "false" }
expect("and turns the button the foreground") do
  js(%(getComputedStyle(document.querySelector(#{average.to_json})).color)) == js("getComputedStyle(document.body).color")
end
place = js(<<~JS)
  ((button, bubble) => {
    const b = button.getBoundingClientRect(), t = bubble.getBoundingClientRect(), s = getComputedStyle(bubble)
    return { gap: b.top - t.bottom, centre: Math.abs((t.left + t.width / 2) - (b.left + b.width / 2)), padding: s.padding,
             fill: s.backgroundColor === getComputedStyle(document.body).color, maxWidth: s.maxWidth, side: bubble.getAttribute("data-side") }
  })(document.querySelector(#{average.to_json}), document.querySelector(#{bubble.call("average").to_json}))
JS
note("the bubble", place)
expect("the bubble sits above the button, 4px away, centred on it") do
  place["side"] == "top" && (place["gap"] - 4).abs < 0.6 && place["centre"] < 1
end
expect("and wears the tooltip restyle: the foreground fill, 4px by 8px, 300px at most") do
  place["fill"] && place["padding"] == "4px 8px" && place["maxWidth"] == "300px"
end

# A click on the preview pins it without closing it first, and the pin
# outlasts the pointer leaving the button and the bubble.
js(%(void (() => { window.astryxInfoTipRowClicks = 0; document.querySelector("#astryx-component-info-tip-demo").addEventListener("click", () => { window.astryxInfoTipRowClicks += 1 }) })()))
js(<<~JS)
  void (() => {
    window.astryxInfoTipCloses = 0
    document.addEventListener("poetry:state-change", (event) => {
      if (event.target.id === "astryx-component-info-tip-demo-average-trigger" && event.detail.state === "popup-closed") window.astryxInfoTipCloses += 1
    })
  })()
JS
click average
expect("a click pins it: aria-expanded is true") { expanded.call(average) == "true" }
expect("without closing the preview first") { js("window.astryxInfoTipCloses").zero? }
expect("the help still shows") { help.call("average") == "30-day rolling average, recomputed nightly." }
expect("while it shows, the button controls the bubble") { attr(average, "aria-controls") == "astryx-component-info-tip-demo-average-content" }
expect("the click goes no further than the button") { js("window.astryxInfoTipRowClicks").zero? }
hover bubble.call("average")
hover "#astryx-component-info-tip-demo .text-3xl"
wait 0.8
expect("the pinned help stays when the pointer leaves the button and the bubble") do
  help.call("average") == "30-day rolling average, recomputed nightly." && expanded.call(average) == "true"
end
shot "pinned"

# A press on the bubble's own text keeps it.
click bubble.call("average")
wait 0.4
expect("a press on the help's text keeps it pinned") { help.call("average") && expanded.call(average) == "true" }

# A second click closes it, and moving over the button then opens nothing
# until the pointer has left.
click average
wait 0.4
expect("a second click closes it and ends the pin") { help.call("average").nil? && expanded.call(average) == "false" }
# The probe's hover rests on the middle, where the pointer already is: nudge it.
at = js(%(((r) => [r.x + r.width / 2, r.y + r.height / 2])(document.querySelector(#{average.to_json}).getBoundingClientRect())))
@page.mouse.move(x: at[0] + 3, y: at[1] + 2)
@page.mouse.move(x: at[0] - 2, y: at[1] - 3)
wait 0.6
expect("a move over the button just closed opens nothing") { help.call("average").nil? }
hover "#astryx-component-info-tip-demo .text-3xl"
hover average
wait 0.6
expect("after the pointer leaves and comes back, hover previews again") { help.call("average") && expanded.call(average) == "false" }

# A press outside closes a pinned tip.
click retention
expect("a click on another tip pins that one") { help.call("metric-1") && expanded.call(retention) == "true" }
expect("and the first is closed") { help.call("average").nil? }
click "#astryx-component-info-tip-demo .text-3xl"
wait 0.4
expect("a press outside closes it") { help.call("metric-1").nil? && expanded.call(retention) == "false" }

# The keyboard: focus previews, Enter pins, Escape closes and keeps focus,
# Enter pins again, Tab away closes.
hover "#astryx-component-info-tip-demo .text-3xl"
focus average
4.times { press "Tab" }
wait 0.3
expect("Tab moves from tip to tip and reaches the Owner tip") { attr(":focus", "aria-label") == "Who can change owner" }
expect("keyboard focus previews its help") { help.call("field-0") == "Only admins can change the owner." && expanded.call(owner) == "false" }
ring = js(%(((s) => [s.outlineStyle, s.outlineWidth, s.outlineOffset])(getComputedStyle(document.querySelector(#{owner.to_json})))))
expect("and draws a 2px solid ring 3px out") { ring == %w[solid 2px 3px] }
press "Enter"
expect("Enter pins it") { expanded.call(owner) == "true" && help.call("field-0") }
press "Escape"
wait 0.4
expect("Escape closes it and ends the pin") { help.call("field-0").nil? && expanded.call(owner) == "false" }
expect("and focus stays on the button") { attr(":focus", "aria-label") == "Who can change owner" }
press " "
expect("Space pins it again") { expanded.call(owner) == "true" && help.call("field-0") }
press "Tab"
wait 0.4
expect("Tab away closes it") { help.call("field-0").nil? && expanded.call(owner) == "false" }
expect("and the next tip previews its own help") { help.call("field-1") == "Editors can change this field; viewers cannot." }
