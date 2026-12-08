# frozen_string_literal: true

# Refresh fetches the authorized agents in place, as the original's list
# refetches: the page stays, and only the list's frame is swapped.
frame = "#connected-agents"
js(<<~JS.then { |code| "(() => { #{code}; return true })()" })
  window.probeStayed = true
  document.querySelector(#{"#{frame} li".to_json}).dataset.probeOld = "yes"
JS

expect("the list sits in its own frame") { js(%(document.querySelector(#{"#{frame} form".to_json}).closest("turbo-frame")?.id)) == "connected-agents" }
click text: "Refresh"
20.times do
  break if js(%(!document.querySelector(#{"#{frame} [data-probe-old]".to_json})))

  wait 0.25
end
expect("Refresh brings a fresh list") { js(%(!document.querySelector(#{"#{frame} [data-probe-old]".to_json}))) && js(%(document.querySelectorAll(#{"#{frame} li".to_json}).length)) == 3 }
expect("without leaving the page") { js("window.probeStayed === true") }
expect("and the controls are back") { js(%(Array.from(document.querySelectorAll(#{"#{frame} button".to_json})).every((button) => !button.disabled))) }
