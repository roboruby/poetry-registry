# frozen_string_literal: true

# A press on a complication shows its reading in the middle of the face at
# once, and the time comes back 2 s after the last press (a second press
# restarts the hold); Enter on a focused complication does the same. The
# crown turns the compass ring 15 degrees a press with its numerals kept
# upright, and the action button flashes the screen orange, then black.
# With motion on, the big number moves on its spring and the ring turns on
# its transition. The page's own clock times the hold and the flash (a
# click returns 0.2 s after its press), and each state is waited for up to
# a deadline: the machine may be loaded.
slot = ->(name) { %([data-slot="cult-ui-apple-watch-ultra#{"-#{name}" unless name.empty?}"]) }
watch = slot.("")
time = slot.("time")
detail = slot.("detail")
ring = slot.("ring")
screen = slot.("screen")
reading = ->(key) { %(#{slot.("reading")}[data-complication="#{key}"]) }
value = ->(key) { "#{reading.(key)} #{slot.("value")}" }
complication = ->(key) { %(#{slot.("complication")}[data-complication="#{key}"]) }
now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

hold = lambda do |what, seconds = 6, &check|
  deadline = now.call + seconds
  sleep 0.05 until check.call || now.call > deadline
  expect(what) { check.call }
end

# The page logs each press and each change of what the middle shows and of
# the flash, on its own clock, and samples the screen's colour for 0.8 s
# after the action button's press.
js(<<~JS)
  (() => {
    const root = document.querySelector('#{watch}');
    const face = document.querySelector('#{screen}');
    window.watchLog = [];
    document.addEventListener("click", (event) => {
      const pressed = event.target.closest('[data-slot="cult-ui-apple-watch-ultra-complication"], [data-slot="cult-ui-apple-watch-ultra-action"]');
      if (!pressed) return;
      window.watchLog.push(["press", performance.now()]);
      if (pressed.matches('[data-slot="cult-ui-apple-watch-ultra-action"]')) {
        window.watchColours = [];
        const start = performance.now();
        const sample = () => {
          window.watchColours.push(getComputedStyle(face).backgroundColor);
          if (performance.now() - start < 800) requestAnimationFrame(sample);
        };
        requestAnimationFrame(sample);
      }
    }, true);
    new MutationObserver(() => window.watchLog.push([root.hasAttribute("data-open") ? "open" : "closed", performance.now()]))
      .observe(root, { attributes: true, attributeFilter: ["data-open"] });
    new MutationObserver(() => window.watchLog.push([face.hasAttribute("data-flash") ? "flash" : "dark", performance.now()]))
      .observe(face, { attributes: true, attributeFilter: ["data-flash"] });
    return true;
  })()
JS
log = -> { js("window.watchLog.splice(0)") }
gap = ->(entries, from, to) { entries.assoc(to)[1] - entries.assoc(from)[1] }

expect("the face shows the time at first") { visible?(time) && text(slot.("clock")) == "10:09" }
expect("and no reading") { !visible?(detail) }
expect("the four complications are buttons named for their readings") do
  [ "UV Index", "Temperature", "Heading", "Altitude" ].all? { |name| count(%(button[aria-label="#{name}"])) == 1 }
end

click complication.("uv")
hold.("a press on UV shows its reading: its label, a 40px value and the line under it") do
  visible?(reading.("uv")) && text(reading.("uv")) == "UV Index 3 Moderate" &&
    js(%(getComputedStyle(document.querySelector('#{value.("uv")}')).fontSize)) == "40px"
end
hold.("in place of the time") { !visible?(time) }
expect("and the UV complication is the active one") do
  attr(complication.("uv"), "data-active") && !attr(complication.("temp"), "data-active")
end
hold.("the time comes back after the hold") { visible?(time) && !visible?(detail) }
entries = log.call
note("the reading showed for (ms)", gap.(entries, "press", "closed").round)
expect("2 s after the press, not before") { gap.(entries, "press", "closed").between?(1990, 3500) }
hold.("and the complication is no longer active once the reading has faded") { !attr(complication.("uv"), "data-active") }

click complication.("temp")
wait 0.4
click complication.("temp")
hold.("a second press keeps the temperature's reading up") { visible?(reading.("temp")) && text(reading.("temp")) == "Temperature 72 Partly Cloudy" }
hold.("until 2 s after that second press") { visible?(time) }
entries = log.call
note("the presses and changes (ms)", entries.map { |(what, at)| "#{what} #{at.round}" }.join(", "))
expect("the second press restarted the hold") do
  entries.map(&:first) == %w[press open press closed] &&
    (entries[3][1] - entries[2][1]).between?(1990, 3500) && entries[3][1] - entries[0][1] > 2300
end

focus complication.("altitude")
press "Enter"
hold.("Enter on the focused Altitude complication shows its reading") do
  visible?(reading.("altitude")) && text(value.("altitude")) == "1,247" && text(reading.("altitude")).end_with?("ft")
end
hold.("and the time comes back") { visible?(time) }
log.call

turned = -> { js(%(getComputedStyle(document.querySelector('#{ring}')).rotate)) }
upright = -> { js(%(getComputedStyle(document.querySelector('#{slot.("numeral-text")}')).rotate)) }
expect("the compass ring starts unturned") { [ "none", "0deg" ].include?(turned.call) }
click '[title="Click to rotate compass"]'
hold.("a press on the crown turns the ring 15 degrees") { turned.call == "15deg" }
expect("and turns its numerals back by as much, so they stay upright") { upright.call == "-15deg" }
click '[title="Click to rotate compass"]'
hold.("a second press turns it 30") { turned.call == "30deg" && upright.call == "-30deg" }

click '[title="Action Button"]'
hold.("the action button flashes the screen for 200ms") do
  entries = js("window.watchLog").select { |(what, _)| %w[press flash dark].include?(what) }
  entries.map(&:first) == %w[press flash dark] && gap.(entries, "flash", "dark").between?(190, 700)
end
hold.("the screen turned orange") do
  js("window.watchColours").any? do |colour|
    red, green, blue = colour.scan(/\d+/).map(&:to_i)
    red > 220 && green.between?(80, 120) && blue < 30
  end
end
hold.("and went back to black") { js(%(getComputedStyle(document.querySelector('#{screen}')).backgroundColor)) == "rgb(0, 0, 0)" }
log.call

# With motion on, the number's two copies run the spring as the reading
# arrives, and the ring's turn is a transition.
js(<<~JS)
  (() => {
    document.documentElement.dataset.motion = "full";
    window.watchMoves = null;
    document.addEventListener("click", (event) => {
      if (event.target.closest('#{complication.("compass")}')) {
        requestAnimationFrame(() => {
          const arriving = document.querySelector('#{value.("compass")}').getAnimations();
          const leaving = document.querySelector('#{slot.("clock")}').getAnimations();
          window.watchMoves = { arriving: arriving.length, leaving: leaving.length,
            from: arriving[0] && arriving[0].effect.getKeyframes()[0].transform,
            duration: arriving[0] && arriving[0].effect.getTiming().duration };
        });
      }
      if (event.target.closest('[title="Click to rotate compass"]')) {
        requestAnimationFrame(() => {
          window.watchTurn = document.querySelector('#{ring}').getAnimations().map((animation) => animation.transitionProperty);
        });
      }
    }, true);
    return true;
  })()
JS
click complication.("compass")
hold.("with motion on, the heading's value arrives from the time's place on the spring") do
  moves = js("window.watchMoves")
  moves && moves["arriving"] == 1 && moves["from"].to_s.match?(/translate\(.*scale\(/) && moves["duration"] == 309
end
expect("while the time's copy leaves along the same path") { js("window.watchMoves")["leaving"] == 1 }
hold.("and the reading shows") { visible?(reading.("compass")) && text(value.("compass")) == "NW" }
click '[title="Click to rotate compass"]'
hold.("the crown's turn is a transition with motion on") { js("window.watchTurn")&.include?("rotate") }
hold.("and lands at 45 degrees") { turned.call == "45deg" }
hold.("the time comes back") { visible?(time) }
js(%(delete document.documentElement.dataset.motion))
