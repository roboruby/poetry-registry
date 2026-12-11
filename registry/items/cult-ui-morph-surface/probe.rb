# frozen_string_literal: true

# The first surface: a click opens it to 360 by 200 and focuses the field,
# Escape closes it and gives focus back to the trigger, a click outside
# closes it, and Cmd+Enter sends (closing it, with the check in the dot
# for 1.5 s) while a blank field is refused. The controlled surface is
# moved by the page's button, whose words follow its aria-expanded. Tab
# reaches a trigger and Enter opens it. With motion on, the surface
# springs and the dot travels on its own spring; the slow surface's
# springs are worked out for its speed.
slot = ->(name, part) { "#morph-surface-#{name} [data-slot='cult-ui-morph-surface-#{part}']" }
root = ->(name) { "#morph-surface-#{name}" }
box = ->(selector) { js(%{(() => { const b = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [b.left, b.top, b.width, b.height]; })()}) }
height = ->(name) { box.call(slot.call(name, "panel"))[3].round }
style = ->(selector, property) { js(%{getComputedStyle(document.querySelector(#{selector.to_json})).#{property}}) }
focused = ->(selector) { js(%{document.activeElement === document.querySelector(#{selector.to_json})}) }
events = -> { js("window.morphEvents") }
poll = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Meta held as a modifier while Enter is typed.
meta_enter = lambda do
  @page.keyboard.hold(:meta) { @page.keyboard.type(:enter) }
  sleep 0.2
end

js(<<~JS)
  (() => {
    window.morphEvents = [];
    for (const name of ["open", "close", "submit", "success"]) {
      document.addEventListener(`community--cult-ui-morph-surface:${name}`, (event) => {
        const entry = [event.target.id, name];
        if (event.detail && event.detail.message !== undefined) entry.push(event.detail.message);
        window.morphEvents.push(entry);
      });
    }
  })()
JS

expect("at rest the bar is 360 by 44 with 20 px corners") do
  box.call(slot.call("default", "panel"))[2].round == 360 && height.call("default") == 44 &&
    style.call(slot.call("default", "panel"), "borderTopLeftRadius") == "20px"
end
expect("the root keeps the open size, 360 by 200") { box.call(root.call("default"))[2..3].map(&:round) == [ 360, 200 ] }
expect("the form is hidden while closed") { !visible?(slot.call("default", "field")) }

click slot.call("default", "title")
expect("a click on the bar opens it to 360 by 200") { poll.call { height.call("default") == 200 } }
expect("with 14 px corners") { style.call(slot.call("default", "panel"), "borderTopLeftRadius") == "14px" }
expect("and focuses the field") { focused.call(slot.call("default", "field")) }
expect("the bar under the form is inert, its trigger expanded") do
  js(%{document.querySelector(#{slot.call("default", "dock").to_json}).inert}) && attr(slot.call("default", "trigger"), "aria-expanded") == "true"
end
expect("the form's dot sits at its top left, 8 px") do
  panel = box.call(slot.call("default", "panel"))
  dot = box.call(slot.call("default", "form-dot"))
  (dot[0] - panel[0]).round == 16 && (dot[1] - panel[1] - 18.5).abs < 0.6 && dot[2].round == 8
end
expect("the field is named by the trigger's words") { js(%{document.querySelector(#{slot.call("default", "field").to_json}).labels[0].textContent}) == "Feedback" }
shot("open")

press "Escape"
expect("Escape closes it") { poll.call { height.call("default") == 44 && attr(root.call("default"), "data-open") == "false" } }
expect("and focus goes back to the trigger") { poll.call { focused.call(slot.call("default", "trigger")) } }
expect("open and close were dispatched") { events.call == [ %w[morph-surface-default open], %w[morph-surface-default close] ] }

click slot.call("default", "trigger")
expect("the trigger opens it again") { poll.call { height.call("default") == 200 } }
click text: "Default Usage"
expect("a click outside closes it") { poll.call { height.call("default") == 44 } }

click slot.call("default", "trigger")
poll.call { focused.call(slot.call("default", "field")) }
type "Love the new surface"
meta_enter.call
expect("Cmd+Enter sends: the surface closes") { poll.call { height.call("default") == 44 } }
expect("submit carried the message, then success") do
  events.call.last(3) == [ [ "morph-surface-default", "submit", "Love the new surface" ], %w[morph-surface-default close],
                           %w[morph-surface-default success] ]
end
expect("the check shows in the dot") do
  attr(root.call("default"), "data-success") == "true" && style.call(slot.call("default", "check"), "opacity") == "1"
end
expect("and leaves about 1.5 s later") do
  poll.call(2.5) { attr(root.call("default"), "data-success") == "false" && style.call(slot.call("default", "check"), "opacity") == "0" }
end

click slot.call("default", "trigger")
poll.call { height.call("default") == 200 }
expect("the field opens empty") { value(slot.call("default", "field")) == "" }
sent = events.call.size
meta_enter.call
expect("Cmd+Enter in the blank field is refused: it stays open") do
  height.call("default") == 200 && attr(root.call("default"), "data-open") == "true" && events.call.size == sent
end
press "Escape"
poll.call { height.call("default") == 44 }

toggle = "[commandfor='morph-surface-controlled']"
expect("the page's button reads Open Morph Surface") { text(toggle) == "Open Morph Surface" }
click toggle
expect("it opens the controlled surface") { poll.call { height.call("controlled") == 200 } }
expect("its words flip to Close Morph Surface, aria-expanded true") do
  text(toggle) == "Close Morph Surface" && attr(toggle, "aria-expanded") == "true"
end
click toggle
expect("a second press closes it") { poll.call { height.call("controlled") == 44 } }
expect("and its words flip back") { text(toggle) == "Open Morph Surface" && attr(toggle, "aria-expanded") == "false" }

js(%{void document.querySelector(#{slot.call("labels", "trigger").to_json}).scrollIntoView({ block: "center" })})
wait 0.2
focus slot.call("default", "trigger")
press "Tab"
expect("Tab reaches the next surface's trigger") { focused.call(slot.call("labels", "trigger")) }
press "Enter"
expect("and Enter opens it, focusing its field") do
  poll.call { height.call("labels") == 200 } && poll.call { focused.call(slot.call("labels", "field")) }
end
press "Escape"
poll.call { height.call("labels") == 44 }

expect("the custom size rests as wide as its bar, 48 high") do
  size = box.call(slot.call("size", "panel"))
  size[2].round.between?(220, 300) && size[3].round == 48
end

js("document.documentElement.dataset.motion = 'full'")
expect("the slow surface's springs are worked out for speed 2") do
  style.call(root.call("slow"), "getPropertyValue('--cult-ui-morph-surface-surface-duration')").strip == "1029ms"
end
# What runs on the surface: [property, duration, delay] for each
# transition. And a dot's flight: [duration, first translate, first scale].
running = lambda do |selector|
  js(%{Array.from(document.querySelector(#{selector.to_json}).getAnimations()).filter((a) => a.transitionProperty)} +
     %{.map((a) => [a.transitionProperty, Math.round(a.effect.getTiming().duration), a.effect.getTiming().delay])})
end
flight = lambda do |selector|
  js(<<~JS)
    (() => {
      const a = document.querySelector(#{selector.to_json}).getAnimations().find((x) => !x.transitionProperty);
      if (!a) return null;
      const k = a.effect.getKeyframes();
      return [Math.round(a.effect.getTiming().duration), k[0].translate, k[0].scale];
    })()
  JS
end
js(%{document.querySelector(#{slot.call("default", "trigger").to_json}).click()})
opening = running.call(slot.call("default", "panel"))
arriving = flight.call(slot.call("default", "form-dot"))
note("opening, the surface's transitions", opening)
note("opening, the form dot's flight", arriving)
expect("with motion on, the height and corners spring over 447 ms, at once") do
  opening.include?([ "height", 447, 0 ]) && opening.include?([ "border-top-left-radius", 447, 0 ])
end
expect("the form's dot flies in from the bar's, 2.5 times its size, on the dot's 380 ms spring") do
  arriving && arriving[0] == 380 && arriving[2].to_f == 2.5
end
expect("it arrives at 200") { poll.call { height.call("default") == 200 } }
expect("and settles there") { poll.call { running.call(slot.call("default", "panel")).empty? } }
press "Escape"
closing = running.call(slot.call("default", "panel"))
leaving = flight.call(slot.call("default", "dot"))
note("closing, the surface's transitions", closing)
note("closing, the bar dot's flight", leaving)
expect("closing, the surface waits 80 ms") { closing.include?([ "height", 447, 80 ]) }
expect("and the bar's dot flies back from the form's, at 0.4 of its size") { leaving && leaving[0] == 380 && leaving[2].to_f == 0.4 }
expect("the surface returns to 44") { poll.call { height.call("default") == 44 } }
js("delete document.documentElement.dataset.motion")
