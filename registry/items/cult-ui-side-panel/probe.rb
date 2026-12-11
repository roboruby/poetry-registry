# frozen_string_literal: true

# At rest the panel is 260 px wide at 1280 with its content hidden and the
# button reading "open". A click opens it to 97% of its container, the
# button reads "close"; a second click closes it; Enter on the focused
# button toggles it. With motion reduced it lands at once.
panel = "#side-panel-video [data-slot='cult-ui-side-panel-panel']"
root = "#side-panel-video"
button = "[commandfor='side-panel-video']"
body = "#side-panel-video [data-slot='cult-ui-side-panel-body']"
box = ->(selector) { js(%{(() => { const b = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [b.width, b.height]; })()}) }
poll = lambda do |seconds = 4, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
container = -> { js(%{document.querySelector(#{root.to_json}).getBoundingClientRect().width}) }
open_width = -> { (box.call(panel)[0] - container.call * 0.97).abs < 1 }

expect("at rest the panel is 260 px wide") { box.call(panel)[0].round == 260 }
expect("its content is hidden and inert") { !visible?(body) && js(%{document.querySelector(#{body.to_json}).inert}) }
expect("no video is loaded") { count("#side-panel-video iframe") == 0 }
expect("the button reads open, not expanded") { text(button) == "open" && attr(button, "aria-expanded") == "false" }

click button
expect("a click opens it to 97% of its container") { poll.call { open_width.call } }
expect("the content is shown") { poll.call { visible?("#side-panel-video iframe") } }
expect("the root says open") { attr(root, "data-open") == "true" }
expect("the button reads close, expanded, and controls the content") do
  text(button) == "close" && attr(button, "aria-expanded") == "true" && attr(button, "aria-controls").to_s.end_with?("-content")
end
expect("the height followed the content") { poll.call { box.call(panel)[1] > 600 } }
shot("open")

click button
expect("a second click closes it") { poll.call { box.call(panel)[0].round == 260 && box.call(panel)[1] < 120 } }
expect("the button reads open again") { text(button) == "open" && attr(button, "aria-expanded") == "false" }
expect("the content is hidden again") { poll.call { !visible?(body) } }

focus button
press "Enter"
expect("Enter on the button opens it") { poll.call { open_width.call && text(button) == "close" } }
press "Enter"
expect("and Enter again closes it") { poll.call { box.call(panel)[0].round == 260 && text(button) == "open" } }
