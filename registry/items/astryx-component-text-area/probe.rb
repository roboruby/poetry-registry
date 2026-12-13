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

# The status a host's script sets (live_status: true): it writes the
# field's status and message values, and the edge, the glyph, the message,
# aria-invalid and aria-describedby follow together.
live = lambda do |name, status, message = ""|
  js(<<~JS)
    (() => {
      const root = document.getElementById(#{field.call(name).to_json}).closest('[data-slot="field"]');
      root.setAttribute("data-community--astryx-component-field-message-value", #{message.to_json});
      root.setAttribute("data-community--astryx-component-field-status-value", #{status.to_json});
      return true;
    })()
  JS
end
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-text-area-status']".to_json})).map((glyph) => glyph.dataset.status))) }
edge = ->(name) { attr(root.call(name), "data-status") }
message = ->(name) { "##{field.call(name)}-status" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
held = lambda do |name, type, words|
  edge.call(name) == type && glyphs.call(name) == [ type ] && boxes.call(name) == 1 &&
    attr(message.call(name), "data-type") == type && text(message.call(name)) == words &&
    attr(area.call(name), "aria-describedby") == "#{field.call(name)}-status"
end
border = ->(name) { js(%(getComputedStyle(document.querySelector(#{"#{root.call(name)} .astryx-component-text-area-box".to_json})).borderTopColor)) }
room = ->(name) { js(%(parseFloat(getComputedStyle(document.getElementById(#{field.call(name).to_json})).paddingInlineEnd))).round }
said = ->(kind) { js(%(document.querySelector('[data-poetry-announce-region="#{kind}"]')?.textContent ?? "")) }

reach.call("description")
expect("a live field at rest shows no status and keeps its glyphs in templates") do
  edge.call("description").nil? && glyphs.call("description").empty? && boxes.call("description").zero? &&
    js(%(document.querySelectorAll(#{"#{root.call("description")} template".to_json}).length)) == 4
end
resting_room = room.call("description")
live.call("description", "error", "Please describe the issue.")
expect("an error written in shows the error edge, glyph and message") { soon.call { held.call("description", "error", "Please describe the issue.") } }
expect("and marks the textarea invalid") { attr(area.call("description"), "aria-invalid") == "true" }
expect("the error edge is the destructive colour, as the server's error draws it") { border.call("description") == border.call("error") }
expect("the textarea makes room for the glyph at its end") { room.call("description") == resting_room + 24 }
expect("the message is announced assertively") { soon.call { said.call("assertive") == "Please describe the issue." } }
shot("live-error")
live.call("description", "warning", "Add a little more detail.")
expect("a warning swaps the edge, the glyph and the message") { soon.call { held.call("description", "warning", "Add a little more detail.") } }
expect("and takes aria-invalid off") { attr(area.call("description"), "aria-invalid").nil? }
live.call("description", "error")
expect("an error with no message shows the glyph and the hidden Invalid value") do
  soon.call { glyphs.call("description") == [ "error" ] } && edge.call("description") == "error" &&
    text(message.call("description")) == "Invalid value" &&
    attr(message.call("description"), "data-slot") == "astryx-component-text-area-error-message" &&
    attr(area.call("description"), "aria-invalid") == "true" &&
    attr(area.call("description"), "aria-describedby") == "#{field.call("description")}-status"
end
live.call("description", "", "")
expect("clearing takes every part away, and the room for the glyph") do
  soon.call { glyphs.call("description").empty? } && edge.call("description").nil? && boxes.call("description").zero? &&
    attr(area.call("description"), "aria-invalid").nil? && attr(area.call("description"), "aria-describedby").nil? &&
    room.call("description") == resting_room
end
focus(area.call("description"))
type(" More")
expect("the field still types with the status gone") { soon.call { value(area.call("description")).end_with?(" More") } }

# The server's error, cleared and replaced from the browser.
reach.call("error")
expect("the error field starts on the server's error") { held.call("error", "error", "Description must be at least 20 characters.") }
live.call("error", "", "")
expect("clearing it takes the server's parts away") do
  soon.call { boxes.call("error").zero? } && glyphs.call("error").empty? && edge.call("error").nil? &&
    attr(area.call("error"), "aria-invalid").nil? && attr(area.call("error"), "aria-describedby").nil?
end
live.call("error", "success", "Long enough now.")
expect("a success written in shows in its place") { soon.call { held.call("error", "success", "Long enough now.") } }

# Tooltip: the glyph is a button whose tooltip shows the message, drawn as
# the attached glyph is: 20px, in the status colour.
tip = "#{root.call("tooltip")} [data-slot='astryx-component-text-area-status'] button"
glyph_look = lambda do |selector|
  JSON.parse(js(<<~JS))
    (() => {
      const svg = document.querySelector(#{"#{selector} svg".to_json});
      const box = svg.getBoundingClientRect();
      return JSON.stringify({ size: Math.round(box.width), color: getComputedStyle(svg).color });
    })()
  JS
end
reach.call("tooltip")
expect("the server's tooltip-variant warning glyph is 20px in the warning colour") do
  look = glyph_look.call(tip)
  look["size"] == 20 && look["color"] == js(%(getComputedStyle(document.querySelector(#{"#{root.call("tooltip")} [data-slot='astryx-component-text-area-status']".to_json})).color)) &&
    look["color"] != js(%(getComputedStyle(document.querySelector(#{"#{root.call("tooltip")} textarea".to_json})).color))
end
live.call("tooltip", "error", "This removes a public endpoint.")
expect("a tooltip-variant error shows the error glyph as a button named Error details") do
  soon.call { glyphs.call("tooltip") == [ "error" ] } && attr(tip, "aria-label") == "Error details" && edge.call("tooltip") == "error"
end
expect("its glyph is 20px in the destructive colour of its error edge") do
  look = glyph_look.call(tip)
  look["size"] == 20 && look["color"] == border.call("tooltip")
end
expect("its hidden message says the words and describes the textarea") do
  text(message.call("tooltip")) == "This removes a public endpoint." && attr(message.call("tooltip"), "data-slot") == "astryx-component-field-message" &&
    attr(area.call("tooltip"), "aria-describedby") == "#{field.call("tooltip")}-status" && attr(area.call("tooltip"), "aria-invalid") == "true"
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus(tip)
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "This removes a public endpoint.") } }
press("Escape")
live.call("tooltip", "warning")
expect("a status with no message shows the plain glyph, not a button") do
  soon.call { glyphs.call("tooltip") == [ "warning" ] } && count(tip).zero? && boxes.call("tooltip").zero? &&
    attr(area.call("tooltip"), "aria-describedby").nil?
end

# Past the limit the textarea stays invalid whatever status the host writes.
over = area.call("over")
reach.call("over")
focus(over)
type("!" * 25)
expect("text past the limit marks the live field invalid") { soon.call { attr(over, "aria-invalid") == "true" && !attr(counter.call("over"), "data-over").nil? } }
live.call("over", "success", "Saved.")
expect("a success written in keeps it invalid, since the text is still past the limit") do
  soon.call { edge.call("over") == "success" && text(message.call("over")) == "Saved." } &&
    attr(area.call("over"), "aria-describedby") == "#{field.call("over")}-status #{field.call("over")}-counter" &&
    stays.call { attr(over, "aria-invalid") == "true" }
end
live.call("over", "", "")
expect("clearing the status keeps it invalid too") { soon.call { boxes.call("over").zero? } && stays.call { attr(over, "aria-invalid") == "true" } }
