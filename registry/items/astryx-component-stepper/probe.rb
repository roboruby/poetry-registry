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

# The seam: a script writes a step's status, indicator or disabled
# attribute on its <li>, or a button's command does it, and the step
# re-paints from the stepper's template: its glyph, the word a screen
# reader hears and its button's name change; aria-current and the bars
# still follow the current step, and nothing is dispatched.
live = "#astryx-stepper-demo-live"
live_step = ->(index) { "#{live} #{step_slot}[data-index='#{index}']" }
seam = ->(index, name, value) do
  attribute = "data-astryx-component-stepper-#{name}"
  js(%(void (() => { const step = document.querySelector(#{live_step.(index).to_json});
    #{value.nil? ? "step.removeAttribute(#{attribute.to_json})" : "step.setAttribute(#{attribute.to_json}, #{value.to_json})"}; })()))
end
# What a step's indicator shows: each visible form ("check", "number 2",
# "current", the status glyph's name matched against the template, or a
# glyph's root slot), or "hidden".
look = lambda do |index, scope = live_step.(index)|
  js(<<~JS)
    (() => {
      const indicator = document.querySelector(#{"#{scope} [data-slot='astryx-component-stepper-indicator']".to_json});
      if (!indicator || indicator.hidden) return "hidden";
      const template = document.querySelector("#{live} > template[data-slot='astryx-component-stepper-parts']").content;
      const part = (name) => template.querySelector("[data-astryx-component-stepper-part='" + name + "']").firstElementChild.innerHTML;
      return Array.from(indicator.children).filter((child) => child.checkVisibility()).map((child) => {
        const form = child.dataset.form;
        if (form === "status") return ["success", "warning", "error"].find((name) => part(name) === child.innerHTML) || "status?";
        if (form === "number") return "number " + child.textContent;
        return form || child.dataset.slot || child.tagName.toLowerCase();
      }).join(",");
    })()
  JS
end
# The status word a screen reader hears beside the label, "" when none.
word = lambda do |index, scope = live_step.(index)|
  js(%((() => { const text = document.querySelector(#{"#{scope} [data-slot='astryx-component-stepper-status-text']".to_json});
    return getComputedStyle(text).display === "none" ? "" : text.textContent; })()))
end
# A narrow step's words for a screen reader, spaces folded.
narrow_name = lambda do |index|
  js(%(document.querySelector(#{"#{live_step.(index)} [data-slot='astryx-component-stepper-name']".to_json}).textContent.replace(/\\s+/g, " ").trim()))
end
name_of = ->(index) { attr("#{live_step.(index)} #{target_slot}", "aria-label") }
colour = ->(selector) { js(%(getComputedStyle(document.querySelector(#{"#{selector} [data-slot='astryx-component-stepper-indicator']".to_json})).color)) }
bars = -> { [ 0, 1, 2, 3 ].map { fill.(live, it, bar) } }
bar_colour = -> { js(%(getComputedStyle(document.querySelector(#{"#{live_step.(1)} #{bar}".to_json}), "::before").backgroundColor)) }
at_rest = -> { current.(live) == "2" && bars.() == [ 1, 1, 1, 0 ] }

expect("at rest Shipping is done: a check, \"completed\", its name says so") do
  look.(1) == "check" && word.(1) == "completed" && name_of.(1) == "Go to step 2: Shipping, completed" && attr(live_step.(1), "data-status").nil? && at_rest.()
end
filled = bar_colour.()
before = clicks.()
js(%(void document.querySelector(#{live.to_json}).scrollIntoView({ block: "center" })))
click text: "Mark Shipping invalid"
expect("Mark Shipping invalid draws the error glyph, says \"error\" and names it so, at once") do
  soon.call do
    look.(1) == "error" && word.(1) == "error" && name_of.(1) == "Go to step 2: Shipping, error" &&
      attr(live_step.(1), "data-status") == "error" && attr("#{live_step.(1)} [data-slot='astryx-component-stepper-label']", "data-status") == "error"
  end
end
expect("in the colour the server gives a completed step in error") { colour.(live_step.(1)) == colour.("#astryx-stepper-demo-status #{step_slot}[data-index='2']") }
expect("the current step, its bars and their colour are as they were, and nothing is dispatched") do
  stays.call { at_rest.() && bar_colour.() == filled && clicks.() == before }
end
click text: "Mark Shipping valid"
expect("Mark Shipping valid brings back the check, \"completed\" and its name") do
  soon.call { look.(1) == "check" && word.(1) == "completed" && name_of.(1) == "Go to step 2: Shipping, completed" && attr(live_step.(1), "data-status").nil? }
end

seam.(1, "status", "warning")
expect("a script's warning: the triangle, \"warning\", the name, the server's warning colour") do
  soon.call do
    look.(1) == "warning" && word.(1) == "warning" && name_of.(1) == "Go to step 2: Shipping, warning" &&
      colour.(live_step.(1)) == colour.("#astryx-stepper-demo-state-completed-with-a-status #{step_slot}")
  end
end
seam.(1, "status", "success")
expect("a script's success: the check in a circle, \"completed\", the server's success colour") do
  soon.call do
    look.(1) == "success" && word.(1) == "completed" && name_of.(1) == "Go to step 2: Shipping, completed" &&
      colour.(live_step.(1)) == colour.("#astryx-stepper-demo-status #{step_slot}[data-index='0']")
  end
end
seam.(1, "status", "accent")
expect("a script's accent: colour only, the check and the step's own \"completed\"") do
  soon.call { look.(1) == "check" && word.(1) == "completed" && attr(live_step.(1), "data-status") == "accent" && colour.(live_step.(1)) == colour.(live_step.(0)) }
end
seam.(1, "status", nil)

seam.(2, "status", "error")
entry_of = "#{live} [data-slot='astryx-component-stepper-summary-entry'][data-index='2']"
expect("the current step in error keeps its ring and aria-current, says \"error\" and is named so") do
  soon.call { look.(2) == "current" && word.(2) == "error" && name_of.(2) == "Go to step 3: Payment, error" && at_rest.() }
end
expect("and its summary entry follows: the error status and the word") do
  attr("#{entry_of} [data-slot='astryx-component-stepper-indicator']", "data-status") == "error" && word.(2, entry_of) == "error"
end
seam.(2, "status", nil)
expect("cleared, the current step is silent again") { soon.call { word.(2) == "" && name_of.(2) == "Go to step 3: Payment" && word.(2, entry_of) == "" } }
seam.(3, "status", "error")
expect("an upcoming step in error shows the error glyph for its number") { soon.call { look.(3) == "error" && word.(3) == "error" } }
seam.(3, "status", nil)
expect("cleared, the upcoming step shows its number and says nothing") { soon.call { look.(3) == "number 4" && word.(3) == "" } }

seam.(1, "indicator", "number")
expect("a script's number indicator: the badge with the step's number") { soon.call { look.(1) == "number 2" && attr(live_step.(1), "data-indicator") == "number" } }
seam.(1, "indicator", "none")
expect("none hides the indicator and marks the step none, which drops its gutter") { soon.call { look.(1) == "hidden" && attr(live_step.(1), "data-indicator") == "none" } }
seam.(1, "indicator", "checking")
expect("a declared glyph: the spinner, from the template") do
  soon.call do
    look.(1) == "astryx-component-spinner" && attr(live_step.(1), "data-indicator") == "custom" &&
      attr("#{live_step.(1)} [data-slot='astryx-component-stepper-indicator']", "data-astryx-component-stepper-glyph") == "checking"
  end
end
seam.(1, "status", "error")
expect("a declared glyph with an error status takes the error colour") { soon.call { colour.(live_step.(1)) == colour.("#astryx-stepper-demo-status #{step_slot}[data-index='2']") } }
seam.(1, "status", nil)
seam.(1, "indicator", "nothing-declared")
expect("an indicator the stepper does not know draws auto") { soon.call { look.(1) == "check" && attr(live_step.(1), "data-indicator") == "auto" } }
js(%(void (() => { const button = document.createElement("button"); button.type = "button"; button.id = "astryx-stepper-probe-command";
  button.setAttribute("command", "--indicator"); button.setAttribute("commandfor", "astryx-stepper-demo-live"); button.value = "1 number";
  document.body.append(button); button.click(); })()))
expect("a button's --indicator command does the same as a script") { soon.call { look.(1) == "number 2" } }
js(%(void (() => { const button = document.getElementById("astryx-stepper-probe-command"); button.value = "1 auto"; button.click(); button.remove(); })()))
expect("and --indicator auto brings the check back") { soon.call { look.(1) == "check" && attr(live_step.(1), "data-astryx-component-stepper-indicator").nil? } }

seam.(3, "disabled", "")
expect("a script's disabled: dimmed, aria-disabled, and \"unavailable\" when narrow") do
  soon.call do
    attr("#{live_step.(3)} #{target_slot}", "aria-disabled") == "true" && !attr(live_step.(3), "data-disabled").nil? &&
      !attr("#{live_step.(3)} [data-slot='astryx-component-stepper-label']", "data-disabled").nil? &&
      narrow_name.(3).end_with?(" unavailable")
  end
end
before = clicks.()
click "#{live_step.(3)} #{target_slot}"
expect("a press on it does nothing") { stays.call { clicks.() == before && current.(live) == "2" } }
seam.(3, "disabled", nil)
expect("enabled again, its button takes presses") do
  soon.call do
    attr("#{live_step.(3)} #{target_slot}", "aria-disabled").nil? &&
      !narrow_name.(3).include?("unavailable")
  end
end
seam.(3, "status", "warning")
click "#{live_step.(3)} #{target_slot}"
expect("a move keeps a step's status: Review current, still \"warning\" and named so") do
  soon.call { clicks.().end_with?("astryx-stepper-demo-live:3") && current.(live) == "3" && look.(3) == "current" && word.(3) == "warning" && name_of.(3) == "Go to step 4: Review, warning" }
end
expect("and the step left reads as done") { soon.call { word.(2) == "completed" && name_of.(2) == "Go to step 3: Payment, completed" } }
seam.(3, "status", nil)
click "#{live_step.(2)} #{target_slot}"
expect("back on Payment, Review is upcoming and silent") { soon.call { current.(live) == "2" && word.(3) == "" && look.(3) == "number 4" } }

# A value written while the controller is away is painted when it connects.
js(%(void (() => { const stepper = document.querySelector(#{live.to_json});
  window.astryxStepperAway = { stepper, parent: stepper.parentNode, next: stepper.nextSibling }; stepper.remove(); })()))
wait 0.3
js(%(void (() => { const { stepper, parent, next } = window.astryxStepperAway;
  stepper.querySelector("[data-index='0']").setAttribute("data-astryx-component-stepper-status", "error"); parent.insertBefore(stepper, next); })()))
expect("a status written before connect shows on connect") { soon.call { look.(0) == "error" && word.(0) == "error" && name_of.(0) == "Go to step 1: Cart, error" } }
seam.(0, "status", nil)
expect("and clears as any other") { soon.call { look.(0) == "check" && word.(0) == "completed" } }
