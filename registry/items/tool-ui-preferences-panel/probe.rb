# frozen_string_literal: true

# The first panel: a change enables Save Changes, and while the page saves
# (a promise passed to the event's waitUntil) Save Changes spins and Cancel
# waits, as the original's buttons do while its onAction runs.
panel = '[data-slot="tool-ui-preferences-panel"]:not([data-receipt])'
save = "#{panel} [data-action-id=\"save\"]"
cancel = "#{panel} [data-action-id=\"cancel\"]"
disabled = ->(selector) { js(%(document.querySelector(#{selector.to_json}).disabled)) }

expect("Save Changes waits for a change") { disabled.call(save) }
click "#{panel} [data-preference-id=\"push\"] [role=\"switch\"]"
expect("a change enables it") { !disabled.call(save) }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeSaves = 0
  document.addEventListener("community--tool-ui-preferences-panel:action", (event) => {
    if (event.detail.id !== "save") return
    window.probeSaves += 1
    event.detail.waitUntil(new Promise((resolve) => { window.probeFinish = resolve }))
  })
JS
click save
expect("Save Changes spins while the page saves") { !attr(save, "data-loading").nil? && attr(save, "aria-busy") == "true" }
expect("and Cancel waits") { disabled.call(cancel) }
click save
expect("a second press saves nothing more") { js("window.probeSaves") == 1 }
js("window.probeFinish()")
expect("once the save settles the spinner goes") { attr(save, "data-loading").nil? && attr(save, "aria-busy").nil? }
expect("and Cancel is back") { !disabled.call(cancel) }
