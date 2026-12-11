# frozen_string_literal: true

# The Feedback form: a click grows it to 364 by 192 around the trigger and
# focuses its textarea, Escape closes it and gives focus back to the
# trigger, a press outside closes it, and the chevron closes it. An empty
# send is refused; text and Cmd+Enter show the spinner at once, "Feedback
# Received" about 1.5 s later, and the panel closes 1.8 s after that with
# its form reset. The other examples open to their own sizes, and the
# theme rows set the page's scheme and wear aria-pressed. With motion on,
# the surface and the stage grow on the 450 ms layout transition.
slot = ->(name, part) { "#popover-form-#{name} [data-slot='cult-ui-popover-form-#{part}']" }
root = ->(name) { "#popover-form-#{name}" }
box = ->(selector) { js(%{(() => { const b = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [b.left, b.top, b.width, b.height]; })()}) }
size = ->(selector) { box.call(selector)[2..3].map(&:round) }
center = ->(selector) { box.call(selector).then { |b| [ (b[0] + b[2] / 2).round, (b[1] + b[3] / 2).round ] } }
shown = ->(selector) { js(%{document.querySelector(#{selector.to_json}).checkVisibility({ visibilityProperty: true, opacityProperty: true })}) }
style = ->(selector, property) { js(%{getComputedStyle(document.querySelector(#{selector.to_json})).#{property}}) }
focused = ->(selector) { js(%{document.activeElement === document.querySelector(#{selector.to_json})}) }
opened = ->(name) { attr(root.call(name), "data-open") == "true" }
state = ->(name) { attr(root.call(name), "data-state") }
events = -> { js("window.popoverFormEvents") }
poll = lambda do |seconds = 3, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# Meta held as a modifier while Enter is typed, through the page's keyboard.
meta_enter = lambda do
  @page.keyboard.hold(:meta) { @page.keyboard.type(:enter) }
  sleep 0.15
end
into_view = lambda do |name|
  js(%{void document.querySelector(#{root.call(name).to_json}).scrollIntoView({ block: "center" })})
  wait 0.2
end

js(<<~JS)
  (() => {
    window.popoverFormEvents = [];
    for (const name of ["open", "close", "submit", "success"]) {
      document.addEventListener(`community--cult-ui-popover-form:${name}`, (event) => {
        const entry = [event.target.id, name];
        if (name === "submit") entry.push(event.detail.formData.get("feedback"));
        window.popoverFormEvents.push(entry);
      });
    }
    window.popoverFormScheme = [document.documentElement.classList.contains("dark"), localStorage.getItem("poetry-color-scheme")];
  })()
JS

expect("at rest every example is its trigger: no surface shows") { count("[data-slot='cult-ui-popover-form-surface']").zero? }
expect("the Feedback trigger is 36 px tall with 8 px corners") do
  size.call(slot.call("feedback", "trigger"))[1] == 36 && style.call(slot.call("feedback", "trigger"), "borderTopLeftRadius") == "8px"
end

into_view.call("feedback")
click slot.call("feedback", "trigger")
expect("a click opens it to 364 by 192") { poll.call { size.call(slot.call("feedback", "surface")) == [ 364, 192 ] } }
expect("centred on the trigger, with 10 px corners") do
  (center.call(slot.call("feedback", "surface")).zip(center.call(slot.call("feedback", "anchor"))).all? { |a, b| (a - b).abs <= 1 }) &&
    style.call(slot.call("feedback", "surface"), "borderTopLeftRadius") == "10px"
end
expect("and the textarea takes focus") { poll.call { focused.call("#popover-form-feedback textarea") } }
expect("the trigger is hidden and expanded") do
  !shown.call(slot.call("feedback", "trigger")) && attr(slot.call("feedback", "trigger"), "aria-expanded") == "true"
end
expect("the chevron sits in its notch at the panel's top centre") do
  surface = box.call(slot.call("feedback", "surface"))
  chevron = center.call(slot.call("feedback", "close"))
  (chevron[0] - (surface[0] + surface[2] / 2)).abs <= 1 && (chevron[1] - surface[1]).between?(0, 10)
end
expect("the stage is unscaled at the open size") { %w[none 1].include?(style.call(slot.call("feedback", "stage"), "scale")) }
shot("open")

press "Escape"
expect("Escape closes it") { poll.call { !opened.call("feedback") && !shown.call(slot.call("feedback", "surface")) } }
expect("and focus goes back to the trigger") { poll.call { focused.call(slot.call("feedback", "trigger")) } }
expect("open and close were dispatched") { events.call == [ %w[popover-form-feedback open], %w[popover-form-feedback close] ] }

click slot.call("feedback", "trigger")
poll.call { opened.call("feedback") }
corner = box.call(root.call("feedback"))
@page.mouse.click(x: corner[0] + 12, y: corner[1] + 12)
sleep 0.2
expect("a press outside closes it") { poll.call { !opened.call("feedback") } }

click slot.call("feedback", "trigger")
poll.call { focused.call("#popover-form-feedback textarea") }
click slot.call("feedback", "close")
expect("the chevron closes it") { poll.call { !opened.call("feedback") } }
expect("giving focus back to the trigger") { poll.call { focused.call(slot.call("feedback", "trigger")) } }

click slot.call("feedback", "trigger")
poll.call { focused.call("#popover-form-feedback textarea") }
sent = events.call.size
meta_enter.call
click slot.call("feedback", "submit")
expect("an empty send is refused, by Cmd+Enter or the button: it stays open and idle") do
  opened.call("feedback") && state.call("feedback") == "idle" && events.call.size == sent
end

focus "#popover-form-feedback textarea"
type "Love the new form"
meta_enter.call
expect("Cmd+Enter sends: the spinner shows at once") do
  state.call("feedback") == "loading" && style.call(slot.call("feedback", "spinner"), "opacity") == "1" &&
    style.call(slot.call("feedback", "submit-label"), "opacity") == "0"
end
expect("submit carried the field") { events.call.last == [ "popover-form-feedback", "submit", "Love the new form" ] }
expect("Feedback Received swaps in about 1.5 s later") do
  poll.call(2.5) { state.call("feedback") == "success" } && shown.call(slot.call("feedback", "success")) &&
    text(slot.call("feedback", "success")) == "Feedback Received Thank you for supporting our project!"
end
expect("the form and the chevron go in success") do
  !shown.call(slot.call("feedback", "content")) && !shown.call(slot.call("feedback", "notch"))
end
expect("the panel closes 1.8 s after that") { poll.call(2.8) { !opened.call("feedback") } }
expect("focus goes back to the trigger") { poll.call { focused.call(slot.call("feedback", "trigger")) } }
expect("and the form comes back empty once the panel has shrunk") do
  poll.call(1.5) { state.call("feedback") == "idle" } && value("#popover-form-feedback textarea") == ""
end
expect("submit, success and close were dispatched in that order") do
  events.call.last(3).map { _1[1] } == %w[submit success close]
end

into_view.call("contact")
click slot.call("contact", "trigger")
expect("Click Here opens to 364 by 372") { poll.call { size.call(slot.call("contact", "surface")) == [ 364, 372 ] } }
expect("with no field marked autofocus, the panel takes focus") { poll.call { focused.call(slot.call("contact", "surface")) } }
press "Tab"
expect("Tab reaches the chevron") { focused.call(slot.call("contact", "close")) }
press "Tab"
expect("and then the Name field") { focused.call("#popover-form-contact-name") }
press "Escape"
poll.call { !opened.call("contact") }

into_view.call("newsletter")
click slot.call("newsletter", "trigger")
expect("Newsletter Signup opens to 320 by 192") { poll.call { size.call(slot.call("newsletter", "surface")) == [ 320, 192 ] } }
shot("newsletter")
press "Escape"
poll.call { !opened.call("newsletter") }

into_view.call("theme")
click slot.call("theme", "trigger")
expect("Choose theme opens to 200 by 175") { poll.call { size.call(slot.call("theme", "surface")) == [ 200, 175 ] } }
pressed = ->(scheme) { attr("#popover-form-theme [value='#{scheme}']", "aria-pressed") }
expect("System is the chosen row at first") { pressed.call("system") == "true" && pressed.call("dark") == "false" }
click "#popover-form-theme [value='dark']"
expect("Dark presses its row and darkens the page") do
  pressed.call("dark") == "true" && pressed.call("system") == "false" && js("document.documentElement.classList.contains('dark')")
end
expect("the panel stays open") { opened.call("theme") }
click "#popover-form-theme [value='light']"
expect("Light presses its row and lightens the page") do
  pressed.call("light") == "true" && pressed.call("dark") == "false" && !js("document.documentElement.classList.contains('dark')")
end
click "#popover-form-theme [value='system']"
expect("System presses its row again") { pressed.call("system") == "true" && pressed.call("light") == "false" }
js(<<~JS)
  (() => {
    const [dark, stored] = window.popoverFormScheme;
    if (stored === null) localStorage.removeItem("poetry-color-scheme");
    else localStorage.setItem("poetry-color-scheme", stored);
    document.documentElement.classList.toggle("dark", dark);
  })()
JS
press "Escape"
poll.call { !opened.call("theme") }

js("document.documentElement.dataset.motion = 'full'")
into_view.call("feedback")
# What runs on an element: [property, duration] for each transition.
running = lambda do |selector|
  js(%{Array.from(document.querySelector(#{selector.to_json}).getAnimations()).filter((a) => a.transitionProperty)} +
     %{.map((a) => [a.transitionProperty, Math.round(a.effect.getTiming().duration)])})
end
js(%{document.querySelector(#{slot.call("feedback", "trigger").to_json}).click()})
surface_runs = running.call(slot.call("feedback", "surface"))
stage_runs = running.call(slot.call("feedback", "stage"))
note("opening, the surface's transitions", surface_runs)
note("opening, the stage's transitions", stage_runs)
expect("with motion on, the surface grows on the 450 ms layout transition") do
  surface_runs.include?([ "width", 450 ]) && surface_runs.include?([ "height", 450 ])
end
expect("and the stage's scale moves with it") { stage_runs.include?([ "--cult-ui-popover-form-progress", 450 ]) }
expect("it arrives at 364 by 192") { poll.call { size.call(slot.call("feedback", "surface")) == [ 364, 192 ] } }
press "Escape"
expect("and shrinks back into the trigger") do
  poll.call { size.call(slot.call("feedback", "surface")) == size.call(slot.call("feedback", "trigger")) && !shown.call(slot.call("feedback", "surface")) }
end
js("delete document.documentElement.dataset.motion")
