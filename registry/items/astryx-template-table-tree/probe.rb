# frozen_string_literal: true

# The page at rest: src open, the repository chosen, nothing searched or
# sorted. A folder's chevron opens and closes it (aria-expanded,
# aria-controls); the heading's chevron opens every folder, then closes
# them all. A sort orders each folder's entries in place, children never
# leaving their parent, aria-sort on the heading. Go to file prunes the
# tree to the matching branches, opens them, works each folder's commit
# out again from what is left and suspends the chevrons; clearing it
# brings back the folders that were open. A query that finds nothing
# shows the empty state. A folder's name chooses it: the header's path,
# the wash and its README follow. The arrow keys walk the rows, and a demo
# button shows its toast.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end

block = "#table-tree"
data = "data-astryx-template-table-tree"
table = "#table-tree-table"
row = ->(path) { "#{table} tbody tr[data-key='#{path}']" }
toggle = ->(path) { "#{row.(path)} [#{data}-toggle]" }
expand_all = "#{table} [#{data}-expand-all]"
sort_button = ->(column) { "#{table} th[data-column-key='#{column}'] [data-astryx-component-table-sort-button]" }
search = "#table-tree-search"
# The names of the rows that show, in the order they stand.
names = -> { js("Array.from(document.querySelectorAll(#{"#{table} tbody tr[data-key]".to_json})).filter((row) => !row.hidden).map((row) => row.getAttribute('data-key').split('/').pop())") }
# A row's message and date as they read.
commit = ->(path) { js("Array.from(document.querySelectorAll(#{"#{row.(path)} [#{data}-message-text], #{row.(path)} [#{data}-age]".to_json})).map((node) => node.textContent.trim())") }
shows = ->(selector) { js("(() => { const node = document.querySelector(#{selector.to_json}); return !!node && node.getClientRects().length > 0 })()") }
rest = %w[.github docs src components lib main.ts ui.tsx tests .gitignore LICENSE README.md package.json tsconfig.json]

expect("at rest src is open, its folders rolled up from the newest commit beneath them") do
  names.() == rest && commit.("src") == [ "fix: keep pointer capture through a drag (#417)", "2 hours ago" ] &&
    commit.("tests") == [ "test: cover degenerate bounding boxes (#414)", "20 hours ago" ]
end
expect("src's chevron is expanded and controls the four rows under it") do
  attr(toggle.("src"), "aria-expanded") == "true" && attr(toggle.("src"), "aria-label") == "Collapse row" &&
    attr(toggle.("src"), "aria-controls").split.size == 4 && attr(toggle.("docs"), "aria-expanded") == "false"
end
expect("the stripes count only the rows that show") do
  js("getComputedStyle(document.querySelector(#{row.("docs").to_json})).backgroundColor") != js("getComputedStyle(document.querySelector(#{row.(".github").to_json})).backgroundColor") &&
    js("getComputedStyle(document.querySelector(#{row.("src").to_json})).backgroundColor") == js("getComputedStyle(document.querySelector(#{row.(".github").to_json})).backgroundColor")
end

click toggle.("docs")
expect("a folder's chevron opens it, its entries right under it") do
  soon.() { names.()[1, 6] == %w[docs architecture README.md contributing.md getting-started.md src] } &&
    attr(toggle.("docs"), "aria-expanded") == "true" && attr(toggle.("docs"), "aria-label") == "Collapse row"
end
click toggle.("docs")
expect("a second press closes it") { soon.() { names.() == rest } && attr(toggle.("docs"), "aria-expanded") == "false" }

click sort_button.("committed")
expect("a date sort orders each folder's entries in place, oldest first, aria-sort on the heading") do
  soon.() { names.() == %w[LICENSE .gitignore tsconfig.json docs tests package.json .github src ui.tsx main.ts lib components README.md] } &&
    attr("#{table} th[data-column-key='committed']", "aria-sort") == "ascending"
end
click sort_button.("committed")
expect("descending keeps children under their parent") do
  soon.() { names.() == %w[README.md src components lib main.ts ui.tsx .github package.json tests docs tsconfig.json .gitignore LICENSE] } &&
    attr("#{table} th[data-column-key='committed']", "aria-sort") == "descending"
end
click sort_button.("committed")
expect("a third press brings back the tree's own order") { soon.() { names.() == rest } && attr("#{table} th[data-column-key='committed']", "aria-sort").nil? }
click sort_button.("name")
click sort_button.("name")
expect("Name descending puts files before folders, each folder's entries in place") do
  soon.() { names.() == %w[tsconfig.json README.md package.json LICENSE .gitignore tests src ui.tsx main.ts lib components docs .github] }
end
click sort_button.("name")
expect("and back to the tree's own order") { soon.() { names.() == rest } }

resize = "#{table} [#{data}-resize='name']"
widths = -> { js("['name', 'message', 'committed'].map((key) => Math.round(document.querySelector(`#table-tree-table th[data-column-key='${key}']`).getBoundingClientRect().width))") }
before = widths.()
expect("Name's resize handle is a vertical separator named for its column, valued at its width") do
  attr(resize, "role") == "separator" && attr(resize, "aria-orientation") == "vertical" &&
    js("document.getElementById(#{attr(resize, "aria-labelledby").to_json}).textContent") == "Resize column Name" &&
    attr(resize, "aria-valuenow") == before[0].to_s
end
focus resize
press "ArrowRight"
expect("ArrowRight gives Name 10px from the message column, the date column unmoved") do
  soon.() { widths.() == [ before[0] + 10, before[1] - 10, before[2] ] } && attr(resize, "aria-valuenow") == (before[0] + 10).to_s
end
press "Home"
expect("Home takes Name to its 240px floor") { soon.() { widths.()[0] == 240 && widths.()[2] == before[2] } }
expect("a resize sorts nothing") { attr("#{table} th[data-column-key='name']", "aria-sort").nil? && names.() == rest }

focus search
type "geometry"
expect("Go to file keeps the matching branches and opens them") do
  soon.() { names.() == %w[src lib geometry.ts tests geometry.test.ts] } && attr(toggle.("tests"), "aria-expanded") == "true"
end
expect("each folder's commit is worked out again from what is left, and the matches are counted") do
  commit.("src") == [ "perf: stop reallocating the bounds buffer (#414)", "20 hours ago" ] &&
    text("#{block} [#{data}-count]") == "2 results"
end
click toggle.("src")
expect("while a query holds the tree open, a chevron does nothing") { names.() == %w[src lib geometry.ts tests geometry.test.ts] }
click "#{block} [#{data}-search] button[aria-label='Clear Go to file']"
expect("clearing it brings back the folders that were open and the folders' commits") do
  soon.() { names.() == rest } && attr(toggle.("tests"), "aria-expanded") == "false" &&
    commit.("src") == [ "fix: keep pointer capture through a drag (#417)", "2 hours ago" ] && !shows.("#{block} [#{data}-count]")
end

focus search
type "zzz"
expect("a query that finds nothing shows the empty state in place of the content") do
  soon.() { shows.("#{block} .astryx-template-table-tree-empty") && !shows.(table) }
end
click text: "Clear search"
expect("Clear search empties the field and brings the content back") { soon.() { names.() == rest && value(search) == "" } }

click "#{row.("docs")} a"
expect("a folder's name chooses it: it opens, washed and aria-selected") do
  soon.() { attr(row.("docs"), "aria-selected") == "true" } && attr(toggle.("docs"), "aria-expanded") == "true" &&
    js("getComputedStyle(document.querySelector(#{row.("docs").to_json})).boxShadow") != "none"
end
expect("the header shows its path and the README follows the folder") do
  shows.("#{block} nav[#{data}-trail='docs']") && !shows.("#{block} nav[#{data}-trail='']") &&
    shows.("#{block} [#{data}-readme='docs']") && !shows.("#{block} [#{data}-readme='']")
end
click "#{block} nav[#{data}-trail='docs'] button[#{data}-crumb='']"
expect("a crumb goes back to the repository") do
  soon.() { shows.("#{block} nav[#{data}-trail='']") } && shows.("#{block} [#{data}-readme='']") && attr(row.("docs"), "aria-selected").nil?
end
click toggle.("docs")

click "#{row.("src")} td[data-column-key='message']"
expect("a click on a row makes it the table's one Tab stop") { soon.() { js("document.activeElement === document.querySelector(#{row.("src").to_json})") } && attr(row.("src"), "tabindex") == "0" }
press "ArrowDown"
expect("ArrowDown moves to the next row") { soon.() { attr(row.("src/components"), "tabindex") == "0" } }
press "ArrowRight"
expect("ArrowRight opens a closed folder") { soon.() { attr(toggle.("src/components"), "aria-expanded") == "true" } }
press "ArrowRight"
expect("and then goes in") { soon.() { attr(row.("src/components/canvas"), "tabindex") == "0" } }
press "ArrowLeft"
expect("ArrowLeft on a closed folder goes to its parent") { soon.() { attr(row.("src/components"), "tabindex") == "0" } }
press "ArrowLeft"
expect("and on an open one closes it") { soon.() { attr(toggle.("src/components"), "aria-expanded") == "false" } }
press "End"
expect("End goes to the last row") { soon.() { attr(row.("tsconfig.json"), "tabindex") == "0" } }

click expand_all
expect("the heading's chevron opens every folder") do
  soon.() { names.().size == 34 } && attr(expand_all, "aria-expanded") == "true" &&
    js("document.getElementById(#{attr(expand_all, "aria-labelledby").to_json}).textContent") == "Collapse all rows"
end
click expand_all
expect("and then closes them all") { soon.() { names.() == %w[.github docs src tests .gitignore LICENSE README.md package.json tsconfig.json] } }

click text: "Code"
expect("Code shows its demo toast") { soon.() { js("document.body.innerText.includes('Demo: clone and download options would open here')") } }
