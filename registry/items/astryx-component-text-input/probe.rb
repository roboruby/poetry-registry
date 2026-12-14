# frozen_string_literal: true

# The text input's behaviour: typing dispatches change with the value; the
# clear button shows only with text, empties, dispatches "" and refocuses;
# Enter dispatches enter; a disabled field keeps its tab stop, takes no
# typing and explains itself on focus; a read only field posts its value
# and has no clear button; required and the error status set their aria
# attributes; a busy field is aria-busy and announces itself;
# input_attributes: reach the input itself beside the port's own.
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

# The seat: input_attributes: reach the input itself, beside the port's own.
code = input.call("code")
expect("input_attributes land on the input, not the control's root") do
  attr(code, "inputmode") == "numeric" && attr(code, "enterkeyhint") == "done" && attr(code, "maxlength") == "6" &&
    attr(code, "autocapitalize") == "off" && attr(root.call("code"), "inputmode").nil?
end
expect("the port's own attributes stay beside them") do
  attr(code, "name") == "code" && attr(code, "type") == "text" && attr(code, "autocomplete") == "one-time-code" &&
    attr(code, "aria-describedby") == "#{field.call("code")}-desc" &&
    attr(code, "data-action").to_s.include?("input->community--astryx-component-text-input#typed")
end
reach.call("code")
focus(code)
type("4821907")
expect("typing in it dispatches change, held to its six digits") do
  soon.call { value(code) == "482190" && events.call("change", "code").last == "482190" }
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
glyphs = ->(name) { js(%(Array.from(document.querySelectorAll(#{"#{root.call(name)} [data-slot='astryx-component-text-input-status']".to_json})).map((glyph) => glyph.dataset.status))) }
edge = ->(name) { attr(root.call(name), "data-status") }
message = ->(name) { "##{field.call(name)}-status" }
boxes = ->(name) { js(%(document.querySelectorAll(#{message.call(name).to_json}).length)) }
held = lambda do |name, type, words|
  edge.call(name) == type && glyphs.call(name) == [ type ] && boxes.call(name) == 1 &&
    attr(message.call(name), "data-type") == type && text(message.call(name)) == words &&
    attr(input.call(name), "aria-describedby") == "#{field.call(name)}-status"
end

reach.call("name")
expect("a live field at rest shows no status and keeps its glyphs in templates") do
  edge.call("name").nil? && glyphs.call("name").empty? && boxes.call("name").zero? &&
    count("#{root.call("name")} template[data-status]").zero? && js(%(document.querySelectorAll(#{"#{root.call("name")} template".to_json}).length)) == 4
end
live.call("name", "error", "Please enter your name.")
expect("an error written in shows the error edge, glyph and message") { soon.call { held.call("name", "error", "Please enter your name.") } }
expect("and marks the input invalid") { attr(input.call("name"), "aria-invalid") == "true" }
expect("the error edge is the destructive colour") do
  js(%(getComputedStyle(document.querySelector(#{"#{root.call("name")} .astryx-component-text-input-box".to_json})).borderTopColor)) ==
    js(%(getComputedStyle(document.querySelector(#{"#{root.call("error")} .astryx-component-text-input-box".to_json})).borderTopColor))
end
shot("live-error")
live.call("name", "warning", "Check the spelling.")
expect("a warning swaps the edge, the glyph and the message") { soon.call { held.call("name", "warning", "Check the spelling.") } }
expect("and takes aria-invalid off") { attr(input.call("name"), "aria-invalid").nil? }
live.call("name", "error")
expect("an error with no message shows the glyph and the hidden Invalid value") do
  soon.call { glyphs.call("name") == [ "error" ] } && edge.call("name") == "error" && text(message.call("name")) == "Invalid value" &&
    attr(message.call("name"), "data-slot") == "astryx-component-text-input-error-message" && attr(input.call("name"), "aria-invalid") == "true" &&
    attr(input.call("name"), "aria-describedby") == "#{field.call("name")}-status"
end
live.call("name", "", "")
expect("clearing takes every part away") do
  soon.call { glyphs.call("name").empty? } && edge.call("name").nil? && boxes.call("name").zero? &&
    attr(input.call("name"), "aria-invalid").nil? && attr(input.call("name"), "aria-describedby").nil?
end
focus(input.call("name"))
type(" Lovelace")
expect("the field still types with the status gone") { soon.call { value(input.call("name")) == "Ada Lovelace" } }

# The server's error, cleared and replaced from the browser.
reach.call("attached")
expect("the attached field starts on the server's error") { held.call("attached", "error", "Please enter a valid email address.") }
live.call("attached", "", "")
expect("clearing it takes the server's parts away") do
  soon.call { boxes.call("attached").zero? } && glyphs.call("attached").empty? && edge.call("attached").nil? &&
    attr(input.call("attached"), "aria-invalid").nil? && attr(input.call("attached"), "aria-describedby").nil?
end
live.call("attached", "success", "Address verified.")
expect("a success written in shows in its place") { soon.call { held.call("attached", "success", "Address verified.") } }

# Detached: the message floats below with its own glyph, none in the box.
reach.call("detached")
live.call("detached", "warning", "Check the domain.")
expect("a detached warning shows under the field with its glyph, none in the box") do
  soon.call { edge.call("detached") == "warning" && text(message.call("detached")) == "Check the domain." } &&
    attr(message.call("detached"), "data-variant") == "detached" && glyphs.call("detached").empty? &&
    count("#{message.call("detached")} [data-slot='astryx-component-field-status-icon']") == 1
end

# The tooltip variant's glyph button draws its glyph as the attached glyph
# is drawn: in the status colour, 20px, at rest and hovered.
status_colour = lambda do |type|
  css = { "error" => "var(--destructive)", "warning" => "var(--warning-strong, var(--warning))", "success" => "var(--success-strong, var(--success))" }.fetch(type)
  js(%((() => { const probe = document.createElement("span"); probe.style.color = #{css.to_json}; document.body.append(probe); const colour = getComputedStyle(probe).color; probe.remove(); return colour; })()))
end
glyph_drawn = lambda do |name, type|
  selector = "#{root.call(name)} [data-slot='astryx-component-text-input-status'] button"
  drawn = js(%((() => { const button = document.querySelector(#{selector.to_json}); const svg = button?.querySelector("svg"); if (!svg) return null; const box = svg.getBoundingClientRect(); return { button: getComputedStyle(button).color, svg: getComputedStyle(svg).color, width: box.width, height: box.height }; })()))
  wanted = status_colour.call(type)
  !drawn.nil? && drawn["button"] == wanted && drawn["svg"] == wanted && drawn["width"].round(1) == 20 && drawn["height"].round(1) == 20
end
reach.call("tooltip")
expect("the server's tooltip-variant warning glyph is the warning colour at 20px") { soon.call { glyph_drawn.call("tooltip", "warning") } }
%w[error warning success].each do |type|
  live.call("tooltip", type, "The key is #{type}.")
  expect("a tooltip-variant #{type} glyph is the #{type} colour at 20px, at rest and hovered") do
    soon.call { glyphs.call("tooltip") == [ type ] && glyph_drawn.call("tooltip", type) } &&
      (hover("#{root.call("tooltip")} [data-slot='astryx-component-text-input-status'] button"); sleep 0.3; glyph_drawn.call("tooltip", type))
  end
end

# Tooltip: the glyph is a button whose tooltip shows the message.
tip = "#{root.call("tooltip")} [data-slot='astryx-component-text-input-status'] button"
live.call("tooltip", "error", "This key was revoked.")
expect("a tooltip-variant error shows the error glyph as a button named Error details") do
  soon.call { glyphs.call("tooltip") == [ "error" ] } && attr(tip, "aria-label") == "Error details" && edge.call("tooltip") == "error"
end
expect("its hidden message says the words and describes the input") do
  text(message.call("tooltip")) == "This key was revoked." && attr(message.call("tooltip"), "data-slot") == "astryx-component-field-message" &&
    attr(input.call("tooltip"), "aria-describedby") == "#{field.call("tooltip")}-status" && attr(input.call("tooltip"), "aria-invalid") == "true"
end
js(%(void document.querySelector(#{tip.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
focus(tip)
expect("focusing the glyph shows the message in its tooltip") { soon.call { visible?(text: "This key was revoked.") } }
press("Escape")
live.call("tooltip", "warning")
expect("a status with no message shows the plain glyph, not a button") do
  soon.call { glyphs.call("tooltip") == [ "warning" ] } && count(tip).zero? && boxes.call("tooltip").zero? &&
    attr(input.call("tooltip"), "aria-describedby").nil?
end
