# frozen_string_literal: true

# The export list carries its own buttons, as the original's actions:
# Skip, Clear and Export, which asks for a second press. A custom button
# only tells the page, :before-action can refuse, and a promise given to
# waitUntil spins Export and holds the others until the receipt shows.
list = "#export-formats"
button = ->(id) { "#{list} [data-action-id=\"#{id}\"]" }
label = ->(id) { text("#{button.call(id)} [data-slot=\"tool-ui-option-list-button-label\"]") }
disabled = ->(id) { js(%(document.querySelector(#{button.call(id).to_json}).disabled)) }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeActions = []
  document.addEventListener("community--tool-ui-option-list:action", (event) => window.probeActions.push(event.detail.id))
JS
actions = -> { js("window.probeActions.join(',')") }

expect("Clear and Export wait for a choice") { disabled.call("cancel") && disabled.call("confirm") }
click "#{list} [data-slot=\"tool-ui-option-list-option\"][data-id=\"csv\"]"
expect("a choice counts on Export") { label.call("confirm") == "Export (1)" && attr(button.call("confirm"), "aria-label") == "Export (1) (⌘↵)" }

click button.call("skip")
expect("Skip only tells the page") { actions.call == "skip" && visible?("#{list} [data-slot=\"tool-ui-option-list-list\"]") }

click button.call("confirm")
expect("a first press of Export asks to confirm") { label.call("confirm") == "Export now?" && !attr(button.call("confirm"), "data-confirming").nil? }
expect("and runs nothing yet") { actions.call == "skip" }
press "Escape"
expect("Escape takes it back") { label.call("confirm") == "Export (1)" && attr(button.call("confirm"), "data-confirming").nil? }
click button.call("confirm")
wait 3.3
expect("so does the timeout") { label.call("confirm") == "Export (1)" }

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeRefuse = (event) => event.preventDefault()
  document.addEventListener("community--tool-ui-option-list:before-action", window.probeRefuse)
JS
click button.call("confirm")
click button.call("confirm")
expect("a refused Export does not run") { actions.call == "skip" && label.call("confirm") == "Export (1)" }
js(%(document.removeEventListener("community--tool-ui-option-list:before-action", window.probeRefuse)))

js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  document.addEventListener("community--tool-ui-option-list:confirm", (event) =>
    event.detail.waitUntil(new Promise((resolve) => { window.probeFinish = resolve })), { once: true })
JS
click button.call("confirm")
click button.call("confirm")
expect("Export runs") { actions.call == "skip,confirm" }
expect("and spins while the page works") { !attr(button.call("confirm"), "data-loading").nil? && attr(button.call("confirm"), "aria-busy") == "true" }
expect("holding Skip and Clear") { disabled.call("skip") && disabled.call("cancel") }
expect("with the list still up") { visible?("#{list} [data-slot=\"tool-ui-option-list-list\"]") }
js("window.probeFinish()")
expect("once the work settles the receipt shows") { visible?("#{list} [data-slot=\"tool-ui-option-list-receipt\"]") }
expect("with the choice in it") { text("#{list} [data-slot=\"tool-ui-option-list-receipt\"]").include?("CSV") }
