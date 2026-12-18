# frozen_string_literal: true

# The demo, with no grant: the editor mounts over the server's text,
# writes what is typed to its hidden input and keeps both through a Turbo
# morph, with no connection opened. Then the pilot host's together page,
# one fresh document open in two browsers: both sync the text Ruby seeded
# once, converge on edits made at the same moment, and a reload rebuilds
# the text from the database, the server's shell included.
root = '[data-slot="supabase-realtime-monaco-nextjs"] [data-island-root]'
ready = lambda do |page_js, state|
  40.times.any? { page_js.call("document.querySelector('#{root}')?.dataset.state") == state || (sleep(0.5) && false) }
end
expect("the local editor mounts") { ready.call(method(:js), "ready") && count("#{root} .monaco-editor") == 1 }
expect("over the server's text, line numbers beside it") do
  js("document.querySelector('[data-slot=\"supabase-realtime-monaco-nextjs-gutter\"]').textContent.split('\\n').length") == 11
end
expect("the SQL is highlighted in several colours") do
  20.times.any? { js("new Set(Array.from(document.querySelectorAll('#{root} .view-line span[class^=\"mtk\"]')).map((span) => span.className)).size") >= 3 || (sleep(0.5) && false) }
end
js("(() => { const editor = monaco.editor.getEditors()[0]; window.probeEditor = editor; editor.setPosition({ lineNumber: 1, column: 1 }); editor.focus(); return true })()")
type "-- Todos"
press "Enter"
wait 0.3
expect("typing writes the hidden input") { value('input[name="snippet"]').start_with?("-- Todos\ncreate table todos (") }
js(<<~JS)
  (async () => {
    const html = await (await fetch(location.href)).text()
    Turbo.morphElements(document.getElementById("demo"), new DOMParser().parseFromString(html, "text/html").getElementById("demo"))
    return true
  })()
JS
wait 1
expect("a morph keeps the editor, its text and the input") do
  js("monaco.editor.getEditors()[0] === window.probeEditor && window.probeEditor.getValue().startsWith('-- Todos')") &&
    value('input[name="snippet"]').start_with?("-- Todos\n")
end
expect("no connection was opened") { js("performance.getEntriesByType('resource').some((entry) => /yrby|actioncable|cable/.test(entry.name))") == false }

# Two browsers on one document.
origin = js("location.origin")
key = "probe-#{Process.clock_gettime(Process::CLOCK_REALTIME, :millisecond)}"
url = ->(user) { "#{origin}/items/supabase-realtime-monaco-nextjs/together?document=#{key}&user=#{user}" }
other_browser = Pilot.browser
other, other_problems = Pilot.page(other_browser)
Pilot.visit(@page, url.call("Ada"))
expect("the first browser syncs the document") { ready.call(method(:js), "synced") }
Pilot.visit(other, url.call("Grace"))
expect("and so does the second") { ready.call(->(code) { other.evaluate(code) }, "synced") }
text = "monaco.editor.getEditors()[0].getValue()"
seeded = "select id, title\nfrom todos\nwhere done;\n"
expect("both hold the text Ruby seeded, once") { js(text) == seeded && other.evaluate(text) == seeded }

# The same moment in both: each inserts at the start of line 2.
at = (Process.clock_gettime(Process::CLOCK_REALTIME, :millisecond) + 400).to_s
edit = lambda do |words|
  "(() => { const editor = monaco.editor.getEditors()[0]; setTimeout(() => editor.executeEdits('probe', " \
    "[{ range: new monaco.Range(2, 1, 2, 1), text: #{words.to_json} }]), #{at} - Date.now()); return true })()"
end
js(edit.call("-- Ada\n"))
other.evaluate(edit.call("-- Grace\n"))
wait 1.5
expect("concurrent edits converge in both browsers") do
  mine = js(text)
  theirs = other.evaluate(text)
  mine == theirs && mine.include?("-- Ada\n") && mine.include?("-- Grace\n") && mine.scan("select id, title").size == 1
end

# Typing, as a person does, in one and then the other.
js("(() => { const editor = monaco.editor.getEditors()[0]; editor.setPosition({ lineNumber: 1, column: 1 }); editor.focus(); return true })()")
type "-- one "
other.evaluate("(() => { const editor = monaco.editor.getEditors()[0]; const model = editor.getModel(); " \
               "editor.setPosition(model.getPositionAt(model.getValueLength())); editor.focus(); return true })()")
other.keyboard.type("-- two")
wait 1.2
converged = js(text)
expect("typed text reaches the other browser") { converged == other.evaluate(text) && converged.start_with?("-- one ") && converged.end_with?("-- two") }
expect("each browser draws the other's caret") do
  js("document.querySelectorAll('#{root} .yRemoteSelectionHead').length") >= 1 &&
    other.evaluate("document.querySelectorAll('#{root} .yRemoteSelectionHead').length") >= 1
end

# A reload rebuilds the document from the database.
Pilot.visit(@page, url.call("Ada"))
shell = js("document.querySelector('[data-slot=\"supabase-realtime-monaco-nextjs-code\"]').textContent")
expect("the server renders the saved text as the shell") { shell == converged }
expect("and the editor syncs it back") { ready.call(method(:js), "synced") && js(text) == converged }
expect("the second browser logged no problem") { other_problems.empty? }
note("the second browser's problems", other_problems) if other_problems.any?
other.close
