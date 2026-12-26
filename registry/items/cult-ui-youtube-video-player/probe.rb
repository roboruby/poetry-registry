# frozen_string_literal: true

# The demo's players: Play swaps the thumbnail for YouTube's player;
# Maximize lifts the card to the middle of the window over the backdrop
# and focuses Minimize; Escape, the backdrop and Minimize bring it home
# and focus Maximize; a playing player keeps its one iframe, unreloaded,
# through both moves; the corner button hides while the video plays and
# shows on hover; the maximized card wears its own classes; and the three
# address forms play the same video.
player = '[data-slot="cult-ui-youtube-video-player"]'
card = '[data-slot="cult-ui-youtube-video-player-card"]'
backdrop = '[data-slot="cult-ui-youtube-video-player-backdrop"]'
frame = '[data-slot="cult-ui-youtube-video-player-frame"]'
# Answers what +code+ says of the nth player, given as `root`.
of = ->(index, code) { js("((root) => #{code})(document.querySelectorAll(#{player.to_json})[#{index}])") }
lifted = ->(index) { of.(index, "root.querySelector(#{card.to_json}).matches(':popover-open')") }
covered = ->(index) { of.(index, "root.querySelector(#{backdrop.to_json}).matches(':popover-open')") }
box = ->(index) { of.(index, "((b) => [b.left, b.top, b.width, b.height])(root.querySelector(#{card.to_json}).getBoundingClientRect())") }
frames = ->(index) { of.(index, "Array.from(root.querySelectorAll(#{frame.to_json})).map((f) => f.src)") }
named = -> { js("document.activeElement && document.activeElement.getAttribute('aria-label')") }
corner = ->(index) { of.(index, "getComputedStyle(root.querySelector('[data-slot=\"cult-ui-youtube-video-player-controls\"]')).opacity") }
# The card in the middle of the window, 90% of its width and at most 1200 px wide.
centred = lambda do |index|
  left, top, width, height = box.(index)
  window_width, window_height = js("[document.documentElement.clientWidth, window.innerHeight]")
  wanted = [ window_width * 0.9, 1200 ].min
  (width - wanted).abs < 1.5 && ((left + width / 2) - window_width / 2.0).abs < 1.5 && ((top + height / 2) - window_height / 2.0).abs < 1.5
end
# Polls a delayed state until it holds or the deadline passes.
within = lambda do |seconds = 6, &check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  until check.call
    return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

    sleep 0.1
  end
  true
end

expect("14 players rest in the page with no player loaded") do
  count(player) == 14 && js("document.querySelectorAll(#{"#{player} template".to_json}).length") == 14 &&
    js("document.querySelectorAll('iframe').length").zero? &&
    (0...14).none? { lifted.(_1) }
end
expect("the custom thumbnail shows in place of YouTube's") do
  attr("#{player} img", "src").start_with?("https://images.unsplash.com/photo-1611162617474")
end
expect("the grid's first player shows YouTube's thumbnail") do
  of.(2, "root.querySelector('img').src") == "https://i.ytimg.com/vi/9bZkp7q19f0/hqdefault.jpg"
end
expect("the three address forms play the same video and show its thumbnail") do
  (11..13).all? do |index|
    of.(index, "root.querySelector('template').content.querySelector('iframe').src").start_with?("https://www.youtube.com/embed/dQw4w9WgXcQ?") &&
      of.(index, "root.querySelector('img').src") == "https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg"
  end
end

click "#{player} button[aria-label='Play video']"
expect("Play puts YouTube's player in place of the thumbnail, with the original's options") do
  within.call do
    frames.(0) == [ "https://www.youtube.com/embed/jNQXAC9IVRw?autoplay=1&rel=0&modestbranding=1&iv_load_policy=3&showinfo=0&controls=1" ] &&
      of.(0, "root.querySelector('img').checkVisibility()") == false
  end
end
expect("and focus moves into the player") { js("document.activeElement.tagName") == "IFRAME" }
js(%{(() => { const f = document.querySelector(#{frame.to_json}); f.dataset.probe = "one"; window.frameLoads = 0; f.addEventListener("load", () => window.frameLoads++); })()})

hover text: "YouTube Video Player Examples"
expect("while it plays the corner button hides with the pointer away") { within.call { corner.(0) == "0" } }
hover "#{player} #{frame}"
expect("and shows with the pointer over the player") { within.call { corner.(0) == "1" } }

space = of.(0, "root.getBoundingClientRect().height")
click "#{player} button[aria-label='Maximize video']"
expect("Maximize lifts the card to the middle of the window") { within.call { lifted.(0) && centred.(0) } }
expect("over the backdrop") { within.call { covered.(0) && of.(0, "getComputedStyle(root.querySelector(#{backdrop.to_json})).opacity") == "1" } }
expect("and focuses Minimize") { within.call { named.() == "Minimize video" } }
expect("the page keeps the card's space") { space > 100 && (of.(0, "root.getBoundingClientRect().height") - space).abs < 0.5 }
expect("the playing player is still the one iframe, its address the same") do
  frames.(0).size == 1 && count(frame) == 1 && of.(0, "root.querySelector(#{frame.to_json}).dataset.probe") == "one" &&
    frames.(0).first.include?("/embed/jNQXAC9IVRw?autoplay=1")
end
wait 1
expect("and it did not load again") { js("window.frameLoads").zero? }

press "Escape"
expect("Escape brings the card home") { within.call { !lifted.(0) && !covered.(0) } }
expect("and focuses Maximize") { within.call { named.() == "Maximize video" } }
expect("the player plays on in the page, not loaded again") do
  wait 0.5
  count(frame) == 1 && of.(0, "root.querySelector(#{frame.to_json}).dataset.probe") == "one" && js("window.frameLoads").zero?
end

press "Enter"
expect("Enter on Maximize lifts it again") { within.call { lifted.(0) && named.() == "Minimize video" } }
@page.mouse.click(x: 12, y: 12)
expect("a click on the backdrop brings it home") { within.call { !lifted.(0) && !covered.(0) } }
expect("and focuses Maximize") { within.call { named.() == "Maximize video" } }
expect("the player is still the one it was") { count(frame) == 1 && js("window.frameLoads").zero? }

styled = "document.querySelectorAll(#{player.to_json})[1]"
border = ->(property) { js("getComputedStyle(#{styled}.querySelector(#{card.to_json})).#{property}") }
corner_of = ->(index) { js("getComputedStyle(document.querySelectorAll(#{card.to_json})[#{index}]).borderTopLeftRadius").to_f }
plain_corner = corner_of.(0)
expect("the styled card wears its classes in the page: a 2 px border, corners rounder than a plain card's") do
  border.("borderTopWidth") == "2px" && corner_of.(1) > plain_corner
end
js("void #{styled}.scrollIntoView({ block: 'center' })")
wait 0.3
focus "#{player} button[aria-label='Maximize video']", nth: 1
press "Enter"
expect("maximized, it wears the maximized card's: a 1 px border, corners tighter than in the page") do
  within.call { lifted.(1) && border.("borderTopWidth") == "1px" && corner_of.(1) < plain_corner }
end
expect("and its title keeps its own colour") do
  js("getComputedStyle(#{styled}.querySelector('h3')).color") == js("getComputedStyle(#{styled}.querySelector('button[aria-label=\"Minimize video\"]')).color")
end
click "#{player} button[aria-label='Minimize video']"
expect("Minimize brings it home in its own classes, focused on Maximize") do
  within.call { !lifted.(1) && border.("borderTopWidth") == "2px" && named.() == "Maximize video" }
end

click "#{player}:has(img[src*='dQw4w9WgXcQ']) button[aria-label='Play video']", nth: 2
expect("the short address plays the video by its id") do
  within.call { frames.(13) == [ "https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1&rel=0&modestbranding=1&iv_load_policy=3&showinfo=0&controls=1" ] }
end
