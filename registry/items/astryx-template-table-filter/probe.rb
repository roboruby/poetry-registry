# frozen_string_literal: true

# The page at rest: 55 open jobs grouped by customer under the table's
# group headers that count them, sorted by priority. A press on a Sort
# button sorts inside each section, the headers staying on top; a
# header's chevron folds its section. The search and Clear all narrow and
# widen the rows and the count. Priority's chip reads its clause. A row's
# box swaps the toolbar for the bulk bar, Unselect All brings it back. A
# row opens its details in the end panel, and Close details shuts it. The
# "+N" holds the filters the row hides. Power search shows the same
# filters as tokens, and a token removed there lets the chips go. View
# options regroup the rows, and a saved view restores its filters and its
# frozen edges. New job stamps its toast.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "[data-slot='astryx-template-table-filter']"
data = "data-astryx-template-table-filter"
body = "#{block} [data-slot='astryx-component-table'] > [data-slot='table-container'] > table > tbody"
results = "#{block} [#{data}-results]"
toolbar = "#{block} [#{data}-toolbar]"
bulk = "#{block} [#{data}-bulk]"
panel = "#{block} [#{data}-panel]"
power = "#{block} [#{data}-power]"
token = "#{power} .astryx-component-power-search-box > [data-slot='astryx-component-token']"
job_row = ->(id) { "#{body} > tr[data-key='#{id}']" }

# The body's rows as the eye reads them: "# name (count)" for a group
# header, the job's id for a row; rows out of sight left out.
rows = lambda do
  js(<<~JS)
    Array.from(document.querySelectorAll(#{"#{body} > tr".to_json})).filter((row) => row.checkVisibility()).map((row) =>
      row.hasAttribute("data-group-header") ? "# " + row.textContent.trim().replace(/\\s+/g, " ") : row.getAttribute("data-key"))
  JS
end
headers = -> { rows.().select { |row| row.start_with?("# ") }.map { |row| row[2..].sub(/ \(\d+\)\z/, "") } }
# The jobs shown, as the browser reads them.
jobs = -> { js("Array.from(document.querySelectorAll(#{"#{body} > tr[#{data}-job]".to_json})).filter((row) => !row.hidden).map((row) => JSON.parse(row.getAttribute(#{"#{data}-job".to_json})))") }
# The jobs the filters keep, folded sections or not.
shown = -> { js("document.querySelectorAll(#{"#{body} > tr[#{data}-job]:not([data-astryx-component-table-filtered])".to_json}).length") }
hidden = ->(selector) { js("(() => { const node = document.querySelector(#{selector.to_json}); return !node || node.hidden || node.closest('[hidden]') !== null })()") }
heading = ->(column) { "#{block} th[data-column-key='#{column}']" }
chip_text = ->(field) { text("#{block} [#{data}-filter='#{field}'] [data-community--astryx-component-multi-selector-target~='valueText']") }
tokens = -> { js("Array.from(document.querySelectorAll(#{token.to_json})).map((each) => each.querySelector(\"[data-slot='astryx-component-token-label']\").textContent.replace(/\\s+/g, ' ').trim())") }
sticky = ->(column) { js("getComputedStyle(document.querySelector(#{heading.(column).to_json})).position") == "sticky" }

expect("at rest: 55 open jobs, the count saying so") { text(results) == "55 results" && shown.() == 55 }
expect("the rows group under the table's customer headers that count them, Beacon Street Bistro first") do
  list = rows.()
  list.first == "# Beacon Street Bistro (10)" && headers.().size == 7 && js("document.querySelectorAll(#{"#{body} > tr[data-group-header][data-grouping='customer']".to_json}).length") == 7
end
expect("sorted by priority at load: aria-sort on Priority, each section urgent first") do
  ranks = { "urgent" => 0, "high" => 1, "normal" => 2 }
  attr(heading.("priority"), "aria-sort") == "ascending" &&
    jobs.().chunk_while { |a, b| a["customer"] == b["customer"] }.all? { |group| group.map { |job| ranks[job["priority"]] } == group.map { |job| ranks[job["priority"]] }.sort }
end
expect("no job is completed while Status holds the four open statuses") { jobs.().none? { |job| job["status"] == "completed" } }
expect("the Status chip reads its first status and a count, from the multi-selector's own format") { chip_text.("status") == "Scheduled, +3" }
expect("the power search holds the same filter, hidden") do
  hidden.(power) && JSON.parse(attr("#{power} [data-slot='astryx-component-power-search']", "data-community--astryx-component-power-search-value-value") || "[]").map { |filter| filter["field"] } == [ "status" ]
end

# Sort by Job: each section in summary order, its header still first.
click "#{heading.('summary')} [data-astryx-component-table-sort-button]"
expect("a press on Job's Sort button sorts each section by summary, headers on top") do
  soon.call do
    list = jobs.()
    attr(heading.("summary"), "aria-sort") == "ascending" && rows.().first.start_with?("# Beacon") &&
      list.chunk_while { |a, b| a["customer"] == b["customer"] }.all? { |group| group.map { |job| job["summary"] } == group.map { |job| job["summary"] }.sort_by(&:downcase) }
  end
end
expect("the sections keep their own order") { headers.() == [ "Beacon Street Bistro", "Elm & 5th Lofts", "Harborview Grand Hotel", "Northgate Dental Group", "Pinnacle Property Mgmt", "Riverside Athletic Club", "Summit Medical Plaza" ] }
click "#{heading.('priority')} [data-astryx-component-table-sort-button]"
expect("Priority sorts again") { soon.call { attr(heading.("priority"), "aria-sort") == "ascending" && attr(heading.("summary"), "aria-sort").nil? } }

# Fold a section.
chevron = "#{body} > tr[data-group-header][data-grouping='customer']:not([hidden]) [data-slot='astryx-component-table-group-toggle']"
click chevron
expect("the chevron folds its section: Expand group, its rows hidden") do
  soon.call { attr(chevron, "aria-expanded") == "false" && attr(chevron, "aria-label") == "Expand group Beacon Street Bistro" && rows.()[1] == "# Elm & 5th Lofts (9)" }
end
click chevron
expect("and opens it again") { soon.call { attr(chevron, "aria-expanded") == "true" && !rows.()[1].start_with?("# ") } }

# Search, then Clear all.
focus "#{block} [#{data}-search] input"
type "ice machine"
expect("the search narrows the rows and the count follows") do
  soon.call { shown.() > 0 && shown.() < 55 && text(results) == "#{shown.()} results" && jobs.().all? { |job| job["summary"].downcase.include?("ice machine") } }
end
expect("the headers count only what the search leaves") { soon.call { rows.().first.match?(/\A# Beacon Street Bistro \(\d\)\z/) } }
click "#{block} [#{data}-clear] [#{data}-clear-all]"
expect("Clear all drops the search and the status filter: all 125 jobs, and Clear all goes") do
  soon.call { text(results) == "125 results" && shown.() == 125 && hidden.("#{block} [#{data}-clear]") && value("#{block} [#{data}-search] input") == "" }
end
expect("the Status chip reads its field again") { chip_text.("status") == "Status" }

# Selection: the bulk bar replaces the toolbar.
first = jobs.().first["id"]
second = jobs.()[1]["id"]
click "#{job_row.(first)} [data-astryx-component-table-select]"
expect("a row's box swaps the toolbar for the bulk bar") do
  soon.call { hidden.(toolbar) && !hidden.(bulk) && text("#{bulk} [#{data}-selected]") == "1 job selected" }
end
expect("the heading's box is mixed") { attr("#{block} [data-astryx-component-table-select-all]", "aria-checked") == "mixed" }
click "#{job_row.(second)} [data-astryx-component-table-select]"
expect("a second box: 2 jobs selected") { soon.call { text("#{bulk} [#{data}-selected]") == "2 jobs selected" } }
click "#{bulk} [#{data}-toast='assign']"
expect("Assign names the chosen jobs in its toast") do
  soon.call { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).some((toast) => toast.textContent.includes(#{"Demo: a technician would be assigned to #{first}, #{second} here".to_json}))") }
end
click text: "Unselect All"
expect("Unselect All brings the toolbar back") { soon.call { !hidden.(toolbar) && hidden.(bulk) } }

# A row opens its details.
click "#{job_row.(first)} td[data-column-key='customer']"
expect("a press on a row opens its details in the end panel, the row current") do
  job = jobs.().find { |each| each["id"] == first }
  soon.call do
    !hidden.(panel) && attr(job_row.(first), "aria-current") == "true" &&
      text("#{panel} [#{data}-detail-summary]") == job["summary"] && text("#{panel} [#{data}-detail-field='customer']") == job["customer"]
  end
end
click "#{panel} [#{data}-close]"
expect("Close details shuts it and gives the row focus") { soon.call { hidden.(panel) && attr(job_row.(first), "aria-current").nil? && js("document.activeElement === document.querySelector(#{job_row.(first).to_json})") } }
focus job_row.(second)
press "Enter"
expect("Enter on a focused row opens its details too") { soon.call { !hidden.(panel) && attr(job_row.(second), "aria-current") == "true" } }
click "#{panel} [#{data}-close]"

# New job's toast.
click text: "New job"
expect("New job stamps its toast") do
  soon.call { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).some((toast) => toast.textContent.includes('Demo: a new job form would open here'))") }
end

# The "+N": the filters the row hides, moved into its panel and back.
more = "#{block} [#{data}-more]"
folded = -> { js("Array.from(document.querySelectorAll(#{"#{block} [id='table-filter-filter-list'] > [data-slot='astryx-component-overflow-list-item']".to_json})).filter((item) => item.hidden).length") }
expect("the row hides some filters behind +N: the list draws the count, the page names the button") do
  soon.call do
    count = folded.()
    count.positive? && attr("#{more} [data-slot='astryx-component-overflow-list-count']", "data-astryx-component-overflow-list-text") == "+#{count}" &&
      attr("#{more} [data-slot='popover-trigger']", "aria-label") == "#{count} more #{count == 1 ? 'filter' : 'filters'}" &&
      text("#{more} [data-slot='astryx-component-overflow-list-count']") == ""
  end
end
hidden_count = folded.()
click "#{more} [data-slot='popover-trigger']"
expect("+N opens a panel holding the hidden filters") do
  soon.call { js("document.querySelectorAll(#{"[#{data}-more-body] [#{data}-filter]".to_json}).length") == hidden_count && js("document.querySelector(#{"[#{data}-more-body] [#{data}-filter='quote']".to_json}) !== null") }
end
click "[#{data}-more-body] [#{data}-filter='quote'] [data-slot='astryx-component-complex-selector-box']"
expect("the quote's panel opens on the whole range") { soon.call { js("(() => { const text = document.querySelector('[#{data}-quote-text]'); return text && text.textContent.trim() })()") == "$0 – $9,000" } }
focus "[#{data}-quote] [role='slider']"
press "PageUp"
expect("a step of the low thumb commits a range: the trigger reads it through its own seat and the rows narrow") do
  soon.call do
    text("[#{data}-filter='quote'] [data-slot='astryx-component-complex-selector-text']") == "Quote over $1,000" &&
      jobs.().all? { |job| job["quoted"] >= 1000 } && text(results) == "#{shown.()} results" && text("[#{data}-quote-text]") == "$1,000 – $9,000"
  end
end
click "[#{data}-quote-clear]"
expect("Clear puts the whole range back") { soon.call { text("[#{data}-filter='quote'] [data-slot='astryx-component-complex-selector-text']") == "Quote" && shown.() == 125 } }
click text: "Done"

# Priority, in the panel, reads its clause from the selector's own value seat.
priority_box = "[#{data}-filter='priority']"
click "[#{data}-more-body] #{priority_box} [data-slot='astryx-component-selector-trigger']"
click "[#{data}-more-body] #{priority_box} [data-slot='astryx-component-selector-option'][data-value='urgent']"
expect("choosing Urgent: the chip reads Priority is Urgent, filled, and only urgent jobs show") do
  soon.call do
    text("#{priority_box} [data-slot='astryx-component-selector-value-content']") == "Priority is Urgent" &&
      attr(priority_box, "#{data}-set") == "" && shown.().positive? && jobs.().all? { |job| job["priority"] == "urgent" }
  end
end
press "Escape"
expect("closing it puts them back in the row") { soon.call { js("document.querySelectorAll(#{"[#{data}-more-body] [#{data}-filter]".to_json}).length") == 0 && js("document.querySelectorAll(#{"#{block} [id='table-filter-filter-list'] [#{data}-filter]".to_json}).length") == 6 } }

# Power search: the same filters as tokens.
click "#{block} [#{data}-power-toggle='on']"
expect("the power search toggle swaps the filter row for the power search, its way back leading the view controls") do
  soon.call { !hidden.(power) && hidden.("#{block} [#{data}-filters]") && !hidden.("#{block} [#{data}-power-end]") }
end
expect("its token is the chips' filter, Priority is Urgent") { soon.call { tokens.().size == 1 && tokens.().first.match?(/\APriority: is ?Urgent\z/) } }
note("the token reads", tokens.())
expect("its count is the page's") { soon.call { text("#{power} [data-slot='astryx-component-power-search-count']") == "#{shown.()} results" } }
click "#{token} [data-slot='astryx-component-token-remove']"
expect("removing the token in the power search widens the rows") { soon.call { tokens.().empty? && shown.() == 125 && text(results) == "125 results" } }
click "#{block} [#{data}-power-toggle='off']"
expect("the way back brings the filter row, Priority let go") do
  soon.call { hidden.(power) && !hidden.("#{block} [#{data}-filters]") && attr(priority_box, "#{data}-set").nil? && attr("#{priority_box} [data-controller~='community--astryx-component-selector']", "data-community--astryx-component-selector-value-value").to_s == "" }
end

# A search that matches nothing offers Clear all and Power search.
focus "#{block} [#{data}-search] input"
type "zzzz"
expect("no match: the empty state replaces the table") { soon.call { shown.().zero? && !hidden.("#{block} [#{data}-empty]") && hidden.("#{block} [#{data}-table]") } }
click "#{block} [#{data}-power-open]"
expect("its Power search opens the power search") { soon.call { !hidden.(power) && hidden.("#{block} [#{data}-filters]") } }
click "#{block} [#{data}-power-toggle='off']"
click "#{block} [#{data}-empty] [#{data}-clear-all]"
expect("its Clear all brings every job back") { soon.call { shown.() == 125 && hidden.("#{block} [#{data}-empty]") } }

# View options: density and grouping.
view_trigger = "#{block} [#{data}-view-options] [data-slot='popover-trigger']"
radio = ->(option, value) { js(%((() => { document.querySelector('[#{data}-option="#{option}"] input[value="#{value}"]').click(); return true })())) }
click view_trigger
expect("View options opens on Density") { soon.call { js("(() => { const title = document.querySelector('[#{data}-section-heading]'); return title && title.textContent.trim() })()") == "Density" } }
radio.("density", "compact")
expect("Compact tightens the table and drops the job's id line") do
  soon.call { attr("#{block} [data-slot='astryx-component-table']", "data-density") == "compact" && js("getComputedStyle(document.querySelector(#{"#{body} [#{data}-job] .astryx-template-table-filter-job-id".to_json})).display") == "none" }
end
radio.("density", "balanced")
click "[#{data}-section-button='grouping']"
expect("the rail shows Grouping under its title") { soon.call { js("document.querySelector('[#{data}-section-heading]').textContent.trim()") == "Grouping" && attr("[#{data}-section-button='grouping']", "aria-current") == "true" } }
radio.("grouping", "status")
expect("grouping by status heads the rows by status, in their order") do
  soon.call { headers.() == [ "Scheduled", "In progress", "On hold", "Overdue", "Completed" ] && shown.() == 125 && rows.()[1] == "SJ-2148" }
end
radio.("grouping", "none")
expect("no grouping: no header in sight, every job in the sort's order (the most urgent first, in their own order)") { soon.call { headers.().empty? && shown.() == 125 && rows.().first == "SJ-2148" } }
radio.("grouping", "customer")
press "Escape"
expect("back to customers, the sections whole again") { soon.call { rows.().first == "# Beacon Street Bistro (15)" && rows.()[1] == "SJ-2139" } }

# The first column is frozen while the table scrolls sideways.
expect("the Job column (with the boxes) is frozen at the start, Customer and the end not") do
  sticky.("summary") && sticky.("__selection") && !sticky.("customer") && !sticky.("quoted")
end
expect("Job holds its place past the 48px boxes, Customer past Job at its floor") do
  inset = ->(column) { js("getComputedStyle(document.querySelector(#{heading.(column).to_json})).insetInlineStart") }
  inset.("summary") == "48px" && inset.("customer") == "408px" && js("document.querySelector(#{heading.('__selection').to_json}).getBoundingClientRect().width") == 48
end

# Saved views.
click "#{block} [#{data}-views-toggle]"
expect("the saved views take the filter row's place") { soon.call { hidden.("#{block} [#{data}-filters]") && !hidden.("#{block} [#{data}-views]") && hidden.("#{block} [#{data}-view-options]") } }
expect("All is pressed while no view is") { attr("#{block} [#{data}-view='']", "aria-pressed") == "true" }
click text: "Needs dispatch"
expect("Needs dispatch keeps only scheduled jobs and presses its chip") do
  soon.call do
    jobs.().all? { |job| job["status"] == "scheduled" } && shown.().positive? && text(results) == "#{shown.()} results" &&
      attr("#{block} [#{data}-view='needs-dispatch']", "aria-pressed") == "true" && attr("#{block} [#{data}-view='']", "aria-pressed") == "false"
  end
end
expect("its single status reads on the Status chip") { chip_text.("status") == "Scheduled" }
click text: "Luis's jobs"
expect("Luis's jobs: his jobs only, grouped by status") do
  soon.call { jobs.().all? { |job| job["technician"] == "Luis Camarena" } && rows.().first.start_with?("# Scheduled") }
end
click text: "High value"
expect("High value: quotes of $1,000 and over, compact, the Quote column frozen at the end") do
  soon.call do
    jobs.().all? { |job| job["quoted"] >= 1000 } && attr("#{block} [data-slot='astryx-component-table']", "data-density") == "compact" &&
      sticky.("quoted") && !sticky.("scheduledAt") && text("[#{data}-filter='quote'] [data-slot='astryx-component-complex-selector-text']") == "Quote over $1,000"
  end
end
click "#{block} [#{data}-view='']"
expect("All clears the filters and keeps the view") { soon.call { shown.() == 125 && sticky.("quoted") && attr("#{block} [#{data}-view='']", "aria-pressed") == "true" } }
click "#{block} [#{data}-views-toggle]"
expect("the filter row comes back") { soon.call { !hidden.("#{block} [#{data}-filters]") && hidden.("#{block} [#{data}-views]") } }
