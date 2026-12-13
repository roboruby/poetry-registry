# frozen_string_literal: true

# The server renders Week checked: it holds the resting pill and is the one
# tab stop, its hidden radio is checked, the figure reads 52.1 and the
# caption "Distance this week". With motion on, a click on Month checks it,
# the lens shows (the control carries data-liquid-glass-moving and its
# canvas holds the glass's pixels), the pill comes to rest in Month, the
# counter rolls to 214 and the caption says month. ArrowRight then checks
# Year (the pill is there at once, as the original's is after a key) and
# sends Year's command: 2,480. A drag from Year to Day selects Day when it
# is let go there; a press held on Week opens glass under it before
# anything is chosen, and letting go chooses Week. With motion reduced a
# click moves the pill with no lens. After a morph the lens draws again.
root = "#liquid-glass-tabs-range"
option = ->(value) { %(#{root} [role="radio"][data-value="#{value}"]) }
checked = ->(value) { attr(option.call(value), "aria-checked") == "true" }
pill_in = ->(value) { js(%{document.querySelector('#{option.call(value)}').querySelector("[data-liquid-glass-highlight]") !== null}) }
radio = ->(value) { js(%{document.querySelector('#{root} input[type="radio"][value="#{value}"]').checked}) }
figure = -> { text("#liquid-glass-tabs-distance .sr-only") }
caption = -> { text("#demo p.mt-2") }
moving = -> { js(%{document.querySelector("#{root}").hasAttribute("data-liquid-glass-moving")}) }
traveling = -> { js(%{document.querySelector("#{root}").hasAttribute("data-liquid-glass-traveling")}) }
# The lens's canvas: how many of its pixels the glass has painted.
painted = lambda do
  js(<<~JS)
    (() => {
      const canvas = document.querySelector('#{root} [data-slot="liquid-glass-tabs-lens"]');
      if (!canvas.width || !canvas.height) return 0;
      const data = canvas.getContext("2d").getImageData(0, 0, canvas.width, canvas.height).data;
      let count = 0;
      for (let index = 3; index < data.length; index += 4) if (data[index] > 0) count++;
      return count;
    })()
  JS
end
centre = lambda do |value|
  js(%{(() => { const box = document.querySelector('#{option.call(value)}').getBoundingClientRect(); return [box.left + box.width / 2, box.top + box.height / 2]; })()})
end

# Polls until the check holds or the deadline passes.
within = lambda do |seconds, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.03
  end
  true
end

expect("Week is checked on the server, holds the pill and is the one tab stop") do
  checked.call("week") && pill_in.call("week") && count(%(#{root} [role="radio"][tabindex="0"])) == 1 &&
    attr(option.call("week"), "tabindex") == "0"
end
expect("Week's hidden radio is checked, the figure reads 52.1 and the caption names the week") do
  radio.call("week") && figure.call == "52.1" && caption.call == "Distance this week"
end
expect("one pill, and a radio beside each of the four options") do
  js(%{document.querySelectorAll("#{root} [data-liquid-glass-highlight]").length}) == 1 &&
    js(%{document.querySelectorAll('#{root} input[type="radio"]').length}) == 4
end

@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "no-preference" } ])
js(%{void document.querySelector("#{root}").scrollIntoView({ block: "center" })})
wait 0.3

click option.call("month")
expect("a click on Month checks it and lets Week go") { within.call(2) { checked.call("month") && !checked.call("week") } }
expect("with motion on, the lens shows: the control is marked moving and the canvas holds glass") do
  seen = false
  within.call(2) { (seen ||= moving.call) && painted.call > 500 }
end
expect("the lens comes to rest: the flat pill is in Month and the marks are gone") do
  within.call(6) { pill_in.call("month") && !moving.call && !traveling.call }
end
expect("Month's hidden radio is checked and Week's is not") { radio.call("month") && !radio.call("week") }
expect("Month's command rolls the counter to 214") { within.call(4) { figure.call == "214" } }
expect("the caption names the month") { caption.call == "Distance this month" }
expect("Month has the focus and is the one tab stop") do
  active.include?("Month") && count(%(#{root} [role="radio"][tabindex="0"])) == 1 && attr(option.call("month"), "tabindex") == "0"
end

press "ArrowRight"
expect("ArrowRight checks Year and the pill is there at once") { within.call(1) { checked.call("year") && pill_in.call("year") } }
expect("the arrow sends Year's command: the counter rolls to 2,480") { within.call(4) { figure.call == "2,480" } }
expect("and the caption names the year") { caption.call == "Distance this year" }
press "ArrowRight"
expect("ArrowRight on the last option wraps to Day") { within.call(1) { checked.call("day") && figure.call == "8.4" } }
press "ArrowLeft"
expect("ArrowLeft goes back to Year") { within.call(1) { checked.call("year") } }
wait 1.2

# A drag from the selected option (Year) across to Day, let go there.
from = centre.call("year")
to = centre.call("day")
@page.mouse.move(x: from[0], y: from[1])
@page.mouse.down
expect("a press on the selected option opens the lens in place at once") { within.call(1) { moving.call && traveling.call } }
10.times do |step|
  @page.mouse.move(x: from[0] + ((to[0] - from[0]) * (step + 1) / 10.0), y: from[1])
  sleep 0.03
end
wait 0.3
expect("dragged over Day, nothing is chosen yet") { checked.call("year") && !checked.call("day") }
@page.mouse.up
expect("let go over Day, Day is chosen and the counter rolls to 8.4") do
  within.call(2) { checked.call("day") } && within.call(4) { figure.call == "8.4" }
end
expect("the lens settles in Day") { within.call(6) { pill_in.call("day") && !moving.call } }

# A press held on another option grows glass under it; letting go chooses it.
spot = centre.call("week")
@page.mouse.move(x: spot[0], y: spot[1])
@page.mouse.down
wait 0.4
expect("held on Week, glass opens under the press while Day is still chosen") do
  within.call(1) { moving.call } && checked.call("day")
end
@page.mouse.up
expect("let go, Week is chosen and the counter rolls to 52.1") do
  within.call(2) { checked.call("week") } && within.call(4) { figure.call == "52.1" }
end
expect("the lens settles in Week") { within.call(6) { pill_in.call("week") && !moving.call } }
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "reduce" } ])

click option.call("day")
expect("with motion reduced, a click moves the pill to Day with no lens") do
  saw = false
  held = within.call(2) do
    saw ||= moving.call
    checked.call("day") && pill_in.call("day")
  end
  wait 0.3
  held && !saw && !moving.call
end

# What a Turbo morph does to the server's markup: the canvas loses the size and place the lens
# gave it, and turbo:morph-element bubbles to the root.
js(<<~JS)
  (() => {
    const canvas = document.querySelector('#{root} [data-slot="liquid-glass-tabs-lens"]');
    for (const name of ["width", "height", "style"]) canvas.removeAttribute(name);
    canvas.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
    return true;
  })()
JS
wait 0.3
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "no-preference" } ])
click option.call("month")
expect("after a morph the lens is mounted again: a click on Month shows it and it settles there") do
  seen = false
  within.call(2) { (seen ||= moving.call) && painted.call > 500 } && within.call(6) { pill_in.call("month") && !moving.call }
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "light" }, { name: "prefers-reduced-motion", value: "reduce" } ])
