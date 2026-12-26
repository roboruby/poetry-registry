# frozen_string_literal: true

# The restyle is held by what the browser computes: every row is the page
# tint with a 2px ink border and a 5px corner, a link row fills with the
# main colour under the pointer and shows a 2px ink outline on keyboard
# focus, and the media, title and description take the original's sizes.
# In dark the ink follows the page's text. Every state that follows an
# event is polled to a deadline.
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
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corner: style.borderTopLeftRadius, padding: style.padding, gap: style.columnGap, rowGap: style.rowGap,
        font: [style.fontSize, style.lineHeight, style.fontWeight],
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor, style.outlineOffset]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-item").append(probe);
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

basic = "#neobrutalism-item-default"
image = "#neobrutalism-item-image"
link = "#neobrutalism-item-link"
group = "#neobrutalism-item-group"
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")

expect("a row is the page tint with a 2px ink border, a 5px corner, no shadow, 14px/20px at weight 500") do
  [ basic, image, link ].all? do |row|
    now = look.call(row)
    now["background"] == tint && now["color"] == ink && now["widths"] == %w[2px 2px 2px 2px] &&
      now["colors"].uniq == [ ink ] && now["corner"] == "5px" && now["shadow"] == "none" &&
      now["padding"] == "14px 16px" && now["gap"] == "14px" && now["font"] == %w[14px 20px 500]
  end
end
expect("the icon is 20px and sits 2px down, top-aligned, beside the description") do
  js(<<~JS)
    (() => {
      const media = document.querySelector("#{basic} [data-slot='item-media']");
      const svg = media.querySelector("svg").getBoundingClientRect();
      const style = getComputedStyle(media);
      return svg.width === 20 && svg.height === 20 && style.translate === "0px 2px" && /start$/.test(style.alignSelf);
    })()
  JS
end
expect("the image media is 40px with a 2px ink border and a 5px corner") do
  js(<<~JS)
    (() => {
      const media = document.querySelector("#{image} [data-slot='item-media']");
      const style = getComputedStyle(media);
      const box = media.getBoundingClientRect();
      return box.width === 40 && box.height === 40 && style.borderTopWidth === "2px" && style.borderTopLeftRadius === "5px" &&
        getComputedStyle(media.querySelector("svg")).width === "36px";
    })()
  JS
end
expect("the title is 14px on 19.25px at weight 500 and the description 14px on 21px in the ink, 4px apart") do
  js(<<~JS)
    (() => {
      const row = document.querySelector("#{basic}");
      const title = getComputedStyle(row.querySelector("[data-slot='item-title']"));
      const description = getComputedStyle(row.querySelector("[data-slot='item-description']"));
      const content = getComputedStyle(row.querySelector("[data-slot='item-content']"));
      return title.fontSize === "14px" && title.lineHeight === "19.25px" && title.fontWeight === "500" &&
        description.fontSize === "14px" && description.lineHeight === "21px" && description.fontWeight === "500" &&
        description.color === #{ink.to_json} && content.rowGap === "4px";
    })()
  JS
end
expect("the group keeps its rows 16px apart") do
  look.call(group)["rowGap"] == "16px"
end
expect("a row that is not a link does not change under the pointer") do
  js(%((document.querySelector(#{basic.to_json}).scrollIntoView({ block: "center" }), true)))
  wait 0.2
  hover basic
  wait 0.4
  look.call(basic)["background"] == tint
end

# Hover a link row: the main fill and black text.
js(%((document.querySelector(#{link.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
hover link
expect("a link row fills with the main colour and takes the black text under the pointer") do
  poll.call do
    now = look.call(link)
    now["background"] == main && now["color"] == black && now["colors"].uniq == [ ink ]
  end
end
js(%((document.querySelector(#{image.to_json}).scrollIntoView({ block: "center" }), true)))
hover image
expect("and returns to the tint when the pointer leaves") do
  poll.call { look.call(link)["background"] == tint }
end

# Keyboard focus on the link row.
js(%((document.querySelector(#{link.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
js(%((document.activeElement.blur(), true)))
press "Tab"
press "Tab"
press "Tab"
expect("Tab reaches the link row and draws a 2px ink outline 2px off it") do
  poll.call do
    now = look.call(link)
    js(%(document.activeElement === document.querySelector(#{link.to_json}))) &&
      now["outline"] == [ "solid", "2px", ink, "2px" ]
  end
end
js(%((document.activeElement.blur(), true)))

# Dark: the tint turns navy and the ink light.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the row is the navy tint with the light ink border and text") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(basic)
    dark_ink != ink && dark_tint != tint && now["background"] == dark_tint && now["color"] == dark_ink &&
      now["colors"].uniq == [ dark_ink ]
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
