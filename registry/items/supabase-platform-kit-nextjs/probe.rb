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
