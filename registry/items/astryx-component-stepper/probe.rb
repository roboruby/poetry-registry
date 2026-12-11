# frozen_string_literal: true

# A stepper is an ordered list named "Progress", the current step marked
# aria-current="step". A clickable stepper's steps are buttons named "Go to
# step N: label" (", completed" once done); a press dispatches step-click
# with { index } and moves there unless a listener cancels it, and a move
# of one step forward grows the fill along the track. Tab walks the step
# buttons; a disabled step keeps its stop and does nothing. Narrower than
# 112px a step, the track keeps no labels and the current step shows
# between Previous and Next, which skip to the nearest enabled step and
# stop at the ends. A button's command moves the stepper without a
# step-click.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

step_slot = "[data-slot='astryx-component-stepper-step']"
target_slot = "[data-slot='astryx-component-stepper-target']"
# Each step's progress, in order.
progress = ->(stepper) { js(%(Array.from(document.querySelectorAll("#{stepper} #{step_slot}")).map((step) => step.dataset.progress).join(","))) }
# The index of the step marked current.
current = lambda do |stepper|
  js(%((() => { const step = document.querySelector("#{stepper} #{step_slot}[aria-current='step']"); return step ? step.dataset.index : "none"; })()))
end
names = ->(stepper) { js(%(Array.from(document.querySelectorAll("#{stepper} #{target_slot}")).map((target) => target.getAttribute("aria-label")).join("|"))) }
# The scale of a bar's fill, 0 to 1, read off its ::before transform.
fill = lambda do |stepper, index, part|
  js(<<~JS)
    (() => {
      const bar = document.querySelector(#{"#{stepper} #{step_slot}[data-index='#{index}'] #{part}".to_json});
      const matrix = getComputedStyle(bar, "::before").transform;
      if (matrix === "none") return 1;
      const values = matrix.slice(matrix.indexOf("(") + 1, -1).split(",").map(Number);
      return bar.dataset.axis === "x" ? values[0] : values[3];
    })()
  JS
end
bar = "[data-slot='astryx-component-stepper-bar']"
shown = ->(selector) { js(%((() => { const element = document.querySelector(#{selector.to_json}); return !!element && element.checkVisibility(); })())) }

js(%(void (() => { window.astryxStepperClicks = [];
  document.addEventListener("community--astryx-component-stepper:step-click", (event) => window.astryxStepperClicks.push(event.target.id + ":" + event.detail.index)); })()))
clicks = -> { js("window.astryxStepperClicks.join(',')") }

checkout = "#astryx-stepper-demo-checkout"
expect("an ordered list named Progress, the third step current") do
  js(%(document.querySelector("#{checkout} ol").getAttribute("aria-label"))) == "Progress" && current.(checkout) == "2" &&
    progress.(checkout) == "completed,completed,in-progress,not-started,not-started"
end
expect("each step is a button named for its number, label and status") do
  names.(checkout) == "Go to step 1: Cart, completed|Go to step 2: Shipping, completed|Go to step 3: Payment|Go to step 4: Review|Go to step 5: Confirm"
end
expect("the bars of the steps reached are filled, the others empty") do
  [ 0, 1, 2, 3, 4 ].map { fill.(checkout, it, bar) } == [ 1, 1, 1, 0, 0 ]
end

click "#{checkout} #{step_slot}[data-index='3'] #{target_slot}"
expect("a press on Review says so with its index") { soon.call { clicks.() == "astryx-stepper-demo-checkout:3" } }
expect("and moves there at once: Review current, Payment done") do
  soon.call { current.(checkout) == "3" && progress.(checkout) == "completed,completed,completed,in-progress,not-started" }
end
expect("Payment is now named completed") { soon.call { names.(checkout).include?("Go to step 3: Payment, completed|Go to step 4: Review|") } }
expect("with motion reduced the bar fills at once") { soon.call { fill.(checkout, 3, bar) == 1 } }

# Motion on: a move of one step forward grows the fill along the track.
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
wait 0.3
click "#{checkout} #{step_slot}[data-index='4'] #{target_slot}"
growth = []
6.times do
  growth << fill.(checkout, 4, bar)
  sleep 0.04
end
expect("one step forward marks the step it arrives at") { soon.call { attr("#{checkout} #{step_slot}[data-index='4']", "data-fill") == "arriving" } }
expect("whose bar grows over 410ms, linear") do
  js(%((() => { const style = getComputedStyle(document.querySelector("#{checkout} #{step_slot}[data-index='4'] #{bar}"), "::before");
    return style.transitionDuration + " " + style.transitionTimingFunction; })())) == "0.41s linear"
end
note("the arriving bar's fill as it grows", growth)
expect("the fill is seen part way along the bar, then whole") { growth.any? { it.positive? && it < 1 } && soon.call { fill.(checkout, 4, bar) == 1 } }
click "#{checkout} #{step_slot}[data-index='0'] #{target_slot}"
expect("a jump back marks nothing and lands at once") do
  soon.call { current.(checkout) == "0" && attr("#{checkout} #{step_slot}[data-index='4']", "data-fill").nil? && fill.(checkout, 4, bar).zero? }
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])

# A listener that cancels the press keeps the stepper where it is.
js(%(void document.querySelector("#{checkout}").addEventListener("community--astryx-component-stepper:step-click", (event) => event.preventDefault(), { once: true })))
click "#{checkout} #{step_slot}[data-index='2'] #{target_slot}"
expect("a cancelled press is said and does not move the stepper") do
  stays.call { current.(checkout) == "0" } && clicks.().end_with?("astryx-stepper-demo-checkout:2")
end

# The keyboard: Tab reaches the next step's button; Enter presses it.
focus "#{checkout} #{step_slot}[data-index='0'] #{target_slot}"
press "Tab"
expect("Tab reaches the next step's button") { soon.call { active.start_with?("button astryx-component-stepper-target Go to step 2") } }
press "Enter"
expect("Enter on it moves there") { soon.call { current.(checkout) == "1" && clicks.().end_with?("astryx-stepper-demo-checkout:1") } }

# A disabled step keeps its stop and refuses the press.
disabled = "#astryx-stepper-demo-state-disabled"
expect("a disabled step is an aria-disabled button") { attr("#{disabled} #{target_slot}", "aria-disabled") == "true" }
before = clicks.()
click "#{disabled} #{target_slot}"
expect("a press on it does nothing") { stays.call { clicks.() == before && current.(disabled) == "none" && progress.(disabled) == "not-started" } }

# Narrow: the track alone, the current step between Previous and Next.
narrow = "#astryx-stepper-demo-narrow"
previous = "#{narrow} [data-astryx-component-stepper-control='previous']"
upcoming = "#{narrow} [data-astryx-component-stepper-control='next']"
entry = "#{narrow} [data-slot='astryx-component-stepper-summary-entry']:not([hidden])"
expect("at 320px no step shows its label and the summary shows the current step") do
  soon.call { !shown.("#{narrow} #{target_slot}") && text(entry) == "Shipping Where it goes" }
end
expect("every narrow step keeps its name for a screen reader") do
  js(%(Array.from(document.querySelectorAll("#{narrow} [data-slot='astryx-component-stepper-name']")).map((name) => name.innerText.replace(/\\s+/g, " ").trim()).join("|"))) ==
    "Cart completed|Shipping|Delivery|Payment"
end
expect("Previous and Next are named and shown") do
  attr(previous, "aria-label") == "Previous step" && attr(upcoming, "aria-label") == "Next step" && shown.(previous) && shown.(upcoming)
end
click upcoming
expect("Next says it chose Delivery and moves there") do
  soon.call { clicks.().end_with?("astryx-stepper-demo-narrow:2") && current.(narrow) == "2" && text(entry) == "Delivery" }
end
click upcoming
expect("Next again reaches Payment, the last step, and can go no further") do
  soon.call { current.(narrow) == "3" && text(entry) == "Payment" && attr(upcoming, "aria-disabled") == "true" }
end
before = clicks.()
click upcoming
expect("a press on Next at the end does nothing") { stays.call { clicks.() == before && current.(narrow) == "3" } }
@page.mouse.move(x: 1, y: 1)
wait 0.4
hover upcoming
expect("the end's Next keeps its tooltip shut") do
  stays.call do
    js(%(Array.from(document.querySelectorAll("[data-slot='tooltip-content']")).some((bubble) => !bubble.hidden && bubble.checkVisibility() && bubble.textContent.includes("Next step")))) == false
  end
end
click previous
expect("Previous goes back to Delivery") { soon.call { current.(narrow) == "2" && attr(upcoming, "aria-disabled").nil? } }
hover previous
expect("Previous names itself in a tooltip") do
  soon.call { js(%(Array.from(document.querySelectorAll("[data-slot='tooltip-content']")).some((bubble) => !bubble.hidden && bubble.checkVisibility() && bubble.textContent.includes("Previous step")))) }
end
@page.mouse.move(x: 1, y: 1)
expect("the track-only form shows no summary row") { !shown.("#astryx-stepper-demo-narrow-track [data-slot='astryx-component-stepper-summary']") }
expect("the label-only form shows the summary without controls") do
  shown.("#astryx-stepper-demo-narrow-label [data-slot='astryx-component-stepper-summary']") &&
    count("#astryx-stepper-demo-narrow-label [data-astryx-component-stepper-control]").zero?
end

# A button's command moves the stepper and dispatches nothing; only the
# current step's content shows.
project = "#astryx-stepper-demo-project"
before = clicks.()
click text: "Continue"
expect("Continue moves to the review step without a step-click") { soon.call { current.(project) == "1" && clicks.() == before } }
expect("and only its content shows") { soon.call { visible?(text: "Looks right") && !visible?(text: "Continue") } }
click text: "Looks right"
expect("Looks right moves on to Deploy") { soon.call { current.(project) == "2" && visible?(text: "Deploy now") } }
click text: "Back"
expect("Back returns to the review") { soon.call { current.(project) == "1" } }

# On the track: a press on a bead's step moves the beads' state.
track = "#astryx-stepper-demo-track"
click "#{track} #{step_slot}[data-index='3'] #{target_slot}"
expect("on the track, Import becomes current and the line reaches it") do
  soon.call do
    current.(track) == "3" && fill.(track, 2, "[data-role='rail']") == 1 && fill.(track, 3, "[data-role='lead']") == 1 &&
      fill.(track, 3, "[data-role='rail']").zero?
  end
end
expect("its bead is filled as current, the next one muted") do
  js(%(getComputedStyle(document.querySelector("#{track} #{step_slot}[data-index='3'] #{target_slot} [data-form='number']")).backgroundColor)) !=
    js(%(getComputedStyle(document.querySelector("#{track} #{step_slot}[data-index='4'] #{target_slot} [data-form='number']")).backgroundColor))
end

# Vertical on the track with motion on: the rail and then the next lead.
rail = "#astryx-stepper-demo-rail"
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "no-preference" } ])
wait 0.3
click "#{rail} #{step_slot}[data-index='3'] #{target_slot}"
expect("on a vertical track the leaving rail goes first, the arriving cap after it") do
  soon.call do
    js(%((() => { const time = (index, role) => { const style = getComputedStyle(document.querySelector("#{rail} #{step_slot}[data-index='" + index + "'] [data-role='" + role + "']"), "::before"); return style.transitionDuration + "/" + style.transitionDelay; };
      return time(2, "rail") + " " + time(3, "lead"); })())) == "0.287s/0s 0.123s/0.287s"
  end
end
@page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
expect("and lands with Import data current") { soon.call { current.(rail) == "3" && fill.(rail, 3, "[data-role='lead']") == 1 } }
shot "moved"
