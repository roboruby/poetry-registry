# frozen_string_literal: true

# The restyle is held by what the browser computes and by the keyboard: the
# track is 12px with a 2px ink border, a 5px corner and the card's surface;
# the range is the main blue; a thumb is a white 20px circle with a 2px ink
# border; an arrow key moves a focused thumb and widens the range; Home and
# End keep the thumb inside the track; a vertical track is 12px wide and at
# least 176px tall. Every state that follows an event is polled to a deadline.
look = lambda do |root, index = 0|
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{root.to_json});
      const track = root.querySelector('[data-slot="slider-track"]');
      const range = root.querySelector('[data-slot="slider-range"]');
      const thumb = root.querySelectorAll('[data-slot="slider-thumb"]')[#{index}];
      const t = getComputedStyle(track), r = getComputedStyle(range), h = getComputedStyle(thumb);
      const tb = track.getBoundingClientRect(), rb = range.getBoundingClientRect(), hb = thumb.getBoundingClientRect();
      return {
        track: [tb.width, tb.height], trackBorder: [t.borderTopWidth, t.borderTopStyle, t.borderTopColor],
        trackRadius: t.borderTopLeftRadius, trackBackground: t.backgroundColor, trackShadow: t.boxShadow,
        rangeBackground: r.backgroundColor, rangeSize: [rb.width, rb.height],
        thumbSize: [hb.width, hb.height], thumbBackground: h.backgroundColor, thumbBorder: [h.borderTopWidth, h.borderTopColor],
        thumbRadius: h.borderTopLeftRadius, thumbShadow: h.boxShadow,
        thumbInside: hb.left >= tb.left - 0.6 && hb.right <= tb.right + 0.6 && hb.top >= tb.top - 10 && hb.bottom <= tb.bottom + 10,
        thumbInsideV: hb.top >= tb.top - 0.6 && hb.bottom <= tb.bottom + 0.6,
        now: thumb.getAttribute("aria-valuenow"), outline: [h.outlineStyle, h.outlineWidth, h.outlineOffset, h.outlineColor]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-slider").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

single = '[data-slot="slider"]:has([aria-label="Default"])'
pair = '[data-slot="slider"]:has([aria-label="Range start"])'
vertical = '[data-slot="slider"]:has([aria-label="Vertical"])'
ink = token.call("color", "var(--foreground)")
card = token.call("color", "var(--card)")
white = token.call("color", "oklch(100% 0 0)")
blue = "rgb(82, 148, 255)"

rest = look.call(single)
expect("the track is 12px high with a 2px ink border, a 5px corner and the card's surface") do
  rest["track"][1] == 12 && rest["trackBorder"] == [ "2px", "solid", ink ] && rest["trackRadius"] == "5px" &&
    rest["trackBackground"] == card && rest["trackShadow"] == "none"
end
expect("the range is the main blue and a thumb is a white 20px circle with a 2px ink border and no shadow") do
  rest["rangeBackground"] == blue && rest["thumbSize"] == [ 20, 20 ] && rest["thumbBackground"] == white &&
    rest["thumbBorder"] == [ "2px", ink ] && rest["thumbRadius"].to_f >= 10 && rest["thumbShadow"] == "none"
end
expect("the vertical track is 12px wide and at least 176px tall") do
  tall = look.call(vertical)
  tall["track"][0] == 12 && tall["track"][1] >= 176
end

# Keyboard: an arrow moves the focused thumb and widens the range.
js(%(void document.querySelector('[aria-label="Default"]').scrollIntoView({ block: "center" })))
wait 0.2
focus '[aria-label="Default"]'
before = look.call(single)
press "ArrowRight"
expect("ArrowRight raises the value and widens the range") do
  poll.call do
    now = look.call(single)
    now["now"].to_f == before["now"].to_f + 1 && now["rangeSize"][0] > before["rangeSize"][0]
  end
end
expect("the focused thumb draws a 2px ink ring, 2px off") do
  poll.call { look.call(single)["outline"] == [ "solid", "2px", "2px", ink ] }
end

press "End"
expect("End puts the thumb at the maximum, inside the track") do
  poll.call { (now = look.call(single)) && now["now"] == "100" && now["thumbInside"] }
end
press "Home"
expect("Home puts the thumb at the minimum, inside the track") do
  poll.call { (now = look.call(single)) && now["now"] == "0" && now["thumbInside"] }
end

# Two thumbs: the second thumb moves the range's far edge.
js(%(void document.querySelector('[aria-label="Range end"]').scrollIntoView({ block: "center" })))
wait 0.2
focus '[aria-label="Range end"]'
before = look.call(pair, 1)
press "ArrowRight"
expect("the second thumb widens the range") do
  poll.call { (now = look.call(pair, 1)) && now["now"].to_f == before["now"].to_f + 1 && now["rangeSize"][0] > before["rangeSize"][0] }
end

# Vertical: End keeps the thumb inside the track.
js(%(void document.querySelector('[aria-label="Vertical"]').scrollIntoView({ block: "center" })))
wait 0.2
focus '[aria-label="Vertical"]'
press "End"
expect("a vertical thumb at the maximum stays inside the track") do
  poll.call { (now = look.call(vertical)) && now["now"] == "100" && now["thumbInsideV"] }
end

# Dark: the ink and the card follow the page; the range and the thumb stay.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border turns light, the range stays blue and the thumb stays white") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(pair)
    dark_ink != ink && now["trackBorder"][2] == dark_ink && now["rangeBackground"] == blue &&
      now["thumbBackground"] == white && now["thumbBorder"][1] == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
