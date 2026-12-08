# frozen_string_literal: true

# The Logs panel's type picker is the original's combobox: a search box over
# the twelve log types, each with what it logs. A query that matches nothing
# says so, a query keeps the types it names, and a choice shows its label
# alone on the trigger, sets the type the Logs form sends, and closes.
picker = "#supabase-manager-inline-log-type"
options = "#{picker}-list [data-slot=\"combobox-item\"]"
shown = -> { js(%(Array.from(document.querySelectorAll('#{options}')).filter((option) => !option.hidden).map((option) => option.dataset.value))) }

click "#supabase-manager-inline-nav-trigger-logs"
expect("the picker shows the first type") { text(picker) == "Function Edge Logs" && value("#{picker}-native") == "function_edge_logs" }
click picker
expect("it opens on its search box") { active.start_with?("input combobox-input") && attr("#{picker}-input", "placeholder") == "Search log types..." }
expect("over twelve types, each with what it logs") do
  count(options) == 12 && text(options) == "Function Edge Logs Edge function execution logs with request and response metadata"
end
type "zzz"
wait 0.3
expect("a query that matches nothing says so") { count(options).zero? && text("#{picker}-empty") == "No log type found." }
3.times { press "Backspace" }
type "postgre"
wait 0.3
expect("postgre keeps the three PostgreSQL and PostgREST types") { shown.call == %w[postgres_logs postgrest_logs pg_upgrade_logs] }
click text: "PostgREST Logs"
expect("the choice shows its label alone and closes the picker") { text(picker) == "PostgREST Logs" && attr(picker, "aria-expanded") == "false" }
expect("and is the type the form sends") { value("#{picker}-native") == "postgrest_logs" }

# The secrets form is the original's field array: Add Secret appends a row,
# a row's minus removes it, and the last row stays.
rows_box = '[data-community--supabase-platform-kit-nextjs-target="rows"]:has([id^="supabase-manager-inline-secret-"])'
secret_rows = "#{rows_box} > [data-community--supabase-platform-kit-nextjs-target=\"row\"]"
remove = ->(index) { "#{secret_rows}:nth-child(#{index}) [data-community--supabase-platform-kit-nextjs-target=\"remove\"]" }
hidden_label = ->(index) { js(%(getComputedStyle(document.querySelector(#{"#{secret_rows}:nth-child(#{index}) label".to_json})).position)) == "absolute" }
click "#supabase-manager-inline-nav-trigger-secrets"
expect("the secrets form opens on one row, its minus off") { count(secret_rows) == 1 && js(%(document.querySelector(#{remove.call(1).to_json}).disabled)) }
click text: "Add Secret"
expect("Add Secret appends a row and puts the caret in its name") { count(secret_rows) == 2 && active.start_with?("input") }
expect("labelled for a screen reader, the labels seen on the first row alone") { !hidden_label.call(1) && hidden_label.call(2) }
type "OPENAI_API_KEY"
expect("each row posts as one secret") { js(%(new FormData(document.querySelector(#{rows_box.to_json}).closest("form")).getAll("secrets[][name]").join(","))) == ",OPENAI_API_KEY" }
click remove.call(1)
expect("a minus removes its row") { count(secret_rows) == 1 && value("#{secret_rows} input") == "OPENAI_API_KEY" }
expect("the row left shows the labels and keeps its minus off") { !hidden_label.call(1) && js(%(document.querySelector(#{remove.call(1).to_json}).disabled)) }
