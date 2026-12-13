# frozen_string_literal: true

# The steps are tabs over the current step's panel. A click on a step makes
# it current: its panel shows, the steps before it read completed, and
# change fires once. The arrows move focus along the tabs (wrapping, past a
# disabled one) without choosing; Enter or Space chooses; Home and End go
# to the ends. A disabled step takes no click. Next and Previous move a
# stepper by command, fire change once each and are disabled at the ends.
# A step's loading view shows only while it is current. A value written by
# a script repaints with no event. Every state that follows an event is
# polled until it holds.

# Polls until the block holds or about three seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Holds only if the block stays true for most of a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 0.8
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

item = "[data-slot='reui-stepper-item']"
# Each step's state, in order.
states = ->(id) { js(%(Array.from(document.querySelectorAll("##{id} #{item}")).map((step) => step.dataset.state).join(","))) }
# The steps whose panels show.
shown = lambda do |id|
  js(%(Array.from(document.querySelectorAll("##{id} [role='tabpanel']")).filter((panel) => !panel.hidden && panel.checkVisibility()).map((panel) => panel.dataset.step).join(",")))
end
current = ->(id) { attr("##{id}", "data-community--reui-stepper-value-value").to_i }
focused = -> { js("document.activeElement ? document.activeElement.id : ''") }
# Whether a view of a step's indicator is drawn; for its children, whether
# they are shown rather than clipped away for a screen reader alone.
drawn = lambda do |id, step, view|
  if view == "children"
    js(%((() => { const element = document.querySelector("##{id} #{item}[data-step='#{step}'] [data-slot='reui-stepper-indicator-children']");
      return !!element && getComputedStyle(element).clipPath === "none"; })()))
  else
    js(%((() => { const element = document.querySelector("##{id} #{item}[data-step='#{step}'] [data-view='#{view}']"); if (!element) return false;
      const box = element.getBoundingClientRect(); return getComputedStyle(element).display !== "none" && box.width > 1 && box.height > 1; })()))
  end
end
command = ->(id, name) { %([commandfor="#{id}"][command="--#{name}"]) }

js(%(void (() => { window.reuiStepperChanges = [];
  document.addEventListener("community--reui-stepper:change", (event) => window.reuiStepperChanges.push(event.target.id + ":" + event.detail.value)); })()))
changes = -> { js("window.reuiStepperChanges.join(',')") }

stepper = "reui-stepper-default"
expect("the server renders step 2 current: step 1 completed, its panel alone shown") do
  states.(stepper) == "completed,active,inactive,inactive" && shown.(stepper) == "2"
end
expect("tab 2 is selected and holds the Tab stop") do
  attr("##{stepper}-tab-2", "aria-selected") == "true" && attr("##{stepper}-tab-2", "tabindex") == "0" &&
    attr("##{stepper}-tab-1", "tabindex") == "-1" && attr("##{stepper}-tab-1", "aria-selected") == "false"
end
expect("the steps sit in a tablist, each tab controlling the panel labelled by it") do
  attr("##{stepper} [data-slot='reui-stepper-nav']", "role") == "tablist" &&
    attr("##{stepper}-tab-3", "aria-controls") == "#{stepper}-panel-3" &&
    attr("##{stepper}-panel-3", "aria-labelledby") == "#{stepper}-tab-3" && attr("##{stepper}-panel-3", "role") == "tabpanel"
end

click "##{stepper}-tab-3"
expect("a click on step 3 makes it current") { soon.call { current.(stepper) == 3 } }
expect("its panel shows, and no other") { soon.call { shown.(stepper) == "3" } }
expect("the steps before it read completed, on the item and its parts") do
  soon.call do
    states.(stepper) == "completed,completed,active,inactive" &&
      attr("##{stepper} #{item}[data-step='2'] [data-slot='reui-stepper-separator']", "data-state") == "completed" &&
      attr("##{stepper}-tab-3", "aria-selected") == "true" && attr("##{stepper}-tab-3", "tabindex") == "0" &&
      attr("##{stepper}-tab-2", "tabindex") == "-1"
  end
end
expect("and change fires once with { value: 3 }") { soon.call { changes.call == "#{stepper}:3" } }
click "##{stepper}-tab-3"
expect("a second click on the current step fires nothing more") { stays.call { changes.call == "#{stepper}:3" } }

focus "##{stepper}-tab-3"
press "ArrowRight"
expect("ArrowRight moves focus to tab 4 and chooses nothing") { soon.call { focused.call == "#{stepper}-tab-4" } && current.(stepper) == 3 }
press "ArrowRight"
expect("ArrowRight on the last tab wraps to the first") { soon.call { focused.call == "#{stepper}-tab-1" } && current.(stepper) == 3 }
press "Enter"
expect("Enter makes step 1 current") do
  soon.call { current.(stepper) == 1 && shown.(stepper) == "1" && states.(stepper) == "active,inactive,inactive,inactive" }
end
press "ArrowLeft"
expect("ArrowLeft on the first tab wraps to the last") { soon.call { focused.call == "#{stepper}-tab-4" } }
press "Home"
expect("Home goes to the first tab") { soon.call { focused.call == "#{stepper}-tab-1" } }
press "End"
expect("End goes to the last tab") { soon.call { focused.call == "#{stepper}-tab-4" } }
@page.keyboard.type(:space)
expect("Space makes step 4 current") { soon.call { current.(stepper) == 4 && shown.(stepper) == "4" } }
expect("each pick fired change once") { soon.call { changes.call == "#{stepper}:3,#{stepper}:1,#{stepper}:4" } }

js(%(void document.getElementById("#{stepper}").setAttribute("data-community--reui-stepper-value-value", "2")))
expect("a value written by a script repaints") { soon.call { shown.(stepper) == "2" && states.(stepper) == "completed,active,inactive,inactive" } }
expect("and fires no change") { stays.call { changes.call == "#{stepper}:3,#{stepper}:1,#{stepper}:4" } }

stepper = "reui-stepper-indicators"
expect("step 2 is current and loading: its loading view shows") do
  drawn.(stepper, 2, "loading") && !drawn.(stepper, 2, "completed") &&
    attr("##{stepper} #{item}[data-step='2']", "data-loading") == "true"
end
expect("step 1 shows the check, its children stepping aside") { drawn.(stepper, 1, "completed") && !drawn.(stepper, 1, "children") }
expect("step 3 shows its children and no view") { drawn.(stepper, 3, "children") && !drawn.(stepper, 3, "completed") }
click "##{stepper}-tab-3"
expect("once step 3 is current, step 2 shows the check and no longer loads") do
  soon.call do
    drawn.(stepper, 2, "completed") && !drawn.(stepper, 2, "loading") &&
      attr("##{stepper} #{item}[data-step='2']", "data-loading").nil? && attr("##{stepper}-tab-2", "data-loading") == "false"
  end
end
click "##{stepper}-tab-2"
expect("current again, step 2 loads again") { soon.call { drawn.(stepper, 2, "loading") && !drawn.(stepper, 2, "completed") } }

stepper = "reui-stepper-disabled"
before = changes.call
expect("the disabled step's tab is disabled") { js(%(document.getElementById("#{stepper}-tab-3").disabled)) }
click "##{stepper}-tab-3"
expect("a click on the disabled step changes nothing") { stays.call { current.(stepper) == 2 && shown.(stepper) == "2" && changes.call == before } }
focus "##{stepper}-tab-2"
press "ArrowRight"
expect("ArrowRight passes over the disabled tab") { soon.call { focused.call == "#{stepper}-tab-4" } }
press "ArrowLeft"
expect("and so does ArrowLeft") { soon.call { focused.call == "#{stepper}-tab-2" } }

stepper = "reui-stepper-controlled"
before = changes.call
click command.(stepper, "next")
expect("Next moves the controlled stepper to step 3") { soon.call { current.(stepper) == 3 && shown.(stepper) == "3" } }
expect("and fires change once") { soon.call { changes.call == "#{before},#{stepper}:3" } }
click command.(stepper, "previous")
expect("Previous moves it back to step 2, with one change") do
  soon.call { current.(stepper) == 2 && shown.(stepper) == "2" && changes.call == "#{before},#{stepper}:3,#{stepper}:2" }
end
click command.(stepper, "next")
click command.(stepper, "next")
expect("Next twice reaches the last step, and Next is disabled there") do
  soon.call { current.(stepper) == 4 && js(%(document.querySelector('#{command.(stepper, "next")}').disabled)) }
end
click command.(stepper, "previous")
expect("one step back, Next can be used again") do
  soon.call { current.(stepper) == 3 && !js(%(document.querySelector('#{command.(stepper, "next")}').disabled)) }
end

stepper = "reui-stepper-bar"
expect("on step 1, Back is disabled and the counter reads 1") do
  js(%(document.querySelector('#{command.(stepper, "previous")}').disabled)) && text(%([data-reui-stepper-for="#{stepper}"])) == "1"
end
click command.(stepper, "next")
expect("Next moves the bar to step 2, the counter follows and Back comes back") do
  soon.call do
    current.(stepper) == 2 && text(%([data-reui-stepper-for="#{stepper}"])) == "2" &&
      !js(%(document.querySelector('#{command.(stepper, "previous")}').disabled))
  end
end
