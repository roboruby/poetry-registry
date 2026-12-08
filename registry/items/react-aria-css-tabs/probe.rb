# The bar slides to the chosen tab, the panels crossfade, and with the
# restyle's controller the panel area eases to the new panel's height.
# Motion is switched on for these steps: the run reduces it otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])

list = '[aria-label="History of Ancient Rome"]'
tabs = %(document.querySelector('#{list}').closest('[data-slot="tabs"]'))
bar = ->(property, at = list) { js(%(getComputedStyle(document.querySelector('#{at}'), "::after").#{property})).to_f }
moving = -> { js(%(document.querySelector('#{list}').getAnimations({ subtree: true }).filter((a) => a.effect && a.effect.pseudoElement === "::after").length)).to_i }
tab = ->(name) { js(%(Array.from(document.querySelectorAll('#{list} [role="tab"]')).find((t) => t.textContent.trim() === #{name.to_json}).offsetLeft)).to_f }
# A press that reads what follows at once: the click step rests 200 ms after
# it, as long as the bar's whole slide.
press_now = lambda do |name|
  x, y = js(%((() => { const t = Array.from(document.querySelectorAll('[role="tab"]')).find((e) => e.textContent.trim() === #{name.to_json}); const b = t.getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.click(x: x, y: y, wait: 0)
end

expect("the bar starts under Founding of Rome") { bar.("left").abs < 1 }

press_now.("Republic")
sleep 0.06
expect("the bar is on its way, between the two tabs") { bar.("left") > 2 && bar.("left") < tab.("Republic") - 2 }
expect("the browser's own transition carries it") { moving.().positive? }
expect("the new panel fades in") { js(%(getComputedStyle(#{tabs}.querySelector('[data-slot="tabs-content"]:not([data-hidden])')).opacity)).to_f < 1 }
wait 0.5
expect("the bar comes to rest under Republic") { (bar.("left") - tab.("Republic")).abs < 1 && (bar.("width") - js(%(document.querySelector('#{list} [data-value="republic"]').offsetWidth)).to_f).abs < 1 }
expect("only the Republic panel shows") { visible?(text: "Alea jacta est.") && !visible?(text: "Arma virumque cano, Troiae qui primus ab oris.") }

# The panel area eases between heights: Monarchy's two paragraphs are taller.
before = js("#{tabs}.getBoundingClientRect().height").to_f
press_now.("Monarchy")
sleep 0.12
during = js("#{tabs}.getBoundingClientRect().height").to_f
wait 0.6
after = js("#{tabs}.getBoundingClientRect().height").to_f
note "tabs heights before, during and after", [ before, during, after ]
expect("the tabs grow to Monarchy's height over time, not at once") { after > before + 10 && during > before + 1 && during < after - 1 }

# Keyboard: an arrow moves the selection and the bar follows it.
focus "#{list} [aria-selected=\"true\"]"
press "ArrowRight"
wait 0.5
expect("ArrowRight selects Republic and the bar rests under it") { attr("#{list} [aria-selected=\"true\"]", "data-value") == "republic" && (bar.("left") - tab.("Republic")).abs < 1 }

# Where the browser does not transition an anchored bar (Firefox), the
# controller animates it: with the bar's own transition taken away, it
# still moves.
js(%((() => { const style = document.createElement("style"); style.textContent = '.react-aria-css-tabs [data-slot="tabs-list"]::after { transition: none !important }'; document.head.append(style); return true })()))
press_now.("Founding of Rome")
sleep 0.06
expect("the controller animates the bar when the browser does not") { moving.().positive? && bar.("left") > 2 }
wait 0.4
expect("and it rests under Founding of Rome") { bar.("left").abs < 1 }

# The vertical tabs: the bar runs down the inline end.
vlist = '[aria-label="Contacts"]'
click text: "Ines"
wait 0.5
ines = js(%(document.querySelector('#{vlist} [data-value="ines"]').offsetTop)).to_f
expect("the vertical bar rests beside Ines") { (bar.("top", vlist) - ines).abs < 1 }
