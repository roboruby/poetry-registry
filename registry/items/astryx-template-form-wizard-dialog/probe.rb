# frozen_string_literal: true

# The block at rest shows the panel at 620px with the Report step, Back
# held, no count in the footer and Continue. Continue with no name shows
# "Give the report a name." under the field, turns the step to the error
# status in the stepper and says "One problem above needs fixing first."
# beside the button, which keeps focus; the name typed clears all three.
# Every section unticked shows its own error at once; one ticked clears
# it. Continue moves to Schedule, whose banner reads the cadence: Weekdays
# and Monthly change it and hide the day of the week. With the time
# cleared, Continue shows both the time's and the start date's errors and
# counts two problems; a time typed and a date entered clear them. Continue
# moves to Delivery, whose rows read the answers and whose button reads
# Schedule report. With no recipient, Schedule report shows the
# recipients' error; two chosen clear it. A step left in error shows the
# error glyph in the stepper; Back returns a step. Schedule report shows
# the toast "<name> is scheduled · <cadence>" and starts the draft over:
# every field shows its starting value, the boxes, the format, the
# switch and the note included. The close button, with its Close
# tooltip, does the same from the middle of a draft.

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

block = "[data-slot='astryx-template-form-wizard-dialog']"
mark = ->(name, value = "") { "#{block} [data-astryx-template-form-wizard-dialog-#{name}='#{value}']" }
panel = ->(index) { mark.("panel", index) }
step = ->(index) { "#report-stepper [data-slot='astryx-component-stepper-step'][data-index='#{index}']" }
current = -> { js("document.querySelector(\"#report-stepper [aria-current='step']\")?.getAttribute('data-index')") }
on_step = ->(index) { current.call == index.to_s && visible?(panel.(index)) && [ 0, 1, 2 ].reject { _1 == index }.none? { visible?(panel.(_1)) } }
figure = ->(name) { text(mark.("figure", name)) }
statuses = lambda do |index|
  js("Array.from(document.querySelectorAll(#{"#{panel.(index)} [data-slot='astryx-component-field-status']".to_json}))" \
     ".filter((status) => status.checkVisibility()).map((status) => status.innerText.trim())")
end
count_line = -> { js("(() => { const box = document.querySelector(#{mark.('count').to_json}); return box && !box.hidden ? box.innerText.trim() : null })()") }
# A step in error: the status on the step and its indicator, and the word
# a screen reader hears beside its label.
errored = lambda do |index|
  attr(step.(index), "data-status") == "error" &&
    attr("#{step.(index)} [data-slot='astryx-component-stepper-indicator']", "data-status") == "error" &&
    text("#{step.(index)} [data-slot='astryx-component-stepper-status-text']") == "error"
end
# The error glyph a step shows once it is not the current one.
glyph = ->(index) { count("#{step.(index)} [data-slot='astryx-component-stepper-indicator'] [data-form='status'] svg") == 1 }
next_button = mark.("next")
back = mark.("back")
close = mark.("close")
on_next = -> { js("document.activeElement?.hasAttribute('data-astryx-template-form-wizard-dialog-next') === true") }
hidden_value = ->(slot, id) { js("document.getElementById(#{id.to_json})?.closest('[data-slot=\"#{slot}\"]')?.querySelector('[data-slot=\"#{slot}-value\"]')?.value") }
recipients = -> { js("Array.from(document.querySelectorAll('[data-slot=\"astryx-component-multi-selector-values\"] input')).map((input) => input.value).filter(Boolean)") }
sections = -> { js("Array.from(document.querySelectorAll('#report-sections input[type=checkbox]:checked')).map((input) => input.value)") }
# The boxes as they show: the values whose box reads checked.
ticked = lambda do
  js("Array.from(document.querySelectorAll('#report-sections [role=checkbox][aria-checked=true]'))" \
     ".map((box) => box.parentElement.querySelector('input[type=checkbox]').value)")
end
trigger = ->(id) { js("document.getElementById(#{id.to_json})?.innerText.trim()") }
banner = -> { text("#{block} [data-slot='astryx-component-banner-title']") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
segment = ->(value) { "#{block} [role='radio'][data-value='#{value}']" }
row = ->(value) { "[data-slot='astryx-component-multi-selector-option'][data-value='#{value}']" }
js("(() => { window.__posted = 0; document.addEventListener('submit', (event) => { window.__posted += 1; event.preventDefault() }, true); return true; })()")

# --- at rest -----------------------------------------------------------------

expect("at rest the Report step shows, the stepper on it") { soon.call { on_step.(0) } }
expect("the panel is 620px wide, or the room it has") do
  js("(() => { const panel = document.querySelector('.astryx-template-form-wizard-dialog-panel').getBoundingClientRect(); " \
     "const room = document.querySelector(#{block.to_json}).getBoundingClientRect(); " \
     "return Math.abs(panel.width - Math.min(620, room.width, innerWidth - 32)) < 1 && panel.height <= room.height + 0.5 })()")
end
expect("its title is a level-2 heading beside a button named Close") do
  js("Array.from(document.querySelectorAll(#{"#{block} h2".to_json})).some((heading) => heading.checkVisibility() && heading.textContent.trim() === 'Schedule a report')") &&
    attr(close, "aria-label") == "Close"
end
expect("Back keeps its stop but is held, no count shows, the button reads Continue") do
  attr(back, "aria-disabled") == "true" && count_line.call.nil? && figure.("next") == "Continue"
end
expect("each checked field renders once: no template holds a copy of a field") do
  js(%(Array.from(document.querySelectorAll(#{"#{block} template".to_json})).every((template) => !template.content.querySelector('[data-slot="field"]')))) &&
    %w[name sections time start-date recipients].all? { |key| js(%(document.querySelectorAll("#report-#{key}").length)) == 1 }
end
click(back)
expect("a press on the held Back does nothing") { stays.call { on_step.(0) } }

# --- Report --------------------------------------------------------------------

click(next_button)
expect("Continue with no name shows its error under the field") { soon.call { statuses.(0) == [ "Give the report a name." ] } }
expect("the footer counts one problem") { soon.call { count_line.call == "One problem above needs fixing first." } }
expect("the step turns to the error status, its glyph drawn") { soon.call { errored.(0) } }
expect("the name is marked invalid") { attr("#report-name", "aria-invalid") == "true" }
expect("focus stays on Continue, and the step stays") { on_next.call && stays.call { on_step.(0) } }
focus("#report-name")
type("Weekly pipeline review")
expect("the name typed clears its error, the count and the step's status") do
  soon.call { statuses.(0).empty? && count_line.call.nil? && attr(step.(0), "data-status").nil? }
end
click(text: "Executive summary")
click(text: "Trend charts")
expect("every section unticked shows its error at once") { soon.call { sections.call.empty? && statuses.(0) == [ "Include at least one section." ] } }
expect("and counts one problem, the step in error again") { soon.call { count_line.call == "One problem above needs fixing first." && errored.(0) } }
click(text: "Executive summary")
expect("a section ticked clears it") { soon.call { statuses.(0).empty? && count_line.call.nil? && sections.call == %w[summary] } }

# --- Schedule --------------------------------------------------------------------

click(next_button)
expect("Continue moves to Schedule") { soon.call { on_step.(1) } }
expect("Back is free, the first step marked done") { attr(back, "aria-disabled").nil? && attr(step.(0), "data-progress") == "completed" }
expect("the banner reads the weekly cadence") { banner.call == "Mondays at 08:00" && visible?(mark.("weekday")) }
click(segment.("daily"))
expect("Weekdays rewrites it and hides the day of the week") { soon.call { banner.call == "Every weekday at 08:00" && !visible?(mark.("weekday")) } }
click(segment.("monthly"))
expect("Monthly rewrites it") { soon.call { banner.call == "1st of the month at 08:00" } }
click(segment.("weekly"))
expect("Weekly brings the day back") { soon.call { banner.call == "Mondays at 08:00" && visible?(mark.("weekday")) } }
js("(() => { const input = document.getElementById('report-time'); input.focus(); input.select(); return true })()")
press("Backspace")
press("Tab")
expect("the time cleared leaves no time to post") { soon.call { hidden_value.("astryx-component-time-input", "report-time") == "" } }
expect("the banner says there is no time") { soon.call { banner.call == "Mondays at —" } }
expect("and no error shows before Continue") { stays.call { statuses.(1).empty? } }
click(next_button)
expect("Continue shows the time's and the start date's errors") { soon.call { statuses.(1) == [ "Pick a send time.", "Pick a start date." ] } }
expect("the footer counts two problems") { soon.call { count_line.call == "2 problems above need fixing first." } }
expect("the step turns to the error status") { soon.call { errored.(1) } }
expect("focus stays on Continue, and the step stays") { on_next.call && stays.call { on_step.(1) } }
expect("the current step keeps its ring, not the glyph") { !glyph.(1) }
click(back)
expect("Back leaves Schedule showing the error glyph") { soon.call { on_step.(0) && errored.(1) && glyph.(1) } }
click(next_button)
expect("Continue returns to it, its errors still shown") { soon.call { on_step.(1) && statuses.(1) == [ "Pick a send time.", "Pick a start date." ] } }
focus("#report-time")
type("9:30 AM")
expect("a time typed clears its error, one problem left") do
  soon.call { statuses.(1) == [ "Pick a start date." ] && count_line.call == "One problem above needs fixing first." }
end
expect("and the banner follows the time") { soon.call { banner.call == "Mondays at 09:30" } }
focus("#report-start-date")
type("March 2, 2027")
press("Enter")
expect("a date entered clears the last error") do
  soon.call { hidden_value.("astryx-component-date-input", "report-start-date") == "2027-03-02" && statuses.(1).empty? && count_line.call.nil? }
end
expect("and the step's status") { soon.call { attr(step.(1), "data-status").nil? } }
expect("Enter posted nothing") { js("window.__posted") == 0 }

# --- Delivery --------------------------------------------------------------------

click(next_button)
expect("Continue moves to Delivery") { soon.call { on_step.(2) } }
expect("whose button reads Schedule report") { figure.("next") == "Schedule report" }
click(text: "CSV")
click("#report-skip-empty")
focus("#report-note")
type("Numbers are provisional.")
expect("CSV is chosen, the switch off, and the note counts its letters") do
  soon.call do
    js("document.querySelector('#report-format input[value=csv]').checked") && attr("#report-skip-empty", "aria-checked") == "false" &&
      text("[data-slot='field']:has(#report-note) [data-slot='astryx-component-text-area-counter-value']").to_s.start_with?("24")
  end
end
expect("its rows read the answers") do
  figure.("report") == "Weekly pipeline review" && figure.("runs") == "Mondays at 09:30 PT" && figure.("sent-to") == "1 recipient"
end
click("#report-recipients")
expect("the recipients open") { soon.call { visible?(row.("exec")) } }
click(row.("exec"))
press("Escape")
expect("the last recipient dropped leaves none, and the row says so") { soon.call { recipients.call.empty? && figure.("sent-to") == "—" } }
expect("no error before Schedule report") { stays.call { statuses.(2).empty? } }
click(next_button)
expect("Schedule report shows the recipients' error and the count") do
  soon.call { statuses.(2) == [ "Add at least one recipient." ] && count_line.call == "One problem above needs fixing first." }
end
expect("the step in error, nothing shown") { soon.call { errored.(2) } && toasts.call.empty? && on_next.call }
click("#report-recipients")
expect("the recipients open again") { soon.call { visible?(row.("felix")) } }
click(row.("amara"))
click(row.("felix"))
press("Escape")
expect("two recipients clear it") { soon.call { recipients.call == %w[amara felix] && statuses.(2).empty? && count_line.call.nil? } }
expect("and the row counts them") { figure.("sent-to") == "2 recipients" }
click(back)
expect("Back returns to Schedule") { soon.call { on_step.(1) } && figure.("next") == "Continue" }
click(next_button)
expect("and Continue to Delivery again") { soon.call { on_step.(2) } }

# --- Schedule report ------------------------------------------------------------

click(next_button)
expect("Schedule report shows the toast with the cadence") do
  soon.call { toasts.call == [ "Weekly pipeline review is scheduled · Mondays at 09:30" ] }
end
expect("nothing posts without an address") { js("window.__posted") == 0 }
expect("and starts the draft over on the first step") do
  soon.call do
    on_step.(0) && value("#report-name") == "" && sections.call == %w[summary charts] && recipients.call == %w[exec] &&
      hidden_value.("astryx-component-time-input", "report-time") == "08:00" &&
      hidden_value.("astryx-component-date-input", "report-start-date") == "" && figure.("next") == "Continue" &&
      attr(back, "aria-disabled") == "true"
  end
end
expect("what shows is the draft too: the boxes, the time, the date, the recipient, PDF, the switch on and an empty note") do
  soon.call do
    ticked.call == %w[summary charts] && value("#report-time") == "8:00 AM" && value("#report-start-date") == "" &&
      trigger.("report-recipients").include?("exec-staff@northwind.dev") && !trigger.("report-recipients").include?("Amara") &&
      js("document.querySelector('#report-format input[value=pdf]').checked") && value("#report-note") == "" &&
        attr("#report-skip-empty", "aria-checked") == "true" && js("document.getElementById('report-skip-empty-input').checked") == true
  end
end
expect("with no errors showing anywhere") { [ 0, 1, 2 ].all? { |index| attr(step.(index), "data-status").nil? } && count_line.call.nil? }

# --- the close button -------------------------------------------------------------

js("void document.querySelector(#{close.to_json}).scrollIntoView({ block: 'center' })")
wait(0.2)
hover(close)
expect("the close button's tooltip says Close") do
  soon.call { js("Array.from(document.querySelectorAll('[data-slot=\"tooltip-content\"]')).some((tip) => tip.checkVisibility() && tip.innerText.trim() === 'Close')") }
end
focus("#report-name")
type("Quarterly churn")
click(text: "Segment breakdown")
click("#report-dataset")
expect("the datasets open") { soon.call { visible?("[data-slot='astryx-component-selector-option'][data-value='usage']") } }
click("[data-slot='astryx-component-selector-option'][data-value='usage']")
expect("Product usage is chosen") { soon.call { trigger.("report-dataset") == "Product usage" } }
click(next_button)
expect("a second draft moves on to Schedule") { soon.call { on_step.(1) } }
click(segment.("monthly"))
click(next_button)
expect("and is blocked there on its start date") { soon.call { statuses.(1) == [ "Pick a start date." ] } }
click(close)
expect("the close button puts the boxes and the dataset back") do
  soon.call { ticked.call == %w[summary charts] && trigger.("report-dataset") == "Sales pipeline" }
end
expect("and every field it changed, on the first step") do
  soon.call do
    on_step.(0) && value("#report-name") == "" && sections.call == %w[summary charts] &&
      js("document.getElementById('report-cadence-value').value") == "weekly" && attr(segment.("weekly"), "aria-checked") == "true"
  end
end
expect("with nothing attempted: no error, no count, the stepper plain") do
  soon.call { statuses.(1).empty? && count_line.call.nil? && [ 0, 1, 2 ].all? { |index| attr(step.(index), "data-status").nil? } }
end
expect("and the banner back on the weekly cadence") { soon.call { banner.call == "Mondays at 08:00" } }
expect("the toast was not shown again") { toasts.call.size <= 1 }
