# frozen_string_literal: true

# The band is held by what the browser computes: the eight names once in the
# readable copy, each star filled with its colour (not none, not the text's)
# under a 2px ink outline, the ink rule at the foot, and a loop of 35 seconds
# that the pause control holds. Under reduced motion the loop stands still,
# so the loop's checks read the preference first. Delayed states are polled.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
computed = lambda do |selector, *properties|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{selector.to_json}));
      return #{properties.to_json}.map((property) => style.getPropertyValue(property));
    })()
  JS
end

section = ".neobrutalism-saas-logos"
track = "#{section} [data-slot=\"marquee-track\"]"
first_star_path = "#{section} [data-slot=\"marquee-track\"]:first-child svg path"
pause = "#{section} [data-slot=\"marquee-pause\"]"
root = "#{section} [data-slot=\"marquee\"]"
names = %w[Acme Globex Initech Umbrella Hooli Soylent Cyberdyne] + [ "Pied Piper" ]

expect("the readable copy holds the eight names once, in order") do
  texts = js(%(Array.from(document.querySelectorAll('#{track}:first-child [data-slot="neobrutalism-saas-logos-item"]')).map((item) => item.textContent.trim())))
  texts == names
end
expect("the copies after the first are aria-hidden and inert") do
  js(%(Array.from(document.querySelectorAll('#{track}')).slice(1).every((element) => element.getAttribute("aria-hidden") === "true" && element.inert)))
end
expect("a name is 30px bold with 32px beside it, and its star 36px") do
  item = '[data-slot="neobrutalism-saas-logos-item"]'
  font = computed.call("#{track}:first-child #{item}", "font-size", "font-weight", "margin-left", "margin-right", "column-gap")
  size = js(%(JSON.stringify((() => { const box = document.querySelector('#{track}:first-child #{item} svg').getBoundingClientRect(); return [box.width, box.height]; })())))
  font == %w[30px 700 32px 32px 24px] && JSON.parse(size) == [ 36, 36 ]
end
expect("the band is the card's surface with a 4px ink rule at its foot and 32px above and below") do
  band = computed.call(section, "background-color", "border-bottom-width", "border-bottom-color", "padding-top", "padding-bottom", "color")
  card = js(%((() => { const probe = document.createElement("div"); probe.style.backgroundColor = "var(--card)"; document.querySelector("#{section}").append(probe); const answer = getComputedStyle(probe).backgroundColor; probe.remove(); return answer; })()))
  band[0] == card && band[1] == "4px" && band[2] == band[5] && band[3] == "32px" && band[4] == "32px"
end
expect("the first star's path is filled with its chart colour, neither none nor the text colour, outlined 2px in the ink") do
  fill, stroke, width = computed.call(first_star_path, "fill", "stroke", "stroke-width")
  star_text = computed.call("#{track}:first-child svg", "color").first
  ink = computed.call(section, "color").first
  fill != "none" && fill == star_text && fill != ink && stroke == ink && width == "2px"
end
expect("the eight stars carry four different fills") do
  fills = js(%(Array.from(document.querySelectorAll('#{track}:first-child svg path')).map((path) => getComputedStyle(path).fill)))
  fills.size == 8 && fills.uniq.size == 4 && fills.none? { _1 == "none" }
end

reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
if reduced
  expect("under reduced motion the loop stands still") do
    computed.call(track, "animation-name").first == "none"
  end
else
  expect("the loop animates, 35 seconds a loop, travelling left") do
    poll.call do
      name, duration, state = computed.call(track, "animation-name", "animation-duration", "animation-play-state")
      name != "none" && duration == "35s" && state == "running" && attr(root, "data-direction") == "left"
    end
  end
  expect("a running animation is on the track") do
    js(%(document.querySelector('#{track}').getAnimations().some((animation) => animation.playState === "running")))
  end
  expect("the pause control rests unpressed in the band's corner") do
    attr(pause, "aria-pressed") == "false" && attr(root, "data-paused").nil?
  end
  click pause
  expect("the pause control holds the loop: pressed, data-paused set, animation paused") do
    poll.call do
      attr(pause, "aria-pressed") == "true" && !attr(root, "data-paused").nil? &&
        computed.call(track, "animation-play-state").first == "paused"
    end
  end
  click pause
  expect("a second click lets it run again once focus has left the band") do
    js(%(document.activeElement.blur(); true))
    poll.call { attr(pause, "aria-pressed") == "false" && attr(root, "data-paused").nil? && computed.call(track, "animation-play-state").first == "running" }
  end
end
