# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard. Poetry keeps every panel inside the nav, so the
# open panel sits in the shared popup under the demo's root. The bar rests
# on the page tint with an ink frame; an entry lights in the main fill
# inside an ink border under the pointer, while its panel is open and with
# focus; the popup is the tint with a 2px ink frame and 5px corners and no
# shadow; a panel link lights the same way and the feature card shows only
# its border. Arrow keys step between entries, Escape closes the panel and
# returns focus to its trigger. Hover opens a panel, and a click on an open
# panel's trigger closes it, as Poetry's navigation menu does. Every state
# that follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        display: style.display, overflow: style.overflowX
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
      document.querySelector(".neobrutalism-navigation-menu").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end
expanded = lambda do |selector|
  js("document.querySelector(#{selector.to_json}).getAttribute('aria-expanded') === 'true'")
end

bar = '[data-slot="navigation-menu"]'
started = '[data-slot="navigation-menu-trigger"][aria-controls$="getting-started"]'
components = '[data-slot="navigation-menu-trigger"][aria-controls$="components"]'
docs = '[data-slot="navigation-menu-list"] > [data-slot="navigation-menu-item"] > [data-slot="navigation-menu-link"]'
popup = '[data-slot="navigation-menu-popup"]'
viewport = '[data-slot="navigation-menu-viewport"]'
components_panel = '[data-slot="navigation-menu-content"][id$="panel-components"]'
started_panel = '[data-slot="navigation-menu-content"][id$="panel-getting-started"]'
first_link = "#{components_panel} li:first-child [data-slot=\"navigation-menu-link\"]"
card = "#{started_panel} .neobrutalism-navigation-menu-feature"

js(%(document.documentElement.classList.remove("dark"), true))
js(%(document.querySelector(#{bar.to_json}).scrollIntoView({block: "center"}), true))
wait(0.3)
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
main = token.call("background-color", "hsl(217 100% 66%)")
ink = token.call("color", "var(--foreground)")
black = token.call("color", "oklch(0% 0 0)")

# At rest.
expect("the bar is the page tint with the page's text, a 2px ink frame, 5px corners, 4px of padding and no shadow") do
  now = look.call(bar)
  now["background"] == tint && now["color"] == ink && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] && now["padding"] == "4px" && now["shadow"] == "none"
end
expect("a trigger is 40px high, 14px on 20px at weight 700, 8px by 16px, a transparent 2px border and the tint") do
  now = look.call(components)
  now["height"] == 40 && now["font"] == %w[14px 20px 700] && now["padding"] == "8px 16px" &&
    now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] && now["corners"].uniq == [ "5px" ] &&
    now["background"] == tint && now["color"] == ink && now["shadow"] == "none"
end
expect("the top-level link is drawn as a trigger") do
  now = look.call(docs)
  now["height"] == 40 && now["font"] == %w[14px 20px 700] && now["padding"] == "8px 16px" && now["background"] == tint
end
expect("the entries are 4px apart") do
  first = look.call(started)
  second = look.call(components)
  (second["x"] - (first["x"] + first["width"]) - 4 - 0).abs < 1 || (second["x"] - (first["x"] + first["width"])).abs <= 4.5
end
expect("the chevron is 16px and the popup is closed") do
  size = js(%(((el) => [el.getBoundingClientRect().width, el.getBoundingClientRect().height])(document.querySelector(#{components.to_json} + " svg"))))
  size == [ 16, 16 ] && !expanded.call(components)
end

# Keyboard, before the pointer has moved onto the bar.
focus components
expect("a focused trigger takes the main fill and an ink border") do
  poll.call do
    now = look.call(components)
    now["background"] == main && now["colors"].uniq == [ ink ]
  end
end
press "ArrowRight"
expect("ArrowRight moves focus to the Documentation link") { poll.call { focused.call(docs) } }
expect("a focused link takes the main fill, black words and an ink border") do
  now = look.call(docs)
  now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ]
end
press "ArrowLeft"
expect("ArrowLeft moves focus back to Components") { poll.call { focused.call(components) } }
press "ArrowLeft"
expect("ArrowLeft again reaches Getting started") { poll.call { focused.call(started) } }
focus components
press "ArrowDown"
expect("ArrowDown opens the focused trigger's panel and focus stays on the trigger") do
  poll.call { expanded.call(components) && focused.call(components) }
end
press "Escape"
expect("Escape closes the panel and returns focus to the trigger") do
  poll.call { !expanded.call(components) && focused.call(components) }
end


# Hover opens Components.
hover components
expect("hovering Components opens its panel") { poll.call { expanded.call(components) } }
expect("the panel's panel is open and sits in the shared popup inside the nav under the demo's root") do
  poll.call do
    js(<<~JS)
      (() => {
        const panel = document.querySelector(#{components_panel.to_json});
        return !panel.hidden && panel.hasAttribute("data-open") &&
          panel.parentElement === document.querySelector(#{viewport.to_json}) &&
          panel.closest(#{bar.to_json}) !== null &&
          panel.closest(".neobrutalism-navigation-menu") === document.querySelector(".neobrutalism-navigation-menu") &&
          document.querySelector(#{viewport.to_json}).closest(#{bar.to_json}) !== null;
      })()
    JS
  end
end
wait(0.8)
expect("the popup is the page tint with a 2px ink frame, 5px corners, no shadow, clipping its content") do
  now = look.call(popup)
  now["background"] == tint && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] &&
    now["corners"].uniq == [ "5px" ] && now["shadow"] == "none" && now["overflow"] == "hidden"
end
expect("the popup starts at its trigger and sits right under the bar") do
  popup_box = look.call(popup)
  trigger_box = look.call(components)
  bar_box = look.call(bar)
  (popup_box["x"] - trigger_box["x"]).abs <= 2 && (popup_box["y"] - (bar_box["y"] + bar_box["height"])).abs <= 2
end
expect("the open trigger has the main fill with black words and an ink border, its chevron turned") do
  now = look.call(components)
  turned = js(%(getComputedStyle(document.querySelector(#{components.to_json} + " svg")).rotate))
  now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ] && now["widths"] == %w[2px 2px 2px 2px] &&
    turned.to_s.include?("180")
end
expect("the panel's content has 8px of padding, 10px at the right") do
  look.call(components_panel)["padding"] == "8px 10px 8px 8px"
end
expect("a panel link at rest is a 12px block with a transparent 2px border and 5px corners in the page's text") do
  now = look.call(first_link)
  now["display"] == "block" && now["padding"] == "12px" && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] && now["corners"].uniq == [ "5px" ] && now["color"] == ink &&
    now["font"][2] == "500"
end
expect("its title is 16px at weight 700 and its description 14px, clamped to two lines") do
  js(<<~JS)
    (() => {
      const link = document.querySelector(#{first_link.to_json});
      const title = getComputedStyle(link.children[0]);
      const text = getComputedStyle(link.children[1]);
      return title.fontSize === "16px" && title.fontWeight === "700" && text.fontSize === "14px" &&
        text.fontWeight === "500" && text.webkitLineClamp === "2";
    })()
  JS
end
hover first_link
expect("a hovered panel link takes the main fill with black words and an ink border") do
  poll.call do
    now = look.call(first_link)
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ]
  end
end

# Hovering Getting started switches the popup to its panel.
hover started
expect("hovering Getting started shows its panel in the popup and closes Components'") do
  poll.call do
    expanded.call(started) && !expanded.call(components) &&
      js(%(!document.querySelector(#{started_panel.to_json}).hidden && document.querySelector(#{started_panel.to_json}).hasAttribute("data-open")))
  end
end
wait(0.8)
hover card
expect("the feature card shows only an ink border under the pointer, with 24px of padding") do
  poll.call do
    now = look.call(card)
    now["background"] == "rgba(0, 0, 0, 0)" && now["colors"].uniq == [ ink ] && now["padding"] == "24px" && now["color"] == ink
  end
end

# Dark: the ink follows the page's text, the fill and its black words stay.
js(%(document.documentElement.classList.add("dark"), true))
wait(0.3)
hover components
expect("in dark the frames are the light text colour, the tint is navy and the open trigger keeps the main fill") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")
    expanded.call(components) && dark_ink != ink && dark_tint != tint &&
      look.call(bar)["colors"].uniq == [ dark_ink ] && look.call(popup)["colors"].uniq == [ dark_ink ] &&
      look.call(popup)["background"] == dark_tint && look.call(components)["background"] == main
  end
end
js(%(document.documentElement.classList.remove("dark"), true))
