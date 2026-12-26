# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by scrolling:
# both viewports scroll, are focusable and named, the frame draws the tint,
# the 2px ink border, the 5px corner and the 4px shadow, and the scrollbar
# (its thumb where the browser draws parts, its colour otherwise) is the ink.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      return {
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        weight: style.fontWeight, overflow: style.overflow, scrollbarWidth: style.scrollbarWidth, scrollbarColor: style.scrollbarColor,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor],
        label: element.getAttribute("aria-label"), role: element.getAttribute("role"), tabindex: element.getAttribute("tabindex"),
        clientHeight: element.clientHeight, scrollHeight: element.scrollHeight, clientWidth: element.clientWidth, scrollWidth: element.scrollWidth
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-scroll-area").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end

frame = '.neobrutalism-scroll-area [data-slot="scroll-area"]'
areas = js(%(document.querySelectorAll('.neobrutalism-scroll-area [data-slot="scroll-area"]').length))
expect("the demo shows two scroll areas") { areas == 2 }
first = %(#{frame}:nth-of-type(1) [data-slot="scroll-area-viewport"])
second = %(#{frame}:nth-of-type(2) [data-slot="scroll-area-viewport"])
ink = token.call("color", "var(--foreground)")

expect("each viewport is a focusable, named region") do
  [ first, second ].all? do |viewport|
    now = look.call(viewport)
    now["role"] == "region" && now["tabindex"] == "0" && !now["label"].to_s.empty?
  end
end
expect("the first frame is the page tint with a 2px ink border, a 5px corner and the 4px ink shadow") do
  now = look.call(%(#{frame}:nth-of-type(1)))
  tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
  now["background"] == tint && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] &&
    now["corners"] == %w[5px 5px 5px 5px] && now["shadow"].include?("4px 4px 0px 0px") && now["color"] == ink &&
    now["overflow"] == "hidden"
end
expect("the second frame wears the same look") do
  now = look.call(%(#{frame}:nth-of-type(2)))
  now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"] == %w[5px 5px 5px 5px] &&
    now["shadow"].include?("4px 4px 0px 0px")
end
expect("the viewport text is weight 500") { look.call(first)["weight"] == "500" }
expect("the first area overflows downwards and the second sideways") do
  a = look.call(first)
  b = look.call(second)
  a["scrollHeight"] > a["clientHeight"] && b["scrollWidth"] > b["clientWidth"]
end
expect("the scrollbar is the ink: the thin fallback colour, or the platform's parts when it draws them") do
  now = look.call(first)
  now["scrollbarWidth"] == "auto" || (now["scrollbarWidth"] == "thin" && now["scrollbarColor"].start_with?(ink))
end
expect("the first frame carries 16px of padding inside the viewport and the second none") do
  look.call(first).then { true } &&
    js(%(getComputedStyle(document.querySelector(#{first.to_json})).paddingLeft)) == "16px" &&
    js(%(getComputedStyle(document.querySelector(#{second.to_json})).paddingLeft)) == "0px"
end
expect("a photo is wrapped in a 2px ink border with a 5px corner") do
  now = look.call(".neobrutalism-scroll-area-photo")
  now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"] == %w[5px 5px 5px 5px]
end

# Scrolling.
js(%((document.querySelector(#{first.to_json}).scrollTop = 40, true)))
expect("the first viewport scrolls down") do
  poll.call { js("document.querySelector(#{first.to_json}).scrollTop") > 0 }
end
js(%((document.querySelector(#{second.to_json}).scrollLeft = 120, true)))
expect("the second viewport scrolls sideways") do
  poll.call { js("document.querySelector(#{second.to_json}).scrollLeft") > 0 }
end

# Keyboard focus draws the inset ink outline.
js(%((document.querySelector(#{first.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
press "Tab"
expect("Tab reaches the first viewport and it draws a 2px ink outline") do
  poll.call do
    js("document.activeElement === document.querySelector(#{first.to_json})") &&
      look.call(first)["outline"] == [ "solid", "2px", ink ]
  end
end
js(%((document.activeElement.blur(), true)))

# Dark: the ink and the frame follow the scheme.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border follows the page's light text and the page tint turns navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(%(#{frame}:nth-of-type(1)))
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] &&
      now["background"] == token.call("background-color", "oklch(29.12% 0.0633 270.86)")
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
