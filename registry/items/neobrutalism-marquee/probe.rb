# frozen_string_literal: true

# The band is held by what the browser computes: ruled in 2px of ink top and
# bottom on the card, items 36px, read in order from the first copy, and the
# pause control toggles the loop's paused state. Delayed states are polled.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      return {
        background: style.backgroundColor, color: style.color, font: [style.fontSize, style.fontWeight],
        widths: [style.borderTopWidth, style.borderBottomWidth, style.borderLeftWidth, style.borderRightWidth],
        colors: [style.borderTopColor, style.borderBottomColor], padding: style.padding,
        width: element.getBoundingClientRect().width
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-marquee").append(probe);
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

band = '.neobrutalism-marquee [data-slot="marquee-viewport"]'
ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")

expect("the band is ruled 2px top and bottom in the ink, with no side rules, on the card in the page's text") do
  now = look.call(band)
  now["widths"] == %w[2px 2px 0px 0px] && now["colors"].uniq == [ ink ] && now["background"] == card && now["color"] == ink
end
expect("the band is as wide as the demo's column") do
  js(%(document.querySelector(#{band.to_json}).getBoundingClientRect().width >= document.querySelector(".neobrutalism-marquee").getBoundingClientRect().width - 1))
end
expect("an item is 36px at weight 500") do
  now = look.call('[data-slot="marquee-track"]:first-child [data-slot="neobrutalism-marquee-item"]')
  now["font"] == %w[36px 500]
end
expect("the track pads 48px above and below") do
  look.call('[data-slot="marquee-track"]')["padding"].start_with?("48px")
end
expect("the first copy reads the items in order") do
  texts = js(%(Array.from(document.querySelectorAll('[data-slot="marquee-track"]:first-child [data-slot="neobrutalism-marquee-item"]')).map((item) => item.textContent)))
  texts == [ "Item 1", "Item 2", "Item 3", "Item 4", "Item 5" ]
end
expect("the copies after the first are aria-hidden and inert") do
  js(%(Array.from(document.querySelectorAll('[data-slot="marquee-track"]')).slice(1).every((track) => track.getAttribute("aria-hidden") === "true" && track.inert)))
end

pause = '.neobrutalism-marquee [data-slot="marquee-pause"]'
root = '.neobrutalism-marquee [data-slot="marquee"]'
expect("the pause control rests unpressed, ruled 2px in the ink") do
  attr(pause, "aria-pressed") == "false" && attr(root, "data-paused").nil? && look.call(pause)["widths"].uniq == [ "2px" ]
end
click pause
expect("the pause control holds the loop: pressed, and data-paused set") do
  poll.call { attr(pause, "aria-pressed") == "true" && !attr(root, "data-paused").nil? }
end
expect("a pressed control inverts to the ink") do
  poll.call { look.call(pause)["background"] == ink }
end
click pause
expect("a second click lets it run again") do
  poll.call { attr(pause, "aria-pressed") == "false" && attr(root, "data-paused").nil? }
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the rules turn light and the band takes the dark card") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    now = look.call(band)
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && now["background"] == dark_card && now["color"] == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
