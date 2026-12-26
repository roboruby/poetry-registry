# frozen_string_literal: true

# The restyle is held by what the browser computes: the four sizes are 12,
# 16, 20 and 24px and an icon with no size is 20px, every glyph draws at a
# 1.5 stroke, a role takes its theme token and a palette hue the original's
# own colour in light and in dark, a button's icons keep the button's 16px,
# and a label makes the icon an image with that name.
box = lambda do |id|
  js(<<~JS)
    (() => {
      const icon = document.getElementById(#{id.to_json});
      const rect = icon.getBoundingClientRect();
      const style = getComputedStyle(icon);
      return { width: rect.width, height: rect.height, stroke: style.strokeWidth, color: style.color };
    })()
  JS
end
# What a token resolves to in the demo's own scheme, read off a probe element.
token = lambda do |value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("span");
      probe.style.setProperty("color", #{value.to_json});
      document.querySelector(".astryx-component-icon").append(probe);
      const answer = getComputedStyle(probe).color;
      probe.remove();
      return answer;
    })()
  JS
end

{ "xsm" => 12, "sm" => 16, "md" => 20, "lg" => 24 }.each do |size, pixels|
  expect("an #{size} icon is #{pixels}px square") do
    look = box.call("astryx-component-icon-demo-#{size}")
    look["width"] == pixels && look["height"] == pixels
  end
end
default = box.call("astryx-component-icon-demo-default")
expect("an icon with no size class is the original's md, 20px") { default["width"] == 20 && default["height"] == 20 }
expect("it draws at the original's 1.5 stroke, not Lucide's 2") { default["stroke"] == "1.5px" }
expect("primary is the theme's foreground") { default["color"] == token.call("var(--foreground)") }

expect("error is the theme's destructive") do
  box.call("astryx-component-icon-demo-error")["color"] == token.call("var(--destructive)")
end
expect("success is the theme's success text colour") do
  box.call("astryx-component-icon-demo-success")["color"] == token.call("var(--success-strong)")
end
expect("secondary is the muted foreground") do
  box.call("astryx-component-icon-demo-secondary")["color"] == token.call("var(--muted-foreground)")
end
expect("blue is the original's light blue, #0064E0") do
  box.call("astryx-component-icon-demo-blue")["color"] == "rgb(0, 100, 224)"
end

expect("a button's leading icon stays 16px, at the 1.5 stroke") do
  look = js(<<~JS)
    (() => {
      const icon = document.querySelector('#astryx-component-icon-demo-button svg[data-slot="icon"]');
      const rect = icon.getBoundingClientRect();
      return [rect.width, rect.height, getComputedStyle(icon).strokeWidth];
    })()
  JS
  look == [ 16, 16, "1.5px" ]
end
expect("an icon-only button's icon stays 16px") do
  js(%(document.querySelector("#astryx-component-icon-demo-icon-button svg").getBoundingClientRect().width)) == 16
end
# Under the Astryx button restyle as well, and a size the host names wins.
leading = %(document.querySelector('#astryx-component-icon-demo-button svg[data-slot="icon"]'))
js(%(document.getElementById("astryx-component-icon-demo-buttons").classList.add("astryx-component-button"), true))
expect("under the Astryx button restyle the button's icons stay 16px") do
  js(%(#{leading}.getBoundingClientRect().width)) == 16 &&
    js(%(document.querySelector("#astryx-component-icon-demo-icon-button svg").getBoundingClientRect().width)) == 16
end
js(%(document.getElementById("astryx-component-icon-demo-buttons").classList.remove("astryx-component-button"), true))
js(%(#{leading}.classList.add("astryx-component-icon-lg"), true))
expect("an explicit lg on a button's icon makes it 24px, as the original's explicit size wins") do
  js(%(#{leading}.getBoundingClientRect().width)) == 24
end
js(%(#{leading}.classList.remove("astryx-component-icon-lg"), true))

expect("a labelled icon is an image with its name") do
  attr("#astryx-component-icon-demo-default", "role") == "img" &&
    attr("#astryx-component-icon-demo-default", "aria-label") == "Search" &&
    attr("#astryx-component-icon-demo-default", "aria-hidden").nil?
end
expect("an icon without a label is hidden from assistive tech") do
  attr("#astryx-component-icon-demo-lg", "aria-hidden") == "true"
end

# In dark the palette hue takes the original's dark step and a role its dark token.
js(%(document.documentElement.classList.add("dark"), true))
expect("in dark blue is the original's #2694FE") do
  box.call("astryx-component-icon-demo-blue")["color"] == "rgb(38, 148, 254)"
end
expect("in dark error is the dark destructive") do
  box.call("astryx-component-icon-demo-error")["color"] == token.call("var(--destructive)")
end
js(%(document.documentElement.classList.remove("dark"), true))
