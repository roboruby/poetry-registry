# frozen_string_literal: true

# The text input's behaviour: typing dispatches change with the value; the
# clear button shows only with text, empties, dispatches "" and refocuses;
# Enter dispatches enter; a disabled field keeps its tab stop, takes no
# typing and explains itself on focus; a read only field posts its value
# and has no clear button; required and the error status set their aria
# attributes; a busy field is aria-busy and announces itself.
field = ->(name) { "astryx-text-input-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-text-input"]:has(##{field.call(name)})) }
clear = ->(name) { "#{root.call(name)} [data-slot='astryx-component-text-input-clear']" }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.3
end
select_all = ->(name) { js(%(void document.getElementById(#{field.call(name).to_json}).select())) }
events = ->(kind, name) { JSON.parse(js(%(JSON.stringify(window.textInputEvents.filter((e) => e.kind === #{kind.to_json} && e.id === #{field.call(name).to_json}).map((e) => e.value))))) }

soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

js(<<~JS)
  (() => {
  window.textInputEvents = [];
  for (const kind of ["change", "enter"]) {
    document.addEventListener("community--astryx-component-text-input:" + kind, (event) => {
      window.textInputEvents.push({ kind, id: event.target.querySelector("input")?.id, value: event.detail.value });
    });
  }
  return true;
  })()
JS

height = ->(name) { js(%(document.querySelector('#{root.call(name)} .astryx-component-text-input-box').getBoundingClientRect().height)).round }
expect("the boxes are 28, 32 and 36px tall") { height.call("small") == 28 && height.call("medium") == 32 && height.call("large") == 36 }
expect("the types reach the inputs") do
  attr(input.call("password"), "type") == "password" && attr(input.call("work-email"), "type") == "email" && attr(input.call("search"), "type") == "search"
end
expect("a required field sets aria-required, an optional one does not") do
  attr(input.call("username"), "aria-required") == "true" && attr(input.call("nickname"), "aria-required").nil?
end
expect("the error status sets aria-invalid and the message describes the input") do
  attr(input.call("error"), "aria-invalid") == "true" && attr(input.call("error"), "aria-describedby").to_s.include?("#{field.call("error")}-status") &&
    attr(input.call("success"), "aria-invalid").nil?
end
expect("an error with no message is described by hidden text") do
  attr(input.call("bare"), "aria-invalid") == "true" && text("##{field.call("bare")}-status") == "Invalid value"
end
expect("the label names the input") do
  js(%(document.getElementById(#{field.call("name").to_json}).labels[0]?.textContent.trim())) == "Name"
end

# Typing dispatches change.
name = input.call("name")
reach.call("name")
focus(name)
type("Ada")
expect("typing dispatches a change per keystroke, ending with the value") { soon.call { events.call("change", "name").last == "Ada" && events.call("change", "name").length == 3 } }
press("Enter")
expect("Enter dispatches enter with the value") { soon.call { events.call("enter", "name") == [ "Ada" ] } }

# The clear button.
search = input.call("search")
reach.call("search")
expect("the clear button is hidden while the field is empty") { !visible?(clear.call("search")) }
focus(search)
type("ruby")
expect("typing shows the clear button") { soon.call { visible?(clear.call("search")) } }
expect("the clear button is named after the field") { attr(clear.call("search"), "aria-label") == "Clear Search projects" }
click(clear.call("search"))
expect("clear empties the input, dispatches an empty change and refocuses") do
  soon.call { value(search).empty? && events.call("change", "search").last == "" && js("document.activeElement.id") == field.call("search") && !visible?(clear.call("search")) }
end
expect("a field set at load shows its clear button") { visible?(clear.call("filter")) }

# Composition does not enter.
js(%(void document.getElementById(#{field.call("name").to_json}).dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", isComposing: true, bubbles: true, cancelable: true }))))
expect("Enter while composing dispatches nothing") { stays.call { events.call("enter", "name").length == 1 } }

# Read only.
readonly = input.call("readonly")
expect("a read only field shows its text, posts it and has no clear button") do
  !attr(readonly, "readonly").nil? && attr(readonly, "name") == "readonly" && value(readonly) == "sarah@example.com" && count(clear.call("readonly")).zero?
end
reach.call("readonly")
focus(readonly)
type("x")
expect("a read only field takes no typing") { stays.call { value(readonly) == "sarah@example.com" } }

# Disabled with a reason.
locked = input.call("locked")
reach.call("locked")
expect("the disabled field keeps aria-disabled, reads only and posts nothing") do
  attr(locked, "aria-disabled") == "true" && !attr(locked, "readonly").nil? && attr(locked, "name").nil?
end
focus(locked)
expect("it holds focus, so its tab stop stays") { js("document.activeElement.id") == field.call("locked") }
type("zzz")
press("Enter")
expect("typing changes nothing and dispatches nothing") { stays.call { value(locked) == "Sarah Chen" && events.call("change", "locked").empty? && events.call("enter", "locked").empty? } }
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "You need the Editor role to change this") } }
expect("and describes the input") { attr(locked, "aria-describedby").to_s.include?("#{field.call("locked")}-disabled-reason") }

# Busy.
loading = input.call("loading")
expect("a loading field is aria-busy, shows a spinner and announces it") do
  attr(loading, "aria-busy") == "true" && count("#{root.call("loading")} [data-slot='astryx-component-text-input-spinner']") == 1 &&
    soon.call { text("#{root.call("loading")} [data-slot='astryx-component-text-input-announcement']") == "Loading" }
end
