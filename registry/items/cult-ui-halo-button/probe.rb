# frozen_string_literal: true

# The rim rests at its value, rises while the button is hovered or focused
# and falls back on leaving; a loading button is disabled, busy, reads its
# loading text, shows the round spinner and does nothing when clicked; the
# letters of a label never change what a screen reader hears.
halo = '[data-slot="cult-ui-halo-button"]'
glow = lambda do |nth|
  js(%{parseFloat(getComputedStyle(document.querySelectorAll('[data-slot="cult-ui-halo-button-glow"]')[#{nth}]).opacity)})
end
buttons = %{Array.from(document.querySelectorAll('#{halo} [data-slot="button"]'))}

resting = glow.call(0)
note("the first button's rim at rest", resting)
expect("the rim rests at 0.72 of full, dimmed to 0.82 of that under reduced motion") { (resting - 0.5904).abs < 0.01 }
expect("the solid button rests at 0.5, dimmed the same way") { (glow.call(1) - 0.41).abs < 0.01 }

hover "#{halo} [data-slot='button']"
wait 0.5
expect("hovering the button brightens its rim") { glow.call(0) > resting + 0.1 }

hover "p"
wait 0.5
expect("the rim falls back when the pointer leaves") { (glow.call(0) - resting).abs < 0.01 }

press "Tab"
wait 0.5
expect("focus reaches the first button") { active.include?("Continue") }
expect("focus brightens its rim with the pointer elsewhere") { glow.call(0) > resting + 0.1 }

expect("a screen reader reads the staggered button as Continue, once") do
  js(%{(() => { const copy = #{buttons}[0].cloneNode(true); copy.querySelectorAll('[aria-hidden="true"]').forEach((node) => node.remove()); return copy.textContent.trim() })()}) == "Continue"
end
expect("its letters are hidden from screen readers and the whole word sits beside them") do
  js(%{#{buttons}[0].querySelector('[data-slot="cult-ui-halo-button-letters"]').getAttribute("aria-hidden")}) == "true" &&
    js(%{#{buttons}[0].querySelector('.sr-only').textContent}) == "Continue"
end
expect("each letter is its own span") do
  js(%{#{buttons}[0].querySelectorAll('[data-slot="cult-ui-halo-button-letter"]').length}) == 8
end

busy = %{#{buttons}.filter((button) => button.getAttribute("aria-busy") === "true")}
expect("two buttons are busy, each disabled") do
  js(%{#{busy}.length}) == 2 && js(%{#{busy}.every((button) => button.disabled)})
end
expect("the busy button reads its loading text, not its label") do
  text = js(%{#{busy}[0].textContent}).to_s
  text.include?("Working on it…") && !text.include?("Continue")
end
expect("it shows the round spinner after the text") { count('[data-slot="cult-ui-halo-button-spinner"]') == 2 }
expect("and Poetry's leading spinner is not drawn") do
  js(%{Array.from(document.querySelectorAll('#{halo} [data-slot="button"] > [data-slot="spinner"]')).every((el) => getComputedStyle(el).display === "none")})
end
expect("the spinner's slot is a size-7 circle") do
  js(%{document.querySelector('[data-slot="cult-ui-halo-button-trailing"]').getBoundingClientRect().width}) == 28
end

js("window.haloClicks = 0")
js(%{#{busy}.forEach((button) => button.addEventListener("click", () => window.haloClicks += 1))})
click "#{halo}[data-loading='true'] [data-slot='button']" rescue nil
wait 0.3
expect("clicking the loading button does nothing") { js("window.haloClicks") == 0 }
expect("the idle button has no busy state and no spinner") do
  js(%{#{buttons}[0].getAttribute("aria-busy")}).nil? &&
    js(%{#{buttons}[0].querySelector('[data-slot="cult-ui-halo-button-trailing"]')}).nil?
end
