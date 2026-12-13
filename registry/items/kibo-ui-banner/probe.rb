# frozen_string_literal: true

# Close hides one banner and says so once; the others stay; the action is a
# real button; Tab reaches close and Enter closes. Every state that follows
# an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
root = ->(id) { "##{id}" }
close = ->(id) { %(##{id} [data-slot="kibo-ui-banner-close"]) }
shown = ->(id) { js(%((() => { const el = document.getElementById("#{id}"); return !el.hidden && getComputedStyle(el).display !== "none"; })())) }
events = -> { js("window.kiboBannerCloses") }

js(%((() => { window.kiboBannerCloses = []; document.addEventListener("community--kibo-ui-banner:close", (event) => window.kiboBannerCloses.push(event.target.id)); return true; })()))

expect("every banner shows") do
  %w[kibo-ui-banner-default kibo-ui-banner-inset kibo-ui-banner-red kibo-ui-banner-orange kibo-ui-banner-green].all? { |id| shown.call(id) }
end
expect("the action is a real button") do
  js(%(document.querySelector('#kibo-ui-banner-default [data-slot="kibo-ui-banner-action"]').tagName)) == "BUTTON"
end
expect("the close button has a name") { attr(close.call("kibo-ui-banner-default"), "aria-label") == "Close banner" }

click close.call("kibo-ui-banner-default")
expect("close hides the banner") { soon.call { !shown.call("kibo-ui-banner-default") } }
expect("and the visible value is false") { attr(root.call("kibo-ui-banner-default"), "data-community--kibo-ui-banner-visible-value") == "false" }
expect("and dispatches close once") { soon.call { events.call == [ "kibo-ui-banner-default" ] } }
expect("a second banner is untouched") { shown.call("kibo-ui-banner-inset") && shown.call("kibo-ui-banner-red") }

js(%(document.getElementById("kibo-ui-banner-default").setAttribute("data-community--kibo-ui-banner-visible-value", "true")))
expect("writing the visible value shows it again with no event") { soon.call { shown.call("kibo-ui-banner-default") && events.call.length == 1 } }

js(%(document.querySelector('#kibo-ui-banner-inset [data-slot="kibo-ui-banner-action"]').focus()))
press "Tab"
expect("Tab from the action reaches close") do
  soon.call { js(%(document.activeElement === document.querySelector('#kibo-ui-banner-inset [data-slot="kibo-ui-banner-close"]'))) }
end
press "Enter"
expect("Enter closes the inset banner") { soon.call { !shown.call("kibo-ui-banner-inset") && events.call == [ "kibo-ui-banner-default", "kibo-ui-banner-inset" ] } }
expect("the others stay") { shown.call("kibo-ui-banner-default") && shown.call("kibo-ui-banner-orange") }
