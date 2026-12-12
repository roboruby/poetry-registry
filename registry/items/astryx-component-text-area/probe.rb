# frozen_string_literal: true

# The text area's behaviour: typing dispatches change with the value and
# updates the counter at once; past the limit the counter turns to the
# error look and the textarea is invalid, with the characters over the
# limit announced; Enter inserts a line and dispatches nothing else; rows
# set the height; a disabled field keeps its tab stop, takes no key and
# explains itself on focus; a read only field posts its text; a busy field
# is aria-busy and announces itself.
field = ->(name) { "astryx-text-area-demo-#{name}" }
area = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-text-area"]:has(##{field.call(name)})) }
counter = ->(name) { "#{root.call(name)} [data-slot='astryx-component-text-area-counter']" }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.3
end
events = ->(name) { JSON.parse(js(%(JSON.stringify(window.textAreaEvents.filter((e) => e.id === #{field.call(name).to_json}).map((e) => e.value))))) }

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
  window.textAreaEvents = [];
  window.textAreaEnters = 0;
  document.addEventListener("community--astryx-component-text-area:change", (event) => {
    window.textAreaEvents.push({ id: event.target.querySelector("textarea")?.id, value: event.detail.value });
  });
  document.addEventListener("community--astryx-component-text-area:enter", () => { window.textAreaEnters += 1; });
  return true;
  })()
JS

box_height = ->(name) { js(%(document.querySelector('#{root.call(name)} .astryx-component-text-area-box').getBoundingClientRect().height)).round }
expect("three rows make a 70px box") { box_height.call("description") == 70 }
expect("the label names the textarea") do
  js(%(document.getElementById(#{field.call("description").to_json}).labels[0]?.textContent.trim())) == "Description"
end
expect("a required field sets aria-required") { attr(area.call("required"), "aria-required") == "true" && attr(area.call("description"), "aria-required").nil? }
expect("the error status sets aria-invalid and the message describes the textarea") do
  attr(area.call("error"), "aria-invalid") == "true" && attr(area.call("error"), "aria-describedby").to_s.include?("#{field.call("error")}-status") &&
    attr(area.call("success"), "aria-invalid").nil?
end
expect("an error with no message is described by hidden text") do
  attr(area.call("bare"), "aria-invalid") == "true" && text("##{field.call("bare")}-status") == "Invalid value"
end
expect("the start icon sits on the first row, not centred") do
  js(%(document.querySelector('#{root.call("notes")} [data-slot="astryx-component-text-area-icon"]').getBoundingClientRect().top - document.querySelector('#{root.call("notes")} .astryx-component-text-area-box').getBoundingClientRect().top)).round <= 10
end

# The counter.
update = area.call("update")
reach.call("update")
expect("the counter shows the count at load") { text(counter.call("update")) == "110/280" }
focus(update)
type("!")
expect("typing updates the counter at once and dispatches change with the value") do
  soon.call { text(counter.call("update")) == "111/280" && events.call("update").last.to_s.length == 111 && events.call("update").length == 1 }
end
expect("the textarea is described by the counter") { attr(update, "aria-describedby").to_s.include?("#{field.call("update")}-counter") }
expect("under the limit the counter is not in the error look") { attr(counter.call("update"), "data-over").nil? && attr(update, "aria-invalid").nil? }

# Past the limit.
over = area.call("over")
expect("a value past its limit starts in the error look") do
  text(counter.call("over")) == "64/20" && !attr(counter.call("over"), "data-over").nil? && attr(over, "aria-invalid") == "true"
end
colour = js(%(getComputedStyle(document.querySelector(#{counter.call("over").to_json})).color))
muted = js(%(getComputedStyle(document.querySelector(#{counter.call("update").to_json})).color))
expect("past the limit the counter takes the error colour, not the muted one") { colour != muted }
expect("the warning mark shows past the limit only") do
  visible?("#{counter.call("over")} [data-slot='astryx-component-text-area-counter-icon']") && !visible?("#{counter.call("update")} [data-slot='astryx-component-text-area-counter-icon']")
end
reach.call("over")
focus(over)
js(%(void document.getElementById(#{field.call("over").to_json}).select()))
press("Delete")
type("twenty characters ok")
expect("typing back under the limit clears the error look") do
  soon.call { text(counter.call("over")) == "20/20" && attr(counter.call("over"), "data-over").nil? && attr(over, "aria-invalid").nil? }
end
type("!")
expect("one character over is announced at once, in the singular") do
  soon.call { text("#{root.call("over")} [data-slot='astryx-component-text-area-alert']") == "1 character over the limit" }
end
expect("a graphemes counts once: a flag is one character") do
  js(%(void (document.getElementById(#{field.call("over").to_json}).value = "")))
  type("\u{1F1EB}\u{1F1F7}")
  soon.call { text(counter.call("over")) == "1/20" }
end

# Enter.
description = area.call("description")
reach.call("description")
focus(description)
type("Ada")
press("Enter")
type("Lovelace")
expect("Enter inserts a new line and dispatches no enter event") do
  soon.call { value(description) == "Ada\nLovelace" && js("window.textAreaEnters").to_i.zero? }
end
expect("each keystroke dispatches change with the whole value") { soon.call { events.call("description").last == "Ada\nLovelace" } }

# Read only.
readonly = area.call("readonly")
expect("a read only field shows its text and posts it") { !attr(readonly, "readonly").nil? && attr(readonly, "name") == "readonly" && value(readonly) == "Kept and posted, never edited." }
reach.call("readonly")
focus(readonly)
type("x")
expect("a read only field takes no typing") { stays.call { value(readonly) == "Kept and posted, never edited." } }

# Disabled.
locked = area.call("locked")
reach.call("locked")
expect("the disabled field keeps aria-disabled, reads only and posts nothing") do
  attr(locked, "aria-disabled") == "true" && !attr(locked, "readonly").nil? && attr(locked, "name").nil? && attr(locked, "disabled").nil?
end
focus(locked)
expect("it holds focus, so its tab stop stays") { js("document.activeElement.id") == field.call("locked") }
type("zzz")
press("Enter")
expect("typing changes nothing and dispatches nothing") { stays.call { value(locked) == "Submitted on Friday." && events.call("locked").empty? } }
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "Notes are locked after submission") } }
expect("and describes the textarea") { attr(locked, "aria-describedby").to_s.include?("#{field.call("locked")}-disabled-reason") }

# Busy.
expect("a loading field is aria-busy, shows a spinner and announces it") do
  attr(area.call("loading"), "aria-busy") == "true" && count("#{root.call("loading")} [data-slot='astryx-component-text-area-spinner']") == 1 &&
    soon.call { text("#{root.call("loading")} [data-slot='astryx-component-text-area-announcement']") == "Loading" }
end
