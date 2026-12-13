# frozen_string_literal: true

# The invoice at rest: nineteen lines, the summary of the whole invoice, no
# banner. The scope toggle, the search box and the column filters narrow
# the lines at once, and the summary and the banner follow what shows; a
# search that matches nothing shows the empty state, whose Clear filters
# brings every line back. A column filter is a draft until Apply, which
# marks its funnel; Escape drops the draft. A sort after a filter orders the
# lines that show, aria-sort on its heading. A row's hover card opens on
# hover and on focus, and the demo buttons toast.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

data = "data-astryx-template-table-page"
table = "#table-page-table"
search = "#table-page-search"
# The keys of the lines that show, in the order they stand.
shown = -> { js("Array.from(document.querySelectorAll(#{"#{table} tbody tr[#{data}-line]".to_json})).filter((row) => !row.hidden).map((row) => row.dataset.key)") }
figure = ->(part) { js("document.querySelector(#{"[#{data}-total='#{part}']".to_json}).textContent.trim()") }
summary = -> { %w[subtotal tax total].map { |part| figure.(part) } }
hidden = ->(name) { js("document.querySelector(#{"[#{data}-#{name}]".to_json}).hidden") }
banner_words = -> { js("document.querySelector(#{"[#{data}-banner] [data-slot='astryx-component-banner-description']".to_json}).textContent.trim()") }
funnel = ->(column) { "#{table} [#{data}-filter-trigger='#{column}']" }
panel = ->(column) { "##{attr(funnel.(column), 'aria-controls')}" }
open_panel = ->(column) { js("(() => { const panel = document.querySelector(#{panel.(column).to_json}); return !!panel && !panel.hidden && panel.getClientRects().length > 0 })()") }
act = ->(name, column) { "[#{data}-act='#{name}'][#{data}-column='#{column}']" }
sort_button = ->(column) { "#{table} th[data-column-key='#{column}'] [data-astryx-component-table-sort-button]" }
centre = ->(selector) { js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })") }
toasts = -> { js("Array.from(document.querySelectorAll('[data-slot=\"toast\"]')).map((toast) => toast.textContent.trim())") }
every = %w[li-01 li-02 li-03 li-04 li-05 li-06 li-07 li-08 li-09 li-10 li-11 li-12 li-13 li-14 li-15 li-16 li-17 li-18 li-19]
whole = [ "$101,512.00", "$8,882.30", "$110,394.30" ]

expect("at rest every line shows, the summary is the whole invoice and no banner shows") do
  shown.() == every && summary.() == whole && hidden.("banner") && hidden.("empty") && !hidden.("results")
end
expect("each funnel is named Filter and its heading, at rest and off") do
  %w[description category quantity].zip(%w[Description Category Qty]).all? do |column, header|
    js("document.getElementById(#{attr(funnel.(column), 'aria-labelledby').to_json}).textContent") == "Filter #{header}" &&
      attr(funnel.(column), "#{data}-active").nil?
  end
end
expect("a filtered heading and its Sort button are named by the heading's words alone") do
  js("(() => { const th = document.querySelector(#{"#{table} th[data-column-key='category']".to_json}); const label = document.getElementById(th.getAttribute('aria-labelledby')); return label.innerText.trim() })()") == "Category"
end

# The scope toggle.
click text: "Hourly"
expect("Hourly keeps the thirteen hourly lines and works the summary out from them") do
  soon.() { shown.().size == 13 } && !shown.().include?("li-01") && summary.() == [ "$76,080.00", "$6,657.00", "$82,737.00" ]
end
expect("the banner says the totals are partial, counting what shows") do
  soon.() { !hidden.("banner") } && banner_words.().start_with?("Showing 13 of 19 lines.")
end
click text: "All lines"
expect("All lines brings every line back and the banner goes") { soon.() { shown.() == every } && hidden.("banner") && summary.() == whole }

# The search box.
centre.(search)
click search
type "frontend"
expect("the search keeps the lines whose description holds its words") do
  soon.() { shown.() == %w[li-08 li-09] } && summary.().first == "$31,680.00" && banner_words.().start_with?("Showing 2 of 19 lines.")
end
type "zz"
expect("a search that matches nothing shows the empty state in the table's place, with no banner") do
  soon.() { !hidden.("empty") } && hidden.("results") && hidden.("banner") && text("[#{data}-empty]").include?("No matching line items")
end
shot "empty"
click "[#{data}-empty] button"
expect("Clear filters empties the box and brings every line back") { soon.() { shown.() == every } && value(search) == "" && hidden.("empty") }

# A category filter.
centre.(funnel.(:category))
click funnel.(:category)
expect("a funnel opens its popover") { soon.() { open_panel.(:category) } && attr(funnel.(:category), "aria-expanded") == "true" }
shot "category-popover"
click "#{panel.(:category)} [role='combobox']"
expect("the category control is the selector, All while nothing is applied") do
  soon.() { js("!!document.querySelector(#{"#{panel.(:category)} [role='option']".to_json})") } && text("#{panel.(:category)} [role='combobox']").include?("All")
end
js("Array.from(document.querySelectorAll(#{"#{panel.(:category)} [role='option']".to_json})).find((option) => option.textContent.trim() === 'Development').click()")
expect("nothing narrows before Apply") { soon.() { text("#{panel.(:category)} [role='combobox']").include?("Development") } && shown.() == every }
click act.("apply", "category")
expect("Apply keeps the development lines, closes the popover and marks the funnel") do
  soon.() { shown.() == %w[li-08 li-09 li-10 li-11 li-12 li-13 li-14] } && !open_panel.(:category) &&
    !attr(funnel.(:category), "#{data}-active").nil? && summary.().first == "$50,660.00" && banner_words.().start_with?("Showing 7 of 19 lines.")
end
expect("focus goes back to the funnel") { soon.() { js("document.activeElement === document.querySelector(#{funnel.(:category).to_json})") } }

# A quantity filter on top of it.
click funnel.(:quantity)
expect("the quantity popover opens with its number field focused") { soon.() { open_panel.(:quantity) && js("document.activeElement?.getAttribute('role') === 'spinbutton'") } }
type "24"
click act.("apply", "quantity")
expect("a quantity of 24 leaves the one development line of 24 hours, both funnels marked") do
  soon.() { shown.() == %w[li-14] } && !attr(funnel.(:quantity), "#{data}-active").nil? && !attr(funnel.(:category), "#{data}-active").nil? &&
    summary.() == [ "$3,240.00", "$283.50", "$3,523.50" ]
end
click funnel.(:quantity)
expect("the panel opens on the applied number") { soon.() { open_panel.(:quantity) } && value("#{panel.(:quantity)} input[role='spinbutton']") == "24" }
click act.("reset", "quantity")
expect("Reset clears the column and unmarks its funnel") do
  soon.() { shown.().size == 7 } && attr(funnel.(:quantity), "#{data}-active").nil? && !open_panel.(:quantity)
end

# A draft dropped by Escape.
click funnel.(:description)
expect("the description popover opens on an empty box") { soon.() { open_panel.(:description) } && value("#{panel.(:description)} input") == "" }
type "build"
press "Escape"
expect("Escape closes it and applies nothing") { soon.() { !open_panel.(:description) } && shown.().size == 7 && attr(funnel.(:description), "#{data}-active").nil? }
click funnel.(:description)
expect("it opens again on what is applied, not the dropped draft") { soon.() { open_panel.(:description) } && value("#{panel.(:description)} input") == "" }
press "Escape"

# A sort after the filter.
click sort_button.(:amount)
expect("a sort orders the lines that show by amount, aria-sort on its heading") do
  soon.() { shown.() == %w[li-12 li-13 li-14 li-11 li-10 li-08 li-09] } &&
    attr("#{table} th[data-column-key='amount']", "aria-sort") == "ascending"
end
click sort_button.(:amount)
expect("a second press sorts them the other way") do
  soon.() { shown.() == %w[li-09 li-08 li-10 li-11 li-14 li-13 li-12] } && attr("#{table} th[data-column-key='amount']", "aria-sort") == "descending"
end

# Clearing everything.
centre.("[#{data}-banner] button")
click "[#{data}-banner] button"
expect("Clear all filters brings every line back, sorted as chosen, the funnels off and the banner gone") do
  soon.() { shown.().size == 19 } && shown.().first == "li-09" && hidden.("banner") && summary.() == whole &&
    attr(funnel.(:category), "#{data}-active").nil?
end

# A row's hover card, on hover and on focus.
first_row = "#{table} tbody tr[data-key='li-01']"
centre.(first_row)
hover "#{first_row} td[data-column-key='category']"
card = -> { "##{attr("#{first_row} [data-slot='hover-card-trigger']", 'aria-describedby')}" }
expect("hovering a row opens its card under it") do
  soon.() { js("(() => { const card = document.querySelector(#{card.().to_json}); return !!card && !card.hidden && card.getClientRects().length > 0 })()") } &&
    text(card.()).include?("Share of invoice") && text(card.()).include?("1 × $2,400.00")
end
shot "card"
click "#{card.()} [#{data}-act='dispute']"
expect("Dispute this line toasts the original's words") { soon.() { toasts.().any? { |words| words.include?("Demo: a dispute for Discovery workshop would open here") } } }

# The same card from the keyboard: focus on the row's layer opens it.
press "Escape"
second_row = "#{table} tbody tr[data-key='li-02']"
centre.(second_row)
wait 0.3
focus "#{second_row} [data-slot='hover-card-trigger']"
expect("focus on a row opens its card, which describes it") do
  soon.() do
    id = attr("#{second_row} [data-slot='hover-card-trigger']", "aria-describedby")
    js("(() => { const card = document.getElementById(#{id.to_json}); return !!card && !card.hidden && card.textContent.includes('12 × $145.00') })()")
  end
end

centre.("[data-action~='community--astryx-template-table-page#download']")
click "[data-action~='community--astryx-template-table-page#download']"
expect("Download PDF toasts the original's words") { soon.() { toasts.().any? { |words| words.include?("Demo: the invoice PDF would download here") } } }
