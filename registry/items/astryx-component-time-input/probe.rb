# frozen_string_literal: true

# The time input's behaviour: the field at rest in each form and size;
# the focused hint; ArrowUp from an empty field starting at the browser's
# clock and stepping a minute at a time; typed text committed as it reads
# and written back in the field's form on blur; text that reads as no time
# refused at Enter with Invalid time; a time past the bounds refused as
# soon as it is typed out; the arrows stopping at the bounds; the clear
# button; a host's warning replaced and a host's error kept; a time written
# by a host's script; a disabled field that takes no key and explains
# itself; the box alone.
field = ->(name) { "astryx-time-input-demo-#{name}" }
input = ->(name) { "##{field.call(name)}" }
root = ->(name) { %([data-slot="astryx-component-time-input"]:has(##{field.call(name)})) }
hidden = ->(name) { "#{root.call(name)} input[type='hidden']" }
reach = lambda do |name|
  js(%(void document.getElementById(#{field.call(name).to_json}).scrollIntoView({ block: "center" })))
  sleep 0.2
end
select_all = ->(name) { js(%(void document.getElementById(#{field.call(name).to_json}).select())) }
height = ->(name) { js(%(document.querySelector('#{root.call(name)} .astryx-component-time-input-box').getBoundingClientRect().height)).round }
minutes = ->(iso) { iso.to_s.split(":").first(2).map(&:to_i).then { |hour, minute| (hour * 60) + minute } }
changes = ->(name) { js(%(JSON.stringify(window.timeInputChanges.filter((change) => change.id === #{field.call(name).to_json}).map((change) => change.value)))) }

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
  window.timeInputChanges = [];
  window.timeInputErrors = [];
  document.addEventListener("community--astryx-component-time-input:change", (event) => {
    window.timeInputChanges.push({ id: event.target.querySelector("input[type='text']")?.id, value: event.detail.value });
  });
  document.addEventListener("community--astryx-component-time-input:entry-error", (event) => {
    window.timeInputErrors.push(event.detail.error ? event.detail.error.kind : null);
  });
  return true;
  })()
JS

# At rest: the forms, the sizes, the host's states.
time = input.call("time")
expect("the empty field shows Select a time and no value") { attr(time, "placeholder") == "Select a time" && value(time) == "" && value(hidden.call("time")) == "" }
expect("the label names the input") { js(%(document.getElementById(#{field.call("time").to_json}).labels[0]?.textContent.trim())) == "Time" }
expect("the clock is a decorative glyph before the input") do
  attr("#{root.call("time")} [data-slot='astryx-component-time-input-icon']", "aria-hidden") == "true" &&
    count("#{root.call("time")} [data-slot='astryx-component-time-input-icon'] svg") == 1
end
expect("the field is 32px tall at md, 28px at sm and 36px at lg") { height.call("time") == 32 && height.call("small") == 28 && height.call("large") == 36 }
expect("the 24-hour field reads 14:30") { value(input.call("24h")) == "14:30" && value(hidden.call("24h")) == "14:30" }
expect("the seconds field reads 2:30:45 PM and posts 14:30:45") { value(input.call("seconds")) == "2:30:45 PM" && value(hidden.call("seconds")) == "14:30:45" }
expect("the busy field shows a spinner and is aria-busy") do
  visible?("#{root.call("large")} [data-slot='astryx-component-time-input-spinner']") && attr(input.call("large"), "aria-busy") == "true"
end
expect("the host's error marks the input invalid and describes it by the message") do
  attr(input.call("error"), "aria-invalid") == "true" && attr(input.call("error"), "aria-describedby").to_s.include?("#{field.call("error")}-status")
end
expect("no clear button shows on the empty dinner field") { !visible?("#{root.call("dinner")} [data-slot='astryx-component-time-input-clear']") }

# Focus shows the hint; ArrowUp starts at the browser's clock.
reach.call("time")
focus(time)
expect("focus shows the format hint") { soon.call { attr(time, "placeholder") == "e.g., 2:30 PM" } }
press("ArrowUp")
expect("ArrowUp in the empty field sets a time") { soon.call { value(hidden.call("time")).to_s.match?(/\A\d\d:\d\d\z/) } }
clock = js("(() => { const now = new Date(); return now.getHours() * 60 + now.getMinutes() })()")
first = value(hidden.call("time"))
drift = (minutes.call(first) - clock + 720) % 1440 - 720
note("the first step against the browser's clock, in minutes", drift)
expect("the first step is the browser's clock a minute on") { drift.between?(-1, 2) }
expect("the field shows it in its form") { value(time).match?(/\A\d{1,2}:\d\d (AM|PM)\z/) }
expect("and says it politely") { soon.call { text("#{root.call("time")} [data-slot='astryx-component-time-input-live']") == value(time) } }
press("ArrowUp")
expect("a second ArrowUp adds a minute") { soon.call { minutes.call(value(hidden.call("time"))) == (minutes.call(first) + 1) % 1440 } }
press("ArrowDown")
press("ArrowDown")
expect("two ArrowDowns step back past the first") { soon.call { minutes.call(value(hidden.call("time"))) == (minutes.call(first) - 1) % 1440 } }

# Typing commits as it reads, and blur writes the time in the field's form.
select_all.call("time")
type("2:30 pm")
expect("typing 2:30 pm commits 14:30 and keeps the text as typed") { soon.call { value(hidden.call("time")) == "14:30" && value(time) == "2:30 pm" } }
press("Tab")
expect("Tab writes it back as 2:30 PM") { soon.call { value(time) == "2:30 PM" } }
expect("the change event carried 14:30") { JSON.parse(changes.call("time")).last == "14:30" }
expect("the placeholder is back") { attr(time, "placeholder") == "Select a time" }

# Text that reads as no time is refused at Enter.
reach.call("time")
focus(time)
select_all.call("time")
type("25:99")
expect("25:99 shows nothing while it is typed") { stays.call { attr(time, "aria-invalid").nil? } }
press("Enter")
expect("Enter refuses it: the input is invalid and the text stays") do
  soon.call { attr(time, "aria-invalid") == "true" && value(time) == "25:99" && js(%(document.querySelector(#{root.call("time").to_json}).hasAttribute("data-rejected"))) }
end
expect("Invalid time shows under the field and describes the input") do
  visible?("##{field.call("time")}-entry-error [data-slot='astryx-component-field-status']") && text("##{field.call("time")}-entry-error") == "Invalid time" &&
    attr(time, "aria-describedby").to_s.include?("#{field.call("time")}-entry-error")
end
expect("the error glyph shows at the field's end") { visible?("#{root.call("time")} [data-slot='astryx-component-time-input-invalid-glyph']") }
expect("the alert says Invalid time") { soon.call { text("#{root.call("time")} [data-slot='astryx-component-time-input-alert']") == "Invalid time" } }
expect("the time is the last the text read as: 2, at the first keystroke") { value(hidden.call("time")) == "02:00" }
expect("the refusal was reported as unreadable") { js("window.timeInputErrors.at(-1)") == "unreadable" }
shot("invalid")
press("Tab")
expect("blur keeps the refused text") { stays.call { value(time) == "25:99" && attr(time, "aria-invalid") == "true" } }
reach.call("time")
focus(time)
select_all.call("time")
type("9:05 am")
expect("an accepted edit clears the refusal at once and commits 09:05") do
  soon.call { attr(time, "aria-invalid").nil? && !visible?("##{field.call("time")}-entry-error [data-slot='astryx-component-field-status']") && value(hidden.call("time")) == "09:05" }
end
expect("the refusal's end was reported") { js("window.timeInputErrors.at(-1)").nil? }
press("Tab")
expect("Tab writes 9:05 AM") { soon.call { value(time) == "9:05 AM" } }

# A time past the bounds is refused as soon as it is typed out.
dinner = input.call("dinner")
reach.call("dinner")
focus(dinner)
type("11:00 pm")
expect("11:00 pm, after 10 PM, is refused before blur") { soon.call { attr(dinner, "aria-invalid") == "true" && visible?("##{field.call("dinner")}-entry-error [data-slot='astryx-component-field-status']") } }
expect("reported as out of range, with nothing committed") { js("window.timeInputErrors.at(-1)") == "outOfRange" && value(hidden.call("dinner")) == "" }
select_all.call("dinner")
type("6:30 pm")
expect("6:30 pm is accepted at once") { soon.call { attr(dinner, "aria-invalid").nil? && value(hidden.call("dinner")) == "18:30" } }
expect("the clear button shows with a time set, named Clear Dinner reservation") do
  soon.call { visible?("#{root.call("dinner")} [data-slot='astryx-component-time-input-clear']") } &&
    attr("#{root.call("dinner")} [data-slot='astryx-component-time-input-clear']", "aria-label") == "Clear Dinner reservation"
end
select_all.call("dinner")
type("10:00 pm")
expect("10:00 pm commits the latest time") { soon.call { value(hidden.call("dinner")) == "22:00" } }
press("ArrowUp")
expect("ArrowUp at the latest time does nothing") { stays.call { value(hidden.call("dinner")) == "22:00" && value(dinner) == "10:00 pm" } }
press("ArrowDown")
expect("ArrowDown steps to 9:59 PM") { soon.call { value(hidden.call("dinner")) == "21:59" && value(dinner) == "9:59 PM" } }
click("#{root.call("dinner")} [data-slot='astryx-component-time-input-clear']")
expect("the clear button empties the time and hides") do
  soon.call { value(hidden.call("dinner")) == "" && value(dinner) == "" && !visible?("#{root.call("dinner")} [data-slot='astryx-component-time-input-clear']") }
end
expect("and focuses the input") { soon.call { active.start_with?("input") && js("document.activeElement.id") == field.call("dinner") } }
expect("the change event carried null") { JSON.parse(changes.call("dinner")).last.nil? }

# The increment: a quarter hour at a time.
slot = input.call("slot")
reach.call("slot")
focus(slot)
press("ArrowUp")
expect("ArrowUp steps 9:00 AM to 9:15 AM") { soon.call { value(slot) == "9:15 AM" && value(hidden.call("slot")) == "09:15" } }
press("ArrowDown")
press("ArrowDown")
expect("two ArrowDowns reach 8:45 AM") { soon.call { value(slot) == "8:45 AM" && value(hidden.call("slot")) == "08:45" } }

# The 24-hour field reads compact digits and writes two-digit hours.
reach.call("24h")
focus(input.call("24h"))
select_all.call("24h")
type("0930")
press("Tab")
expect("0930 in the 24-hour field becomes 09:30") { soon.call { value(input.call("24h")) == "09:30" && value(hidden.call("24h")) == "09:30" } }

# A host's warning gives way to the refusal; a host's error stays.
warning = input.call("warning")
reach.call("warning")
focus(warning)
select_all.call("warning")
type("abc")
press("Enter")
expect("a refusal replaces the warning with Invalid time") do
  soon.call do
    visible?("##{field.call("warning")}-entry-error [data-slot='astryx-component-field-status']") && !visible?("##{field.call("warning")}-status") &&
      !attr(warning, "aria-describedby").to_s.split.include?("#{field.call("warning")}-status")
  end
end
shot("warning-refused")
select_all.call("warning")
type("7:00 am")
expect("an accepted edit brings the warning back") { soon.call { visible?("##{field.call("warning")}-status") && !visible?("##{field.call("warning")}-entry-error [data-slot='astryx-component-field-status']") } }
error = input.call("error")
reach.call("error")
focus(error)
select_all.call("error")
type("abc")
press("Enter")
expect("a refusal keeps the host's error message") do
  soon.call { attr(error, "aria-invalid") == "true" && visible?("##{field.call("error")}-status") && !visible?("##{field.call("error")}-entry-error [data-slot='astryx-component-field-status']") }
end
expect("and the alert says Invalid time") { soon.call { text("#{root.call("error")} [data-slot='astryx-component-time-input-alert']") == "Invalid time" } }
select_all.call("error")
type("10 pm")
press("Tab")

# A host's script writes the time.
before = JSON.parse(changes.call("time")).size
js(%(void document.querySelector(#{root.call("time").to_json}).setAttribute("data-community--astryx-component-time-input-time-value", "16:45")))
expect("a time written by a host's script shows as 4:45 PM and posts 16:45") { soon.call { value(time) == "4:45 PM" && value(hidden.call("time")) == "16:45" } }
expect("and dispatches no change") { stays.call { JSON.parse(changes.call("time")).size == before } }

# A morph puts the server's markup back: the time stays unless the server changed it.
morph = lambda do |server_time|
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{root.call("time").to_json});
      root.setAttribute("data-community--astryx-component-time-input-time-value", #{server_time.to_json});
      root.removeAttribute("data-has-value");
      root.querySelector("input[type='text']").value = "";
      root.querySelector("input[type='hidden']").value = "";
      root.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
      return true;
    })()
  JS
end
morph.call("")
expect("a morph that renders the server's empty field again keeps 4:45 PM") do
  soon.call { value(time) == "4:45 PM" && value(hidden.call("time")) == "16:45" } && stays.call { value(hidden.call("time")) == "16:45" }
end
morph.call("11:00")
expect("a morph that renders a new time from the server shows 11:00 AM") { soon.call { value(time) == "11:00 AM" && value(hidden.call("time")) == "11:00" } }

# A disabled field takes no key and explains itself.
locked = input.call("disabled")
reach.call("disabled")
expect("the disabled field keeps a tab stop, aria-disabled and read only") do
  attr(locked, "aria-disabled") == "true" && !attr(locked, "readonly").nil? && attr(locked, "tabindex") != "-1"
end
expect("and shows no clear button") { count("#{root.call("disabled")} [data-slot='astryx-component-time-input-clear']").zero? }
js("document.activeElement?.blur()")
hover(input.call("success"))
focus(locked)
press("ArrowUp")
type("1")
expect("keys change nothing") { stays.call { value(locked) == "10:00 AM" && value(hidden.call("disabled")) == "10:00" } }
expect("its reason shows in a tooltip on focus") { soon.call { visible?(text: "You need the Editor role to change this") } }
expect("and describes the input") { attr(locked, "aria-describedby").to_s.include?("#{field.call("disabled")}-disabled-reason") }
js("document.activeElement?.blur()")

# The box alone: named by the heading beside it, no status of its own.
departure = input.call("departure")
reach.call("departure")
expect("the box alone is named by the element beside it") do
  attr(departure, "aria-labelledby") == "astryx-time-input-demo-departure-label" && value(departure) == "6:45 AM" &&
    js(%(document.querySelectorAll(#{"#{root.call("departure")} [data-slot='astryx-component-time-input-error']".to_json}).length)).zero?
end
focus(departure)
select_all.call("departure")
type("later")
press("Enter")
expect("a refusal still marks it invalid with the error edge") do
  soon.call { attr(departure, "aria-invalid") == "true" && js(%(document.querySelector(#{root.call("departure").to_json}).hasAttribute("data-rejected"))) }
end
press("Escape")
