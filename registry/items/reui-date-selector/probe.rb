# frozen_string_literal: true

# The default selector, driven the way a person would: a day, then a range
# under "between" with the pointer's preview and an earlier pick swapping
# the ends; months and quarters; the operator emptying the selection; a
# typed day, year and quarter; the arrows, Today and the keyboard turning
# both calendars; Clear. Each person's change dispatches change once. The
# popover: a pick is a draft until Apply, which writes the trigger's text
# and dispatches change; Cancel keeps the applied value; Escape closes it
# with focus back on its trigger. The dialog applies a range, and the
# language menu switches the i18n example to Spanish. Every state that
# follows an event is polled until it holds.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
day = ->(id, iso) { %(##{id} [data-slot="calendar-day"][data-date="#{iso}"]) }
field = ->(id) { %(##{id} [data-slot="input"]) }
tab = ->(id, value) { %(##{id} [data-slot="tabs-trigger"][data-value="#{value}"]) }
cell = ->(id, period, year, index) { %(##{id} [data-period="#{period}"] button[data-year="#{year}"][data-index="#{index}"]) }
committed = ->(id) { JSON.parse(attr("##{id}", "data-community--reui-date-selector-value-value")) }
changes = ->(id) { js(%(window.reuiDateSelectorChanges.filter((entry) => entry[0] === "#{id}").map((entry) => entry[1]))) }
captions = ->(id) { js(%([...document.querySelectorAll('##{id} [data-slot="calendar-caption"]')].map((caption) => caption.textContent.trim()))) }
readout = ->(id) { text(%([data-reui-date-selector-for="#{id}"])) }
marked = ->(id, iso, name) { js(%([...document.querySelectorAll('#{day.(id, iso)}')].some((button) => button.hasAttribute("#{name}")))) }
command = ->(id, name) { %([commandfor="#{id}"][command="--#{name}"]) }
into_view = ->(selector) { js(%((() => { document.querySelector('#{selector}').scrollIntoView({ block: "center" }); return true })())) }
js(%((() => { window.reuiDateSelectorChanges = []; document.addEventListener("community--reui-date-selector:change", (event) => window.reuiDateSelectorChanges.push([event.target.id, event.detail.value])); return true })()))

main = "reui-date-selector-default"
expect("the selector starts empty on December 2026 and January 2027, today marked") do
  value(field.(main)) == "" && attr(field.(main), "placeholder") == "Select date..." &&
    captions.(main) == [ "December 2026", "January 2027" ] && marked.(main, "2026-12-14", "data-today")
end
expect("it is a group named by its label") { attr("##{main}", "role") == "group" && text("##{attr("##{main}", "aria-labelledby")}") == "Due date" }

click day.(main, "2026-12-10")
expect("a click on December 10 picks it, in the field and as the value") do
  soon.call { value(field.(main)) == "12/10/2026" && committed.(main)["start_date"] == "2026-12-10" && marked.(main, "2026-12-10", "data-selected") }
end
expect("and dispatches change once with { period, operator, start_date }") do
  soon.call { changes.(main) == [ { "period" => "day", "operator" => "is", "start_date" => "2026-12-10" } ] }
end
expect("the JSON under it follows") { soon.call { readout.(main).include?(%("start_date": "2026-12-10")) } }

click tab.(main, "between")
expect("choosing between empties the selection") do
  soon.call { value(field.(main)) == "" && committed.(main) == { "period" => "day", "operator" => "between" } && changes.(main).size == 2 }
end
click day.(main, "2026-12-10")
hover day.(main, "2027-01-06")
expect("with the start picked, the range follows the pointer to January 6") do
  soon.call { marked.(main, "2026-12-20", "data-range-middle") && marked.(main, "2027-01-06", "data-range-end") && !committed.(main).key?("end_date") }
end
click day.(main, "2027-01-06")
expect("a second click ends the range across both calendars") do
  soon.call do
    value(field.(main)) == "12/10/2026 - 01/06/2027" && committed.(main)["end_date"] == "2027-01-06" &&
      marked.(main, "2026-12-10", "data-range-start") && marked.(main, "2027-01-01", "data-range-middle")
  end
end
click day.(main, "2026-12-20")
click day.(main, "2026-12-05")
expect("after a full range a click starts again, and an earlier one swaps the ends") do
  soon.call { value(field.(main)) == "12/05/2026 - 12/20/2026" && committed.(main)["start_date"] == "2026-12-05" }
end

click tab.(main, "month")
expect("the Month tab shows the month grid in place of the calendars, emptied") do
  soon.call do
    visible?(%(##{main} [data-period="month"])) && !visible?(%(##{main} [data-slot="reui-date-selector-days"])) &&
      !visible?(%(##{main} [data-slot="reui-date-selector-nav"])) && committed.(main) == { "period" => "month", "operator" => "between" }
  end
end
click cell.(main, "month", 2025, 2)
click cell.(main, "month", 2025, 0)
expect("March then January 2025 make the range Jan 2025 - Mar 2025, February inside it") do
  soon.call do
    value(field.(main)) == "Jan 2025 - Mar 2025" && attr(cell.(main, "month", 2025, 0), "aria-pressed") == "true" &&
      attr(cell.(main, "month", 2025, 2), "aria-pressed") == "true" && !attr(cell.(main, "month", 2025, 1), "data-in-range").nil?
  end
end

click tab.(main, "is")
click tab.(main, "quarter")
click cell.(main, "quarter", 2025, 1)
expect("under is, Q2 2025 is the value") do
  soon.call { value(field.(main)) == "Q2 2025" && committed.(main) == { "period" => "quarter", "operator" => "is", "year" => 2025, "quarter" => 1 } }
end
expect("each of those changes dispatched change once") { soon.call { changes.(main).size == 12 } }

focus field.(main)
expect("the field takes the hint as its placeholder while it has focus") { soon.call { attr(field.(main), "placeholder") == "Try: 2025, Q4, 05/10/2025" } }
js(%((() => { document.querySelector('#{field.(main)}').select(); return true })()))
type "05/10/2025"
expect("a typed day switches to the day view on its month and picks it") do
  soon.call do
    committed.(main) == { "period" => "day", "operator" => "is", "start_date" => "2025-05-10" } &&
      captions.(main) == [ "May 2025", "June 2025" ] && attr(tab.(main, "day"), "aria-selected") == "true" &&
      value(field.(main)) == "05/10/2025"
  end
end
js(%((() => { document.querySelector('#{field.(main)}').select(); return true })()))
type "2025"
expect("a typed year picks the year 2025") do
  soon.call { committed.(main) == { "period" => "year", "operator" => "is", "year" => 2025 } && attr(cell.(main, "year", 2025, 0), "aria-pressed") == "true" }
end
js(%((() => { document.querySelector('#{field.(main)}').select(); return true })()))
type "Q4"
expect("a typed Q4 is this year's fourth quarter") do
  soon.call { committed.(main) == { "period" => "quarter", "operator" => "is", "year" => 2026, "quarter" => 3 } }
end
js(%((() => { document.activeElement.blur(); return true })()))
expect("leaving the field shows the value as text") { soon.call { value(field.(main)) == "Q4 2026" && attr(field.(main), "placeholder") == "Select date..." } }

click tab.(main, "day")
expect("the day view is still on the typed day's month, Today pointing forward to December") do
  soon.call do
    captions.(main) == [ "May 2025", "June 2025" ] && visible?(%(##{main} [aria-label="Today"] svg[data-direction="past"])) &&
      !visible?(%(##{main} [aria-label="Today"] svg[data-direction="future"]))
  end
end
click %(##{main} [aria-label="Today"])
expect("Today turns both calendars to December 2026") { soon.call { captions.(main) == [ "December 2026", "January 2027" ] } }
click %(##{main} [data-slot="reui-date-selector-nav"] [aria-label="Next month"])
click %(##{main} [data-slot="reui-date-selector-nav"] [aria-label="Next month"])
expect("the next arrow turns both calendars, and Today shows pointing back") do
  soon.call do
    captions.(main) == [ "February 2027", "March 2027" ] && visible?(%(##{main} [aria-label="Today"])) &&
      visible?(%(##{main} [aria-label="Today"] svg[data-direction="future"]))
  end
end
click %(##{main} [aria-label="Today"])
expect("Today turns them back to December and hides") do
  soon.call { captions.(main) == [ "December 2026", "January 2027" ] && !visible?(%(##{main} [aria-label="Today"])) }
end
focus day.(main, "2026-12-31")
press "ArrowDown"
expect("ArrowDown from December 31 moves to January 7 and turns both calendars") do
  soon.call { captions.(main) == [ "January 2027", "February 2027" ] && js("document.activeElement?.dataset.date") == "2027-01-07" }
end
press "Enter"
expect("Enter picks it") { soon.call { value(field.(main)) == "01/07/2027" && committed.(main)["start_date"] == "2027-01-07" } }
count_before = changes.(main).size
click %(##{main} [data-slot="reui-date-selector-clear"])
expect("the clear button empties the value and says so") do
  soon.call { value(field.(main)) == "" && committed.(main) == { "period" => "day", "operator" => "is" } && changes.(main).size == count_before + 1 }
end
expect("and hides itself") { soon.call { !visible?(%(##{main} [data-slot="reui-date-selector-clear"])) } }

popover = "reui-date-selector-popover"
into_view.(%([data-slot="popover-trigger"]))
wait 0.2
click %([data-slot="popover-trigger"])
expect("the popover opens with the selector in it") { soon.call { visible?("##{popover}") } }
click day.(popover, "2026-12-10")
expect("a pick in the popover is a draft: the trigger still reads Select a date, nothing dispatched") do
  soon.call { value(field.(popover)) == "12/10/2026" } && readout.(popover) == "Select a date" && changes.(popover).empty? &&
    !committed.(popover).key?("start_date")
end
click command.(popover, "apply")
expect("Apply commits it: the trigger reads 12/10/2026 and change fires once") do
  soon.call do
    readout.(popover) == "12/10/2026" && changes.(popover) == [ { "period" => "day", "operator" => "is", "start_date" => "2026-12-10" } ] &&
      committed.(popover)["start_date"] == "2026-12-10"
  end
end
expect("and the popover closes, focus back on its trigger") { soon.call { !visible?("##{popover}") && active.include?("popover-trigger") } }
click %([data-slot="popover-trigger"])
expect("it opens again on the applied day") { soon.call { visible?("##{popover}") && value(field.(popover)) == "12/10/2026" } }
click day.(popover, "2026-12-24")
click command.(popover, "cancel")
expect("Cancel closes it and keeps the applied value") do
  soon.call { !visible?("##{popover}") && readout.(popover) == "12/10/2026" && changes.(popover).size == 1 && value(field.(popover)) == "12/10/2026" }
end
into_view.(%([data-slot="popover-trigger"]))
wait 0.2
click %([data-slot="popover-trigger"])
expect("opened once more") { soon.call { visible?("##{popover}") } }
press "Escape"
expect("Escape closes the popover and returns focus to its trigger") { soon.call { !visible?("##{popover}") && active.include?("popover-trigger") } }

dialog = "reui-date-selector-dialog"
click "##{dialog}-trigger"
expect("the dialog opens with its selector") { soon.call { visible?("##{dialog}") } }
click tab.(dialog, "between")
click day.(dialog, "2026-12-10")
click day.(dialog, "2026-12-12")
click command.(dialog, "apply")
expect("Apply in the dialog writes the range to its trigger and closes it") do
  soon.call { readout.(dialog) == "12/10/2026 - 12/12/2026" && !visible?("##{dialog}") && changes.(dialog).size == 1 }
end

french = "reui-date-selector-i18n-fr"
spanish = "reui-date-selector-i18n-es"
expect("the i18n example starts in French") { visible?("##{french}-trigger") && !visible?("##{spanish}-trigger") && readout.(french) == "Sélectionner une date" }
into_view.(%([data-slot="dropdown-menu-trigger"]))
wait 0.2
click %([data-slot="dropdown-menu-trigger"])
expect("the language menu opens") { soon.call { visible?(%([data-slot="dropdown-menu-radio-item"][data-value="es"])) } }
click %([data-slot="dropdown-menu-radio-item"][data-value="es"])
expect("choosing Español shows the Spanish trigger in place of the French one") do
  soon.call { visible?("##{spanish}-trigger") && !visible?("##{french}-trigger") && text(%([data-slot="dropdown-menu-trigger"])).include?("Español") }
end
click "##{spanish}-trigger"
expect("its dialog speaks Spanish: months, Monday first, operators and periods") do
  soon.call do
    visible?("##{spanish}") && captions.(spanish) == [ "Diciembre 2026", "Enero 2027" ] &&
      text(%(##{spanish} [data-slot="calendar-weekday"])) == "Lu" && text(tab.(spanish, "before")) == "antes de" && text(tab.(spanish, "half-year")) == "Semestre"
  end
end
click day.(spanish, "2026-12-10")
click command.(spanish, "apply")
expect("Aplicar writes 10/12/2026, days first") { soon.call { readout.(spanish) == "10/12/2026" && !visible?("##{spanish}") } }
