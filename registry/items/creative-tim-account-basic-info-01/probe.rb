# frozen_string_literal: true

require "date"

# The demo has no server to post to: hold the submit back so a click stays
# on the page, and count it.
js(%{(() => {
  window.accountSubmits = 0;
  document.addEventListener("submit", (event) => { event.preventDefault(); window.accountSubmits += 1; }, true);
})()})

form = "#demo form"

# Twelve labels, each led by a decorative icon, and the values the original
# starts with.
labels = js(%{[...document.querySelectorAll("#{form} [data-slot=field-label]")].map((label) => label.textContent.replace(/\\s+/g, " ").trim())})
note("the labels", labels)
expect("all twelve labels are on the page, in the original's order") do
  labels == [ "First Name", "Last Name", "Gender", "Birth Date", "Profession", "Education", "Email Address",
             "Confirm Email", "Phone Number", "Location", "Preferred Language", "Timezone" ]
end
expect("every label leads with an icon a screen reader skips") do
  js(%{[...document.querySelectorAll("#{form} [data-slot=field-label]")].every((label) => label.firstElementChild?.tagName === "svg" && label.firstElementChild.getAttribute("aria-hidden") === "true")})
end
expect("the inputs start with the original's values") do
  %w[first_name last_name email email_confirmation phone location].map { |field| value("#account_#{field}") } ==
    [ "Emma", "Roberts", "emma@mail.com", "emma@mail.com", "+1 (555) 123-4567", "Florida, USA" ]
end
expect("the selects start on Female, UI/UX Designer, University, English and Eastern Time (ET)") do
  %w[gender profession education language timezone].map { |field| text("#account_#{field} [data-slot=select-value]") } ==
    [ "Female", "UI/UX Designer", "University", "English", "Eastern Time (ET)" ]
end
expect("the two email fields take an email") { %w[email email_confirmation].all? { |field| attr("#account_#{field}", "type") == "email" } }
click 'label[for="account_first_name"]'
expect("a click on the First Name label focuses its field") { js("document.activeElement.id") == "account_first_name" }

# Gender: open the select, choose Other.
click "#account_gender"
wait 0.3
expect("the gender select opens on its four options") do
  js(%{[...document.querySelectorAll('[data-slot=select-content][data-open] [data-slot=select-item]')].map((item) => item.textContent.trim())}) ==
    [ "Male", "Female", "Other", "Prefer not to say" ]
end
click '[data-slot=select-content][data-open] [data-slot=select-item][data-value="other"]'
wait 0.3
expect("choosing Other shows it in the trigger") { text("#account_gender [data-slot=select-value]") == "Other" }
expect("and the form sends it") { value('select[name="account[gender]"]') == "other" }

# Birth date: open the picker, pick the 15th of the month it shows.
trigger = '#account_birth_date [data-slot="popover-trigger"]'
expect("the birth date reads Select a date") { text(trigger) == "Select a date" }
click trigger
wait 0.4
day = js(%{(() => {
  const days = [...document.querySelectorAll('[data-slot=calendar-day]')].filter((day) => day.getBoundingClientRect().height > 0 && !day.hasAttribute("data-outside"));
  return days.find((day) => day.dataset.date.endsWith("-15"))?.dataset.date;
})()})
note("the day picked", day)
expect("the calendar opens on a month with a 15th") { day.to_s.match?(/\A\d{4}-\d{2}-15\z/) }
click %([data-slot="calendar-day"][data-date="#{day}"])
wait 0.4
picked = Date.iso8601(day.to_s)
expect("the trigger shows the picked date in words") { text(trigger) == picked.strftime("%B %-d, %Y") }
expect("the form sends it as an ISO date") { value('input[name="account[birth_date]"]') == day }
expect("and the calendar has closed") { !visible?('[data-slot="calendar"]') }

# Cancel does not submit; Save Changes does.
click text: "Cancel"
expect("Cancel sends nothing") { js("window.accountSubmits") == 0 }
click text: "Save Changes"
expect("Save Changes submits the form once") { js("window.accountSubmits") == 1 }
