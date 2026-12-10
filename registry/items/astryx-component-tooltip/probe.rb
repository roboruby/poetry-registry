# frozen_string_literal: true

# Hover and focus each open a trigger's bubble, the bubble wears the
# original's box, and Escape closes it. The demo holds its first bubble
# open for the picture, so each check reads the bubble the trigger names.
bubble = lambda do |trigger_js|
  %(((t) => { const id = t && t.getAttribute("aria-describedby"); return id ? document.getElementById(id) : null })(#{trigger_js}))
end
by_text = ->(label) { %(Array.from(document.querySelectorAll('[data-slot="tooltip-trigger"]')).find((e) => e.textContent.trim() === #{label.inspect})) }
save = by_text.call("Save")
delete = by_text.call("Delete")
privacy = %(Array.from(document.querySelectorAll('[data-slot="tooltip-trigger"]')).find((e) => e.textContent.trim() === "privacy policy"))
words = ->(trigger_js) { js(%(((b) => b && b.hasAttribute("data-open") ? b.textContent.trim() : null)(#{bubble.call(trigger_js)}))) }
style = <<~JS
  ((el) => {
    const s = getComputedStyle(el)
    const probe = document.createElement("div")
    probe.style.borderTopLeftRadius = "var(--radius-xl)"
    document.body.append(probe)
    const radius = getComputedStyle(probe).borderTopLeftRadius
    probe.remove()
    const arrow = el.querySelector('[data-slot="tooltip-arrow"]')
    return [s.borderTopLeftRadius === radius, s.paddingTop, s.paddingLeft, s.maxWidth, arrow ? getComputedStyle(arrow).display : "none", s.backgroundColor === getComputedStyle(document.body).color, s.color === getComputedStyle(document.body).backgroundColor].join("|")
  })(#{bubble.call(save)})
JS

hover text: "Save"
wait 0.8
expect("hovering a trigger opens its bubble") { words.call(save) == "Save your changes" }
radius, pad_y, pad_x, max, arrow, fill, ink = js(style).split("|")
expect("the bubble's corner is the theme's xl radius") { radius == "true" }
expect("and 4px by 8px of padding") { pad_y == "4px" && pad_x == "8px" }
expect("and a 300px maximum width") { max == "300px" }
expect("and no arrow") { arrow == "none" }
expect("and the foreground fill with the background as its text") { fill == "true" && ink == "true" }
press "Escape"
wait 0.5
expect("Escape closes it") { words.call(save).nil? }

focus text: "Delete"
wait 0.5
expect("focusing a trigger opens its bubble") { words.call(delete) == "Delete permanently" }
press "Escape"
wait 0.5
expect("Escape closes it again") { words.call(delete).nil? }

js(%(void (#{privacy}).focus()))
wait 0.5
expect("a text trigger takes focus and opens its bubble") { words.call(privacy) == "Your data is encrypted and never shared" }
expect("and wears a dashed underline") { js(%(getComputedStyle(#{privacy}).textDecorationStyle)) == "dashed" }
