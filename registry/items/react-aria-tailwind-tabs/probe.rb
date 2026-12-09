# frozen_string_literal: true

# The selected pill is the tab list's own ::after, anchored to the active
# trigger: it slides and resizes from tab to tab over 150 ms and moves at
# once under reduced motion, as the original's does. Motion is switched on
# for the first steps: the run reduces it otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "no-preference" } ])

list = '[aria-label="History of Ancient Rome"]'
pill = ->(property, at = list) { js(%(getComputedStyle(document.querySelector('#{at}'), "::after").#{property})) }
place = ->(property, at = list) { pill.(property, at).to_f }
tab = ->(value, property, at = list) { js(%(document.querySelector('#{at} [data-value="#{value}"]').#{property})).to_f }
moving = ->(at = list) { js(%(document.querySelector('#{at}').getAnimations({ subtree: true }).filter((a) => a.effect && a.effect.pseudoElement === "::after").length)).to_i }
token = ->(name) { js(%((() => { const d = document.createElement("div"); d.style.color = "var(--#{name})"; document.body.append(d); const c = getComputedStyle(d).color; d.remove(); return c })())) }
on = lambda do |value, at = list|
  (place.("left", at) - tab.(value, "offsetLeft", at)).abs < 1 && (place.("top", at) - tab.(value, "offsetTop", at)).abs < 1 &&
    (place.("width", at) - tab.(value, "offsetWidth", at)).abs < 1 && (place.("height", at) - tab.(value, "offsetHeight", at)).abs < 1
end
# A press that reads what follows at once: the click step rests after it
# longer than the 150 ms slide.
press_now = lambda do |value|
  x, y = js(%((() => { const b = document.querySelector('#{list} [data-value="#{value}"]').getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.click(x: x, y: y, wait: 0)
end

expect("no tab holds an indicator element") { count('[data-slot="tabs-trigger"] > span[aria-hidden="true"]').zero? }
expect("the pill sits on Founding of Rome, at its size") { on.("founding") }
expect("the pill is the foreground colour, the trigger itself stays clear") do
  pill.("backgroundColor") == token.("foreground") && js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).backgroundColor)) == "rgba(0, 0, 0, 0)"
end
expect("the selected label is the background colour over it") { js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).color)) == token.("background") }

press_now.("republic")
sleep 0.06
left = place.("left")
width = place.("width")
note "the pill's left edge and width 60 ms into the slide, against Founding of Rome's and Republic's", [ left, width, tab.("founding", "offsetLeft"), tab.("founding", "offsetWidth"), tab.("republic", "offsetLeft"), tab.("republic", "offsetWidth") ]
expect("the pill is on its way from Founding of Rome to Republic") { left > tab.("founding", "offsetLeft") + 2 && left < tab.("republic", "offsetLeft") - 2 }
expect("and resizing between their widths") do
  narrow, wide = [ tab.("founding", "offsetWidth"), tab.("republic", "offsetWidth") ].minmax
  width > narrow + 1 && width < wide - 1
end
expect("the browser's own transition carries it") { moving.().positive? }
wait 0.4
expect("the pill comes to rest on Republic, at its size") { on.("republic") }
expect("Republic's label is the background colour, Founding of Rome's the foreground") do
  js(%(getComputedStyle(document.querySelector('#{list} [data-value="republic"]')).color)) == token.("background") &&
    js(%(getComputedStyle(document.querySelector('#{list} [data-value="founding"]')).color)) == token.("foreground")
end
expect("only the Republic panel shows") { visible?(text: "Alea jacta est.") && !visible?(text: "Arma virumque cano, Troiae qui primus ab oris.") }

# Keyboard: an arrow moves the selection and the pill follows it.
focus "#{list} [aria-selected=\"true\"]"
press "ArrowLeft"
wait 0.4
expect("ArrowLeft selects Monarchy and the pill rests on it") { attr("#{list} [aria-selected=\"true\"]", "data-value") == "monarchy" && on.("monarchy") }

# Under reduced motion the pill moves at once.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "reduce" } ])
press_now.("founding")
sleep 0.03
expect("under reduced motion the pill is on Founding of Rome at once") { on.("founding") && moving.().zero? }

# The vertical tabs: the pill moves down the list and takes each tab's width.
vlist = '[aria-label="Contacts"]'
expect("the vertical pill starts on Jane") { on.("jane", vlist) }
click text: "Ines"
wait 0.3
expect("the vertical pill rests on Ines, at its size") { on.("ines", vlist) }

# A disabled selected tab: a light grey pill under a background-coloured label.
locked = '[aria-label="Plan (locked)"]'
expect("the locked plan's pill sits on Archived") { on.("archived", locked) }
expect("and is a pale grey, neither the foreground nor clear") do
  colour = pill.("backgroundColor", locked)
  note "the disabled selected pill", colour
  colour != token.("foreground") && colour != "rgba(0, 0, 0, 0)"
end
expect("Archived's label is the background colour") { js(%(getComputedStyle(document.querySelector('#{locked} [data-value="archived"]')).color)) == token.("background") }
