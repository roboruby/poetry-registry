# frozen_string_literal: true

# The video is playing or paused with the button naming the other: motion
# is reduced here, so it starts paused and reads Play; Play plays it and
# the button reads Pause (named Pause video); Pause pauses it again. The
# machine may be loaded: every state is waited for with a deadline.
settle = lambda do |limit = 8, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + limit
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.05
  end
  true
end
paused = -> { js(%(document.querySelector("[data-slot='cult-ui-bg-media'] video").paused)) }
button = "[data-slot='cult-ui-bg-media-toggle']"
label = -> { [ text(button), attr(button, "aria-label") ] }

expect("under reduced motion the video starts paused and the button reads Play") do
  settle.call { paused.call == true && label.call == [ "Play", "Play video" ] }
end
click button
expect("Play plays the video and the button reads Pause, named Pause video") do
  settle.call { paused.call == false && label.call == [ "Pause", "Pause video" ] }
end
click button
expect("Pause pauses the video and the button reads Play again") do
  settle.call { paused.call == true && label.call == [ "Play", "Play video" ] }
end
focus button
press "Enter"
expect("Enter on the focused button plays it") { settle.call { paused.call == false && text(button) == "Pause" } }
