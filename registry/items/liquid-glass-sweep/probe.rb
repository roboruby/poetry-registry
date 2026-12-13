# frozen_string_literal: true

# The demo renders Page one, with Top and Ocean chosen and the call as it
# stands. A side and a set change what Play will call: the chosen pill is
# pressed, the four colour inputs take the set's colours (Kit's own,
# near enough, for the kit's palette, whose call says null), and a colour
# changed by hand leaves no set pressed. With motion reduced, Play turns
# the page at once and plays nothing: Page two shows, the button says
# Play it back, and pressed again the page comes back. With motion on,
# Play plays the sweep (the page is marked as sweeping and the wave's
# canvas is put on it) and Page two is there behind it; the button takes
# no press while it turns, and a second press in the same moment does
# nothing, so the page turns once.
sweep = "community--liquid-glass-sweep"
play = "#liquid-glass-sweep-play"
one = "#liquid-glass-sweep-page-one"
two = "#liquid-glass-sweep-page-two"
call = %([data-#{sweep}-target="call"])
pill = ->(words) { %{[...document.querySelectorAll('[data-#{sweep}-target="choice"]')].find((pill) => pill.textContent.trim() === #{words.to_json})} }
pressed = ->(words) { js(%{#{pill.call(words)}.getAttribute("aria-pressed")}) == "true" }
colours = -> { js(%{[...document.querySelectorAll('[data-#{sweep}-target="color"]')].map((input) => input.value)}) }
said = -> { js(%{document.querySelector("#{play} [data-slot='liquid-glass-button-text']").textContent}) }

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end

expect("the server renders Page one, and Page two hidden") { visible?(one) && !visible?(two) }
expect("Top and Ocean are chosen") { pressed.call("Top") && pressed.call("Ocean") && !pressed.call("Left") }
expect("the call says top and Ocean's colours") do
  text(call) == "sweepPage({ ...sweepFrom(button, 'top'), colors: ['#18c8ff', '#2f6bff', '#5b3dff', '#19e0c4'], work, change })"
end

click text: "Left"
expect("Left is chosen at once, and Top is not") { pressed.call("Left") && !pressed.call("Top") }
click text: "Green"
expect("Green fills the four colours") { colours.call == %w[#0d4d1e #3fae2a #86d44a #e4f5dc] && pressed.call("Green") }
expect("the call says left and Green's colours") { text(call).include?("sweepFrom(button, 'left'), colors: ['#0d4d1e', '#3fae2a', '#86d44a', '#e4f5dc']") }
click text: "Kit"
expect("Kit shows its own colours, near enough, and the call says null") do
  colours.call == %w[#35d6f2 #2f7dff #5a4bff #9a4dff] && text(call).include?("colors: null")
end
js(<<~JS)
  (() => {
    const input = document.querySelectorAll('[data-#{sweep}-target="color"]')[1];
    input.value = "#ff0000";
    input.dispatchEvent(new Event("input", { bubbles: true }));
  })()
JS
expect("a colour changed by hand is in the call, and no set is pressed") do
  text(call).include?("colors: ['#35d6f2', '#ff0000', '#5a4bff', '#9a4dff']") && %w[Kit Green Ocean Sunset Candy Mono].none? { pressed.call(_1) }
end
click text: "Top"
click text: "Ocean"

# Motion reduced: the page turns at once.
js(<<~JS)
  (() => {
    window.__swept = 0;
    new MutationObserver(() => {
      if (document.documentElement.hasAttribute("data-liquid-glass-sweep")) window.__swept++;
    }).observe(document.documentElement, { attributes: true });
  })()
JS
click play
expect("with motion reduced, Play turns to Page two at once") { within.call(1) { visible?(two) && !visible?(one) } }
expect("and plays no sweep") { js("window.__swept") == 0 && count("canvas[data-liquid-glass-sweep-band]").zero? }
expect("the button says Play it back") { within.call(2) { said.call.include?("Play it back") } }
click play
expect("pressed again, Page one comes back") { within.call(1) { visible?(one) && !visible?(two) } }
expect("and the button says Play") { within.call(2) { !said.call.include?("back") } }

# Motion on: the sweep plays, and the page turns behind it.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
js(<<~JS)
  (() => {
    window.__turns = 0;
    window.__band = false;
    document.querySelector("[data-controller~='#{sweep}']").addEventListener("#{sweep}:change", () => window.__turns++);
    new MutationObserver(() => {
      if (document.querySelector("canvas[data-liquid-glass-sweep-band]")) window.__band = true;
    }).observe(document.body, { childList: true });
  })()
JS
js(%{(() => { const button = document.querySelector("#{play}"); button.scrollIntoView({ block: "center" }); button.click(); button.click(); })()})
expect("with motion on, the pressed button takes no press while the page turns") { within.call(15) { js(%{document.querySelector("#{play}").inert}) } }
expect("the sweep plays: the page is marked as sweeping, and the wave's canvas is on it") do
  within.call(30) { js("window.__swept") > 0 } && within.call(5) { js("window.__band") }
end
expect("Page two is there behind the wave") { within.call(30) { visible?(two) && !visible?(one) } }
expect("the turn ends: the mark goes and the button takes presses again") do
  within.call(60) { !js("document.documentElement.hasAttribute('data-liquid-glass-sweep')") && !js(%{document.querySelector("#{play}").inert}) }
end
expect("the second press did nothing: the page turned once") { js("window.__turns") == 1 && visible?(two) }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
