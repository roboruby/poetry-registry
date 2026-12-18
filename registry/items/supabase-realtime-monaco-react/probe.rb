# frozen_string_literal: true

# The island alone, with no grant: the original's editor mounts over the
# shell, highlights the Ruby, writes what is typed to its hidden input,
# keeps both through a Turbo morph of the page, and loads nothing of the
# document's libraries.
island = '[data-controller~="poetry--island--island"]'
root = "#{island} > [data-island-root]"
40.times.any? { js("document.querySelector('#{root}')?.dataset.state") == "ready" || (sleep(0.5) && false) }
expect("the editor mounts over the shell") { attr(root, "data-state") == "ready" && count("#{root} .monaco-editor") == 1 }
expect("the shell steps aside") { !visible?("#{island} > [data-slot=\"island-shell\"]") }
expect("the Ruby is highlighted in several colours") do
  20.times.any? { js("new Set(Array.from(document.querySelectorAll('#{root} .view-line span[class^=\"mtk\"]')).map((span) => span.className)).size") >= 3 || (sleep(0.5) && false) }
end

# A new last line, so every end keeps its opener while the words go in.
js("(() => { const editor = monaco.editor.getEditors()[0]; window.probeEditor = editor; const model = editor.getModel(); " \
   "editor.setPosition(model.getPositionAt(model.getValueLength())); editor.focus(); return true })()")
type "puts :greeted"
wait 0.3
expect("typing goes into the editor") { js("window.probeEditor.getValue()").end_with?("end\nputs :greeted") }
expect("and into the hidden input") { value('input[name="snippet[body]"]').end_with?("end\nputs :greeted") }

js(<<~JS)
  (async () => {
    const html = await (await fetch(location.href)).text()
    const next = new DOMParser().parseFromString(html, "text/html").getElementById("demo")
    Turbo.morphElements(document.getElementById("demo"), next)
    return true
  })()
JS
wait 1
expect("a morph keeps the same editor and what was typed") do
  js("monaco.editor.getEditors()[0] === window.probeEditor && window.probeEditor.getValue().endsWith('puts :greeted')")
end
expect("and the hidden input") { value('input[name="snippet[body]"]').end_with?("puts :greeted") }
expect("no document library was fetched") do
  js("performance.getEntriesByType('resource').filter((entry) => /yrby|actioncable|supabase_realtime_monaco_react\\/binding/.test(entry.name)).length").zero?
end

# A Turbo visit replaces the page: the island unmounts, its editor disposed,
# and mounts again on the new page without loading the editor a second time.
js("(() => { window.beforeVisit = window.probeEditor; Turbo.visit(location.href, { action: 'replace' }); return true })()")
40.times.any? { js("document.querySelector('#{root}')?.dataset.state === 'ready' && monaco.editor.getEditors()[0] !== window.beforeVisit") || (sleep(0.5) && false) }
expect("a Turbo visit mounts a fresh editor, the old one disposed, the editor loaded once") do
  js("monaco.editor.getEditors().length") == 1 && js("!window.beforeVisit.getModel()") &&
    js("document.querySelectorAll('script[src*=\"vs/loader.js\"]').length") == 1
end
