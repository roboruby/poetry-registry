# frozen_string_literal: true

# The demo's player: a mouse resting on it plays the video and shows the
# controls, leaving pauses it, each control does what its name says,
# keyboard focus shows the controls without playing, a touch toggles
# them and playback, and with restart on leaving returns to the start.
player = '[data-slot="cult-ui-hover-video-player"]'
video = "#{player} video"
controls = '[data-slot="cult-ui-hover-video-player-controls"]'
thumbnail = '[data-slot="cult-ui-hover-video-player-thumbnail"]'
volume = '[role="slider"][aria-label="Volume"]'
media = ->(property) { js("document.querySelector(#{video.to_json}).#{property}") }
opacity = ->(selector) { js("getComputedStyle(document.querySelector(#{selector.to_json})).opacity") }
paused = -> { media.call("paused") }
shown = -> { opacity.call(controls) == "1" }
away = -> { hover text: "Hover video player" }
# Polls a delayed state until it holds or the deadline passes.
within = lambda do |seconds = 6, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.1
  end
  true
end

js(<<~JS)
  (() => {
    window.hoverEvents = [];
    document.addEventListener("community--cult-ui-hover-video-player:hover-start", () => window.hoverEvents.push("start"));
    document.addEventListener("community--cult-ui-hover-video-player:hover-end", () => window.hoverEvents.push("end"));
  })()
JS

expect("at rest the video is paused, the thumbnail shows and the controls are hidden") do
  paused.call && opacity.call(thumbnail) == "1" && !shown.call
end
expect("the demo's player starts muted, its button named Unmute and the volume slider at 0") do
  media.call("muted") && count('button[aria-label="Unmute"]') == 1 && attr(volume, "aria-valuenow") == "0"
end

hover player
expect("a mouse resting on the player plays the video") { within.call { !paused.call } }
expect("and shows the controls") { within.call { shown.call } }
expect("and the thumbnail fades once it plays") { within.call { opacity.call(thumbnail) == "0" } }
expect("hover-start is dispatched") { js("window.hoverEvents.join()") == "start" }
expect("the play button is named Pause video while it plays") { within.call { count('button[aria-label="Pause video"]') == 1 } }

click 'button[aria-label="Pause video"]'
expect("Pause video pauses it") { within.call { paused.call } }
expect("and the button is named Play video again, the thumbnail back") do
  within.call { count('button[aria-label="Play video"]') == 1 && opacity.call(thumbnail) == "1" }
end
click 'button[aria-label="Play video"]'
expect("Play video plays it") { within.call { !paused.call } }

click 'button[aria-label="Unmute"]'
expect("Unmute brings the sound in, the button named Mute and the slider at 100") do
  !media.call("muted") && count('button[aria-label="Mute"]') == 1 && within.call { attr(volume, "aria-valuenow") == "100" }
end
expect("and the video plays on") { !paused.call }

focus volume
press "PageDown"
expect("a step down the volume slider sets the video's volume to 0.9") { within.call { (media.call("volume") - 0.9).abs < 0.001 } }

click 'button[aria-label="Mute"]'
expect("Mute mutes it, the button named Unmute and the slider at 0") do
  media.call("muted") && count('button[aria-label="Unmute"]') == 1 && within.call { attr(volume, "aria-valuenow") == "0" }
end
focus volume
press "PageUp"
expect("raising the volume slider while muted unmutes at that volume") do
  within.call { !media.call("muted") && (media.call("volume") - 0.1).abs < 0.001 && count('button[aria-label="Mute"]') == 1 }
end

click 'button[aria-label="Pause video"]'
click '[data-slot="cult-ui-hover-video-player-progress"] [data-slot="slider-track"]'
expect("a click in the middle of the progress slider seeks to the middle") do
  within.call { (0.4..0.6).cover?(media.call("currentTime") / media.call("duration")) }
end
click 'button[aria-label="Play video"]'
expect("and the progress slider follows the video as it plays") do
  start = attr('[role="slider"][aria-label="Video progress"]', "aria-valuenow").to_f
  within.call { attr('[role="slider"][aria-label="Video progress"]', "aria-valuenow").to_f != start }
end

js("document.activeElement.blur()")
away.call
expect("leaving pauses the video and hides the controls") { within.call { paused.call && !shown.call } }
expect("hover-end is dispatched") { js("window.hoverEvents.join()") == "start,end" }

js(%(void document.querySelector(#{player.to_json}).setAttribute("data-community--cult-ui-hover-video-player-restart-value", "true")))
hover player
expect("with restart, hovering plays it again") { within.call { !paused.call && media.call("currentTime") > 0.3 } }
away.call
expect("and leaving returns it to the start") { within.call { paused.call && media.call("currentTime").zero? } }

js(%(void document.querySelector(#{player.to_json}).scrollIntoView({ block: "center" })))
wait 0.3
js(%((() => { const heading = document.querySelector('[data-slot="cult-ui-gradient-heading"]'); heading.tabIndex = -1; heading.focus(); })()))
press "Tab"
expect("Tab reaches the play button") { active.include?("Play video") }
expect("and keyboard focus shows the controls") { within.call { shown.call } }
expect("without playing the video") { paused.call }
press "Enter"
expect("Enter on the play button plays it") { within.call { !paused.call } }
press "Enter"
expect("and again pauses it") { within.call { paused.call } }

js("document.activeElement.blur()")
expect("with focus gone the controls hide") { within.call { !shown.call } }
touch = %(document.querySelector(#{player.to_json}).dispatchEvent(new PointerEvent("pointerdown", { pointerType: "touch", bubbles: true })))
js(touch)
expect("a touch shows the controls and plays") { within.call { shown.call && !paused.call } }
js(touch)
expect("the next touch hides them and pauses") { within.call { !shown.call && paused.call } }
