# frozen_string_literal: true

# Until the first draw the skeleton stands in for the diagram and the
# source stays out of sight, so the first paint is never the raw source;
# the source shows once the diagram cannot be drawn. A URL library is
# preloaded with the page.
root = '[data-slot="assistant-ui-elements-mermaid-diagram"]'
shown = lambda do |part|
  js(%(getComputedStyle(document.querySelector('#{root} > [data-slot="assistant-ui-elements-mermaid-diagram-#{part}"]')).display !== "none"))
end
state = -> { js(%(document.querySelector('#{root}').dataset.state)) }

expect("the library is preloaded as a module") do
  js(%((() => { const link = document.querySelector('#{root} link[rel="modulepreload"]'); return !!link && link.getAttribute("href") === document.querySelector('#{root}').getAttribute("data-community--assistant-ui-elements-mermaid-diagram-library-value") })()))
end
20.times { break if state.call == "rendered"; wait 0.5 }
expect("the first diagram is drawn") { state.call == "rendered" && shown.call("diagram") && !shown.call("skeleton") && !shown.call("fallback") }

# The server's markup, as the first paint has it: pending, the diagram
# hidden and the source not.
js(<<~JS)
  (() => {
    const element = document.querySelector('#{root}')
    element.dataset.state = "pending"
    element.querySelector('[data-slot="assistant-ui-elements-mermaid-diagram-diagram"]').hidden = true
    element.querySelector('[data-slot="assistant-ui-elements-mermaid-diagram-fallback"]').hidden = false
  })()
JS
expect("while it waits on the library the skeleton shows") { shown.call("skeleton") }
expect("and the source does not") { !shown.call("fallback") }

js(%(void document.querySelector('#{root}').setAttribute("data-community--assistant-ui-elements-mermaid-diagram-code-value", "flowchart TD\\n  A[Start] -->")))
wait 0.5
expect("a diagram that cannot be drawn shows its source") { state.call == "error" && shown.call("fallback") && !shown.call("skeleton") }
