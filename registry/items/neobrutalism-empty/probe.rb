# frozen_string_literal: true

# The restyle is held by what the browser computes: the root is the page
# tint with a 2px dashed ink border and a 5px corner, the icon tile is a
# 40px white square with a 2px solid ink border, the title is bold and the
# description keeps the text colour. Every state is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        styles: [style.borderTopStyle, style.borderRightStyle, style.borderBottomStyle, style.borderLeftStyle],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.paddingTop, font: [style.fontSize, style.fontWeight],
        underline: style.textDecorationLine, offset: style.textUnderlineOffset
      };
    })()
  JS
end
# What a value resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-empty").append(probe);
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

root = '#neobrutalism-empty-default'
js(%(void document.querySelector("#{root}").scrollIntoView({block: "center"})))
wait(0.2)

expect("the root is the page tint with a 2px dashed ink border and a 5px corner") do
  poll.call do
    box = look.call(root)
    ink = token.call("color", "var(--foreground)")
    tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    box["widths"].uniq == [ "2px" ] && box["styles"].uniq == [ "dashed" ] &&
      box["corners"].uniq == [ "5px" ] && box["shadow"] == "none" &&
      box["background"] == tint && box["colors"].uniq == [ ink ] && box["width"] <= 448.5
  end
end
expect("the root's padding is 48px from 768px up") { look.call(root)["padding"] == "48px" }

icon = "#{root} [data-slot='empty-icon']"
expect("the icon tile is a 40px white square with a 2px solid ink border") do
  poll.call do
    box = look.call(icon)
    card = token.call("background-color", "var(--card)")
    ink = token.call("color", "var(--foreground)")
    box["width"] == 40 && box["height"] == 40 && box["widths"].uniq == [ "2px" ] &&
      box["styles"].uniq == [ "solid" ] && box["colors"].uniq == [ ink ] &&
      box["corners"].uniq == [ "5px" ] && box["background"] == card
  end
end
expect("the icon is 20px") { look.call("#{icon} svg")["width"] == 20 }

expect("the title is 14px and bold") { look.call("#{root} [data-slot='empty-title']")["font"] == [ "14px", "700" ] }
expect("the description is 14px medium in the text colour") do
  box = look.call("#{root} [data-slot='empty-description']")
  box["font"] == [ "14px", "500" ] && box["color"] == token.call("color", "var(--foreground)")
end
expect("the content block is 10px apart") do
  js(%(getComputedStyle(document.querySelector("#{root} [data-slot='empty-content']")).rowGap)) == "10px"
end

second = "#neobrutalism-empty-input"
expect("the second empty state's link is underlined 4px off in the text colour") do
  link = look.call("#{second} [data-slot='empty-description'] a")
  link["underline"] == "underline" && link["offset"] == "4px" && link["color"] == token.call("color", "var(--foreground)")
end
expect("the search row holds the input and the button side by side") do
  js(<<~JS)
    (() => {
      const input = document.querySelector("#neobrutalism-empty-search").getBoundingClientRect();
      const button = document.querySelector("#{second} button").getBoundingClientRect();
      return Math.abs(input.top + input.height / 2 - (button.top + button.height / 2)) < 6 && input.right < button.left;
    })()
  JS
end
