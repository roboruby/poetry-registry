# frozen_string_literal: true

# The Database panel's SQL editor is the original's editor, mounted over
# the query as an island: Query your database brings it into view, the
# editor highlights the SQL in the original's dark theme, writes what is
# typed to the hidden input Run Query posts, and keeps both through a
# Turbo morph of the page.
query = "#supabase-manager-inline-query"
editor_root = "#{query} [data-island-root]"
inline_editor = "monaco.editor.getEditors().find((editor) => editor.getContainerDomNode().closest('#{query}'))"
40.times.any? { js("document.querySelector('#{editor_root}')?.dataset.state") == "ready" || (sleep(0.5) && false) }
expect("the SQL editor mounts over the query") { js("document.querySelector('#{editor_root}')?.dataset.state") == "ready" && count("#{editor_root} .monaco-editor") == 1 }
expect("in the original's dark theme, the SQL highlighted") do
  js("document.querySelector('#{editor_root} .monaco-editor').classList.contains('vs-dark')") &&
    20.times.any? { js("new Set(Array.from(document.querySelectorAll('#{editor_root} .view-line span[class^=\"mtk\"]')).map((span) => span.className)).size") >= 3 || (sleep(0.5) && false) }
end
click "[href=\"#supabase-manager-inline-query\"]"
wait 0.5
expect("Query your database brings it into view") { js("((box) => box.top >= 0 && box.bottom <= innerHeight)(document.querySelector('#{query}').getBoundingClientRect())") }
js("(() => { const editor = #{inline_editor}; window.probeSql = editor; const model = editor.getModel(); " \
   "editor.setPosition(model.getPositionAt(model.getValueLength() - 1)); editor.focus(); return true })()")
type " OFFSET 20"
wait 0.3
expect("typing writes the hidden input Run Query posts") do
  js(%(new FormData(document.querySelector('#{query}')).get("sql"))) == %(SELECT * FROM public."profiles" LIMIT 100 OFFSET 20;)
end
js(<<~JS)
  (async () => {
    const html = await (await fetch(location.href)).text()
    Turbo.morphElements(document.getElementById("demo"), new DOMParser().parseFromString(html, "text/html").getElementById("demo"))
    return true
  })()
JS
wait 1
expect("a morph keeps the editor, the query and the input") do
  js("#{inline_editor} === window.probeSql && window.probeSql.getValue().includes('OFFSET 20')") &&
    js(%(new FormData(document.querySelector('#{query}')).get("sql"))).include?("OFFSET 20")
end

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
