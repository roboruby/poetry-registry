# frozen_string_literal: true

# The console at rest groups the seven incidents by status (three
# investigating, two mitigated, two resolved), counts them in the search's
# "7 results" and the header's "3 investigating", and shows INC-2417 in
# the 380px inspector, its row marked. The status filter keeps one
# group; the search's filters narrow the rows and the count (Title
# contains, Severity is), and one that matches nothing shows the empty
# state. A row moves the mark and the inspector. Mark mitigated moves an
# incident's row to Mitigated: the counts, the tokens, the button's words
# and the header follow, and the inspector stays on an incident the
# filter no longer shows. Escalate and Declare incident stamp their
# toasts, one of each at a time. On a block 1024px wide or less the
# inspector, its handle and the rows' tokens are gone and no row is
# marked; a row opens its incident in the bottom sheet, named by its
# title, and Escape closes it with focus back on the row. Widening the
# block closes the sheet.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds while the block keeps holding for about a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end

block = "[data-slot='astryx-template-incident-console']"
data = "data-astryx-template-incident-console"
target = ->(name) { "#{block} [data-community--astryx-template-incident-console-target='#{name}']" }
search = "#incident-console-search"
panel = "#incident-console-inspector"
handle = "#incident-console-inspector-handle"
sheet = "#{block} .astryx-template-incident-console-sheet > dialog"
result_count = "#{block} [data-slot='astryx-component-power-search-count']"
status = ->(value) { "#{block} [#{data}-filter='status'] [data-value='#{value}']" }
row_action = ->(id) { "#{block} [#{data}-row='#{id}']:not([hidden]) [data-slot='astryx-component-item-action']" }
shown_inspector = "#{block} [#{data}-inspector]:not([hidden])"

# The ids of the rows shown, group by group.
rows = lambda do
  js(<<~JS)
    Object.fromEntries(Array.from(document.querySelectorAll(#{"#{block} [#{data}-group]".to_json})).filter((group) => !group.hidden)
      .map((group) => [group.getAttribute(#{"#{data}-group".to_json}),
                       Array.from(group.querySelectorAll(#{"[#{data}-row]".to_json})).filter((row) => !row.hidden).map((row) => row.getAttribute(#{"#{data}-row".to_json}))]))
  JS
end
# Each shown group's count, as its band writes it.
counts = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-group]:not([hidden]) [#{data}-count]".to_json})).map((count) => count.textContent.trim())")
end
# The rows marked chosen, with the button that says so.
marked = lambda do
  js("Array.from(document.querySelectorAll(#{"#{block} [#{data}-row][data-selected]".to_json})).filter((row) => !row.hidden)" \
     ".filter((row) => row.querySelector('[data-slot=\"astryx-component-item-action\"]').getAttribute('aria-current') === 'true')" \
     ".map((row) => row.getAttribute(#{"#{data}-row".to_json}))")
end
# The shown inspector's incident, title, status token and next-step words.
inspector = lambda do
  js(<<~JS)
    (() => {
      const shown = Array.from(document.querySelectorAll(#{"#{block} [#{data}-inspector]".to_json})).filter((each) => !each.hidden)
      if (shown.length !== 1) return { count: shown.length }
      const element = shown[0]
      const words = (selector) => Array.from(element.querySelectorAll(selector)).filter((each) => each.getClientRects().length > 0)
        .map((each) => each.textContent.trim()).join("|")
      return { id: element.getAttribute(#{"#{data}-inspector".to_json}), title: element.querySelector("h2").textContent.trim(),
               token: words('[data-slot="astryx-component-token"]'), next: words('[#{data}-incident] [#{data}-when-status]'),
               visible: element.getClientRects().length > 0 }
    })()
  JS
end
# The token words of a row's shown copy.
row_token = ->(id) { js("document.querySelector(#{"#{block} [#{data}-row='#{id}']:not([hidden]) [data-slot='astryx-component-token']".to_json})?.textContent.trim()") }
toasts = -> { js("Array.from(document.querySelectorAll('#poetry-toaster [data-slot=\"toast\"]')).map((toast) => toast.innerText.trim())") }
said = -> { js(%(document.querySelector('[data-poetry-announce-region="polite"]')?.textContent ?? "")) }
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width").to_f }
# Brings an element to the middle of the window before a key reaches it.
reach = lambda do |selector|
  js("void document.querySelector(#{selector.to_json}).scrollIntoView({ block: 'center' })")
  sleep 0.2
end
query = lambda do |words|
  reach.(search)
  focus(search)
  type(words)
  soon.call { js(%(document.querySelector(#{"#{search}-menu [data-highlighted] [data-slot='astryx-component-power-search-item-label']".to_json})?.textContent)) == words.sub(/(\S+)\z/, '"\1"') }
  press("Enter")
end
frame = ->(css) { js("void (document.querySelector(#{block.to_json}).parentElement.style.width = #{css.to_json})") }
open_sheet = -> { js("document.querySelector(#{sheet.to_json})?.matches(':modal') === true") }
everything = { "investigating" => %w[INC-2417 INC-2416 INC-2415], "mitigated" => %w[INC-2414 INC-2413], "resolved" => %w[INC-2412 INC-2411] }

# --- at rest -------------------------------------------------------------------

expect("the header reads Incidents and 3 investigating") { text("#{block} h1") == "Incidents" && text(target.("open")) == "3 investigating" }
expect("the rows stand in their three groups, counted 3, 2 and 2") { rows.call == everything && counts.call == %w[3 2 2] }
expect("the search counts 7 results") { text(result_count) == "7 results" }
expect("INC-2417's row is marked and the inspector shows it") do
  marked.call == %w[INC-2417] && inspector.call == { "id" => "INC-2417", "title" => "Checkout API elevated 5xx rate", "token" => "Investigating",
                                                     "next" => "Mark mitigated", "visible" => true }
end
expect("the inspector opens 380px wide beside its handle") { soon.call { (width.(panel) - 380).abs < 0.6 && visible?(handle) } }
expect("a SEV1 under investigation pulses, a mitigated one does not") do
  attr("#{block} [#{data}-row='INC-2417'][#{data}-status='investigating'] [data-slot='astryx-component-status-dot']", "data-pulsing") == "" &&
    attr("#{block} [#{data}-row='INC-2414'][#{data}-status='mitigated'] [data-slot='astryx-component-status-dot']", "data-pulsing").nil?
end
expect("each row's token names its group's status") { row_token.("INC-2416") == "Investigating" && row_token.("INC-2411") == "Resolved" }

# --- the status filter -----------------------------------------------------------

click(status.("mitigated"))
expect("Mitigated keeps the Mitigated group alone, 2 results") do
  soon.call { rows.call == { "mitigated" => %w[INC-2414 INC-2413] } && counts.call == %w[2] && text(result_count) == "2 results" }
end
expect("the new count is said") { soon.call { said.call == "2 results" } }
expect("the header still counts every incident") { text(target.("open")) == "3 investigating" }
click(status.("resolved"))
expect("Resolved keeps the Resolved group alone") { soon.call { rows.call == { "resolved" => %w[INC-2412 INC-2411] } } }
click(status.("all"))
expect("All brings every group back") { soon.call { rows.call == everything && text(result_count) == "7 results" } }

# --- the search ------------------------------------------------------------------

query.("Title contains checkout")
expect("Title contains checkout leaves INC-2417, 1 result") do
  soon.call { rows.call == { "investigating" => %w[INC-2417] } && counts.call == %w[1] && text(result_count) == "1 result" }
end
query.("Title contains zzz")
expect("a filter that matches nothing shows the empty state and 0 results") do
  soon.call { rows.call.empty? && visible?(target.("empty")) && text(target.("empty")).include?("No matching incidents") && text(result_count) == "0 results" }
end
click("#{block} [data-slot='astryx-component-power-search-clear']")
expect("Clear all brings every row back and hides the empty state") { soon.call { rows.call == everything && !visible?(target.("empty")) } }
query.("Severity is SEV1")
expect("Severity is SEV1 leaves the two SEV1 incidents") do
  soon.call { rows.call == { "investigating" => %w[INC-2417], "mitigated" => %w[INC-2414] } && text(result_count) == "2 results" }
end
click(status.("resolved"))
expect("with the Resolved filter beside it, nothing is left") { soon.call { rows.call.empty? && visible?(target.("empty")) } }
click(status.("all"))
click("#{block} [data-slot='astryx-component-power-search-clear']")
expect("All and Clear all bring every row back") { soon.call { rows.call == everything && text(result_count) == "7 results" } }

# --- choosing and advancing --------------------------------------------------------

click(row_action.("INC-2413"))
expect("a row moves the mark and the inspector") do
  soon.call do
    marked.call == %w[INC-2413] &&
      inspector.call == { "id" => "INC-2413", "title" => "CDN cache hit ratio degraded in eu-west", "token" => "Mitigated", "next" => "Resolve", "visible" => true }
  end
end
expect("the inspector lists its commander and its timeline") { text(shown_inspector).include?("Tom Okafor") && text(shown_inspector).include?("Rolled back cache-key config change") }
click(row_action.("INC-2416"))
soon.call { inspector.call["id"] == "INC-2416" }
click("#{shown_inspector} [#{data}-incident]")
expect("Mark mitigated moves INC-2416 to Mitigated, the counts following") do
  soon.call do
    rows.call == { "investigating" => %w[INC-2417 INC-2415], "mitigated" => %w[INC-2416 INC-2414 INC-2413], "resolved" => %w[INC-2412 INC-2411] } &&
      counts.call == %w[2 3 2]
  end
end
expect("the header says 2 investigating") { text(target.("open")) == "2 investigating" }
expect("the row's token, the inspector's token and the button's words follow") do
  row_token.("INC-2416") == "Mitigated" && inspector.call.slice("id", "token", "next") == { "id" => "INC-2416", "token" => "Mitigated", "next" => "Resolve" }
end
expect("the moved row stays marked, and the button keeps focus") { marked.call == %w[INC-2416] && active.include?("Resolve") }
click(status.("investigating"))
click(row_action.("INC-2415"))
soon.call { inspector.call["id"] == "INC-2415" }
click("#{shown_inspector} [#{data}-incident]")
expect("an incident the filter no longer shows leaves the rows and keeps the inspector") do
  soon.call do
    rows.call == { "investigating" => %w[INC-2417] } && text(result_count) == "1 result" &&
      inspector.call.slice("id", "token", "next") == { "id" => "INC-2415", "token" => "Mitigated", "next" => "Resolve" }
  end
end
click(status.("all"))
soon.call { rows.call.values.flatten.size == 7 }

# --- the toasts --------------------------------------------------------------------

click("#{shown_inspector} [#{data}-toast]")
expect("Escalate stamps its toast") { soon.call { toasts.call.include?("Demo: escalating INC-2415 to the next on-call tier would start here") } }
click("#{shown_inspector} [#{data}-toast]")
expect("a second press replaces the first") { soon.call { toasts.call.count { _1.include?("escalating INC-2415") } == 1 } }
click(text: "Declare incident")
expect("Declare incident stamps its toast") { soon.call { toasts.call.include?("Demo: declaring an incident would open here") } }

# --- a narrow block ----------------------------------------------------------------

frame.("700px")
expect("at 700px the inspector, its handle and the rows' tokens are gone") do
  soon.call { !visible?(panel) && !visible?(handle) && count("#{block} .astryx-template-incident-console-row-token").zero? }
end
expect("and no row is marked while the sheet is shut") { soon.call { marked.call.empty? } }
click(row_action.("INC-2413"))
expect("a row opens its incident in the bottom sheet") do
  soon.call { open_sheet.call && inspector.call.slice("id", "visible") == { "id" => "INC-2413", "visible" => true } }
end
expect("the sheet is named by the incident's title and holds the inspector") do
  js("(() => { const dialog = document.querySelector(#{sheet.to_json}); const name = document.getElementById(dialog.getAttribute('aria-labelledby'));" \
     " return [name.textContent.trim(), dialog.contains(document.querySelector(#{shown_inspector.to_json}))] })()") ==
    [ "CDN cache hit ratio degraded in eu-west", true ]
end
expect("focus is on the incident's title, and its row is marked behind the sheet") { active.include?("CDN cache hit ratio") && marked.call == %w[INC-2413] }
click("#{shown_inspector} [#{data}-incident]")
expect("Resolve in the sheet moves the incident to Resolved") do
  soon.call { rows.call["resolved"] == %w[INC-2413 INC-2412 INC-2411] && inspector.call["next"] == "Reopen" }
end
press("Escape")
expect("Escape closes the sheet and the inspector goes back to its panel") do
  soon.call { !open_sheet.call && js("document.querySelector(#{target.("home").to_json}).contains(document.querySelector(#{target.("inspectors").to_json}))") }
end
expect("focus is back on the incident's row, in its new group, and no row is marked") do
  soon.call { js("document.activeElement === document.querySelector(#{row_action.("INC-2413").to_json})") && marked.call.empty? }
end
click(row_action.("INC-2417"))
soon.call { open_sheet.call }
frame.("")
expect("widening the block closes the sheet and the inspector is back beside the rows") do
  soon.call { !open_sheet.call && visible?(panel) && inspector.call.slice("id", "visible") == { "id" => "INC-2417", "visible" => true } }
end
expect("and the chosen row is marked again") { soon.call { marked.call == %w[INC-2417] } }
expect("the sheet stays shut") { stays.call { !open_sheet.call } }
