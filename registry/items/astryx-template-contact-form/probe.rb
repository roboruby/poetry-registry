# frozen_string_literal: true

# The contact form at rest shows no error and no chosen goal. A goal chip
# toggles between the neutral and the blue look, says so with
# aria-pressed and posts only while chosen. Submit on the empty form shows
# "Required" under the six required fields and the goals' error banner,
# and posts nothing. From then on each error clears as its field is
# filled, without the field losing focus, and comes back when it is
# emptied; choosing a goal clears the banner, and choosing a timeline puts
# the selector's chevron back.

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

block = "[data-slot='astryx-template-contact-form']"
required = %w[full-name email company phone timeline budget]
field = ->(key) { "#{block} [data-community--astryx-template-contact-form-target='check']:has(##{"contact-form-#{key}"}) > [data-slot='field']" }
message = ->(key) { "#{field.(key)} [data-slot='astryx-component-field-status']" }
token = ->(goal) { "#{block} [data-slot='astryx-component-token'][data-astryx-template-contact-form-goal='#{goal}']" }
chip = ->(goal) { "#{token.(goal)} button" }
posted = ->(goal) { js("!document.querySelector(#{"#{block} input[name='contact[goals][]'][value='#{goal}']".to_json}).disabled") }
banner = "#{block} [data-community--astryx-template-contact-form-target='goalsError']"
errors = -> { required.select { |key| count(message.(key)) == 1 } }
focused = -> { js("document.activeElement && document.activeElement.id") }
into_view = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }

# A saved demo has no server: hold every submit back on the block's parent,
# after the block's own handler and before the page's, noting whether the
# block had already held it back itself.
js(%((() => { window.contactFormHeld = []; document.querySelector(#{block.to_json}).parentElement.addEventListener("submit", (event) => { window.contactFormHeld.push(event.defaultPrevented); event.preventDefault(); }); })()))
held = -> { js("window.contactFormHeld") }

# --- at rest ---------------------------------------------------------------------

expect("the heading is the block's h1 and names its section") do
  text("#{block} h1") == "Let's work together" && attr(block, "aria-labelledby") == attr("#{block} h1", "id")
end
expect("no field shows an error at rest") { errors.().empty? && required.none? { |key| attr(field.(key), "data-invalid") == "true" } }
expect("each required field renders once: no template holds a copy of a field") do
  js(%(Array.from(document.querySelectorAll(#{"#{block} template".to_json})).every((template) => !template.content.querySelector('[data-slot="field"]')))) &&
    required.all? { |key| js(%(document.querySelectorAll(#{"##{"contact-form-#{key}"}".to_json}).length)) == 1 }
end
expect("each takes the field's status seam") do
  required.all? { |key| attr(field.(key), "data-controller") == "community--astryx-component-field" }
end
expect("the goals' banner is hidden at rest") { !visible?(banner) }
expect("no goal is chosen: every chip is neutral and unpressed") do
  count("#{block} [data-slot='astryx-component-token'][data-color='default']") == 10 &&
    count("#{block} [data-slot='astryx-component-token'] button[aria-pressed='false']") == 10
end

# --- a goal chip toggles ---------------------------------------------------------

into_view.(chip.("Brand Awareness"))
click chip.("Brand Awareness")
expect("a click chooses the goal: blue, pressed, posted") do
  soon.() { attr(token.("Brand Awareness"), "data-color") == "blue" } &&
    attr(chip.("Brand Awareness"), "aria-pressed") == "true" && posted.("Brand Awareness")
end
click chip.("Brand Awareness")
expect("a second click puts it back: neutral, unpressed, not posted") do
  soon.() { attr(token.("Brand Awareness"), "data-color") == "default" } &&
    attr(chip.("Brand Awareness"), "aria-pressed") == "false" && !posted.("Brand Awareness")
end
expect("toggling before a submit shows no banner") { stays.() { !visible?(banner) } }

# --- Submit on the empty form ----------------------------------------------------

into_view.("#{block} button[type='submit']")
click "#{block} button[type='submit']"
expect("Submit shows Required under each of the six required fields") do
  soon.() { errors.() == required } && required.all? { |key| text(message.(key)) == "Required" }
end
expect("each errored field is marked invalid and described by its message") do
  required.all? do |key|
    attr(field.(key), "data-invalid") == "true" &&
      attr("#contact-form-#{key}", "aria-invalid") == "true" && attr("#contact-form-#{key}", "aria-describedby") == "contact-form-#{key}-status"
  end
end
expect("the text fields show the error glyph and the selectors swap their chevron for it") do
  count("#{block} [data-slot='astryx-component-text-input-status'][data-status='error']") == 4 &&
    count("#{block} [data-slot='astryx-component-selector-status'][data-status='error']") == 2 &&
    count("#{block} [data-slot='astryx-component-selector-chevron']") == 0
end
expect("the goals show the error banner Pick at least one") do
  soon.() { visible?(banner) } && text("#{banner} [data-slot='astryx-component-banner']").include?("Pick at least one") &&
    attr("#{banner} [data-slot='astryx-component-banner']", "data-status") == "error"
end
expect("a form with errors does not post: the block holds the submit back") { held.() == [ true ] }

# --- each error clears as its field is filled ------------------------------------

into_view.("#contact-form-full-name")
focus "#contact-form-full-name"
type "Ada"
expect("typing a name clears its error at once, and only its error") do
  soon.() { errors.() == required - [ "full-name" ] } && attr(field.("full-name"), "data-invalid") == "false" &&
    attr("#contact-form-full-name", "aria-invalid").nil? && count("#{field.("full-name")} [data-slot='astryx-component-text-input-status']") == 0
end
expect("the name keeps its text and its focus") { value("#contact-form-full-name") == "Ada" && focused.() == "contact-form-full-name" }
3.times { press "Backspace" }
expect("emptying the name brings its error back, focus kept") do
  soon.() { errors.() == required } && focused.() == "contact-form-full-name"
end
type "Ada Lovelace"
expect("filling it again clears it again") { soon.() { errors.() == required - [ "full-name" ] } }

into_view.(chip.("Trade Show"))
click chip.("Trade Show")
expect("choosing a goal clears the banner") { soon.() { !visible?(banner) } && attr(token.("Trade Show"), "data-color") == "blue" }
click chip.("Trade Show")
expect("unchoosing the last goal brings the banner back") { soon.() { visible?(banner) } }
click chip.("Trade Show")
expect("and choosing it again clears it") { soon.() { !visible?(banner) } }

into_view.("#contact-form-timeline")
click "#contact-form-timeline"
expect("the timeline's list opens") { soon.() { attr("#contact-form-timeline", "aria-expanded") == "true" } }
click text: "Within 30 days"
expect("choosing a timeline clears its error and puts its chevron back") do
  soon.() { errors.() == required - %w[full-name timeline] } &&
    count("#{field.("timeline")} [data-slot='astryx-component-selector-chevron']") == 1 &&
    count("#{field.("timeline")} [data-slot='astryx-component-selector-status']") == 0
end
expect("the timeline keeps its choice") do
  text("#contact-form-timeline").include?("Within 30 days") &&
    js("document.querySelector(#{"#{block} input[name='contact[timeline]']".to_json}).value") == "Within 30 days"
end
expect("the other errors stay") { stays.() { errors.() == required - %w[full-name timeline] } }

# --- a full form, with no address ------------------------------------------------

{ "email" => "ada@example.com", "company" => "Analytical Engines", "phone" => "555 0100" }.each do |key, words|
  into_view.("#contact-form-#{key}")
  focus "#contact-form-#{key}"
  type words
end
into_view.("#contact-form-budget")
click "#contact-form-budget"
soon.() { attr("#contact-form-budget", "aria-expanded") == "true" }
click text: "$15K–$50K/mo"
expect("every field filled clears every error") { soon.() { errors.().empty? } && !visible?(banner) }
into_view.("#{block} button[type='submit']")
click "#{block} button[type='submit']"
expect("with no address, Submit on a full form only checks: no error, nothing posted") do
  stays.() { errors.().empty? && !visible?(banner) } && held.() == [ true, true ]
end
