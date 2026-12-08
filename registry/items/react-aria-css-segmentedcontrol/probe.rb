# The pill slides to the pressed segment: by the browser's own transition
# where it carries an anchored position, and by the restyle's controller
# where it does not (Firefox). Motion is switched on for these steps: the
# run reduces it otherwise.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])

group = '[aria-label="Calendar view"]'
pill = ->(property) { js(%(getComputedStyle(document.querySelector('#{group}'), "::after").#{property})).to_f }
moving = -> { js(%(document.querySelector('#{group}').getAnimations({ subtree: true }).filter((a) => a.effect && a.effect.pseudoElement === "::after").length)).to_i }
item = ->(value) { js(%(document.querySelector('#{group} [data-value="#{value}"]').offsetLeft)).to_f }
# A press that reads what follows at once: the click step rests 200 ms after
# it, as long as the pill's whole slide.
press_now = lambda do |value|
  x, y = js(%((() => { const b = document.querySelector('#{group} [data-value="#{value}"]').getBoundingClientRect(); return [b.x + b.width / 2, b.y + b.height / 2]; })()))
  @page.mouse.move(x: x, y: y)
  sleep 0.15
  @page.mouse.click(x: x, y: y, wait: 0)
end

expect("the pill starts on Week") { (pill.("left") - item.("week")).abs < 1 }
press_now.("year")
sleep 0.06
expect("the pill is on its way from Week to Year") { pill.("left") > item.("week") + 2 && pill.("left") < item.("year") - 2 }
expect("the browser's own transition carries it") { moving.().positive? }
wait 0.4
expect("the pill rests on Year") { (pill.("left") - item.("year")).abs < 1 }

# Where the browser does not transition the anchored pill, the controller
# animates it: with the pill's own transition taken away, it still moves.
js(%((() => { const style = document.createElement("style"); style.textContent = '.react-aria-css-segmentedcontrol [data-slot="toggle-group"]::after { transition: none !important }'; document.head.append(style); return true })()))
press_now.("day")
sleep 0.06
expect("the controller animates the pill when the browser does not") { moving.().positive? && pill.("left") > item.("day") + 2 }
wait 0.4
expect("and it rests on Day") { (pill.("left") - item.("day")).abs < 1 }
expect("Day is the pressed segment") { attr("#{group} [data-pressed]", "data-value") == "day" }
