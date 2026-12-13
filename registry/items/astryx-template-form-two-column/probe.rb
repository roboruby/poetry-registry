# frozen_string_literal: true

# At rest no field shows an error and no reason is chosen. A reason chip
# chooses its reason (blue, pressed, posted), a second press clears it, and
# choosing another moves the choice. Let's connect on the empty form shows
# "Required" under full name, email and project details and posts nothing;
# filling one clears only its error, focus kept, and emptying it brings the
# error back. The budget selector opens and chooses.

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

block = "[data-slot='astryx-template-form-two-column']"
required = %w[full-name email details]
field = ->(key) { "#{block} [data-community--astryx-template-form-two-column-target='check']:has(#form-two-column-#{key}) > [data-slot='field']" }
message = ->(key) { "#{field.(key)} [data-slot='astryx-component-field-status']" }
token = ->(reason) { "#{block} [data-slot='astryx-component-token'][data-astryx-template-form-two-column-reason='#{reason}']" }
chip = ->(reason) { "#{token.(reason)} button" }
errors = -> { required.select { |key| count(message.(key)) == 1 } }
posted = -> { js("(() => { const input = document.querySelector(#{"#{block} input[name='contact[reason]']".to_json}); return input.disabled ? '' : input.value })()") }
focused = -> { js("document.activeElement && document.activeElement.id") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }

# A saved demo has no server: hold every submit back on the block's parent,
# after the block's own handler, noting whether the block had held it back.
js(%((() => { window.twoColumnHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.twoColumnHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.twoColumnHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the heading is the block's h1 and names its section") do
  text("#{block} h1") == "Let's work together" && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("no field shows an error at rest") { errors.().empty? && required.none? { |key| attr(field.(key), "data-invalid") == "true" } }
expect("each required field renders once and takes the field's status seam") do
  required.all? do |key|
    js(%(document.querySelectorAll(#{"#form-two-column-#{key}".to_json}).length)) == 1 &&
      attr(field.(key), "data-controller") == "community--astryx-component-field"
  end
end
expect("seven reasons, none chosen and none posted") do
  count("#{block} [data-slot='astryx-component-token'][data-color='default']") == 7 &&
    count("#{block} [data-slot='astryx-component-token'] button[aria-pressed='false']") == 7 && posted.() == ""
end
expect("three contact addresses are mailto links") do
  count("#{block} a[href^='mailto:']") == 3 && attr("#{block} a[href^='mailto:']", "href") == "mailto:hello@company.com"
end

# --- the reason chips ------------------------------------------------------------

into_view.(chip.("Partnerships"))
click chip.("Partnerships")
expect("a click chooses the reason: blue, pressed, posted") do
  soon.() { attr(token.("Partnerships"), "data-color") == "blue" } &&
    attr(chip.("Partnerships"), "aria-pressed") == "true" && posted.() == "Partnerships"
end
click chip.("Other")
expect("choosing another moves the choice") do
  soon.() { attr(token.("Other"), "data-color") == "blue" && attr(token.("Partnerships"), "data-color") == "default" } &&
    attr(chip.("Partnerships"), "aria-pressed") == "false" && posted.() == "Other" &&
    count("#{block} [data-slot='astryx-component-token'][data-color='blue']") == 1
end
click chip.("Other")
expect("a second click clears it: neutral, unpressed, not posted") do
  soon.() { attr(token.("Other"), "data-color") == "default" } &&
    attr(chip.("Other"), "aria-pressed") == "false" && posted.() == ""
end

# --- Let's connect on the empty form ---------------------------------------------

into_view.("#{block} button[type='submit']")
click "#{block} button[type='submit']"
expect("Let's connect shows Required under the three required fields") do
  soon.() { errors.() == required } && required.all? { |key| text(message.(key)) == "Required" }
end
expect("each errored field is marked invalid and described by its message") do
  required.all? do |key|
    attr(field.(key), "data-invalid") == "true" &&
      attr("#form-two-column-#{key}", "aria-invalid") == "true" &&
      attr("#form-two-column-#{key}", "aria-describedby").to_s.include?("form-two-column-#{key}-status")
  end
end
expect("nothing posts: the block holds the submit back") { held.() == [ true ] }

# --- each error clears as its field is filled ------------------------------------

into_view.("#form-two-column-full-name")
focus "#form-two-column-full-name"
type "Ada"
expect("typing a name clears its error at once, and only its error") do
  soon.() { errors.() == required - [ "full-name" ] } && attr(field.("full-name"), "data-invalid") == "false" &&
    attr("#form-two-column-full-name", "aria-invalid").nil?
end
expect("the name keeps its text and its focus") { value("#form-two-column-full-name") == "Ada" && focused.() == "form-two-column-full-name" }
3.times { press "Backspace" }
expect("emptying the name brings its error back, focus kept") do
  soon.() { errors.() == required } && focused.() == "form-two-column-full-name"
end
type "Ada Lovelace"
expect("filling it again clears it again") { soon.() { errors.() == required - [ "full-name" ] } }
expect("the others stay") { stays.() { errors.() == required - [ "full-name" ] } }

# --- the selector ----------------------------------------------------------------

into_view.("#form-two-column-budget")
click "#form-two-column-budget"
expect("the budget list opens") { soon.() { attr("#form-two-column-budget", "aria-expanded") == "true" } }
click text: "$50k – $100k"
expect("choosing a budget closes the list and keeps the choice") do
  soon.() { attr("#form-two-column-budget", "aria-expanded") == "false" } &&
    text("#form-two-column-budget").include?("$50k – $100k") &&
    js("document.querySelector(#{"#{block} input[name='contact[budget]']".to_json}).value") == "$50k – $100k"
end

# --- a full form, with no address ------------------------------------------------

into_view.("#form-two-column-email")
focus "#form-two-column-email"
type "ada@example.com"
into_view.("#form-two-column-details")
focus "#form-two-column-details"
type "A engine to build."
expect("every field filled clears every error") { soon.() { errors.().empty? } }
into_view.("#{block} button[type='submit']")
click "#{block} button[type='submit']"
expect("with no address, Let's connect on a full form only checks: no error, nothing posted") do
  stays.() { errors.().empty? } && held.() == [ true, true ]
end
