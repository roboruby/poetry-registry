# frozen_string_literal: true

# The restyle is held by what the browser computes: every link is a flat
# tinted square or edge with a 2px ink border and a 5px corner, the current
# page takes the main fill, Previous has its chevron before the words, a
# link holds still on hover, and keyboard focus draws a 2px outline. In dark
# the ink turns light and the tint turns navy. Delayed states are polled.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        outline: [style.outlineStyle, style.outlineWidth, style.outlineColor]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-pagination").append(probe);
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
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

nav = 'nav[data-slot="pagination"]'
page_one = "#{nav} a[aria-label='Go to page 1']"
current = "#{nav} a[aria-current='page']"
previous = "#{nav} a[aria-label='Go to previous page']"
following = "#{nav} a[aria-label='Go to next page']"
ellipsis = "#{nav} [data-slot='pagination-ellipsis']"

ink = token.call("color", "var(--foreground)")
tint = js(<<~JS)
  (() => {
    const probe = document.createElement("div");
    probe.style.backgroundColor = "hsl(214 95% 93%)";
    document.body.append(probe);
    const answer = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return answer;
  })()
JS
black = token.call("color", "oklch(0% 0 0)")
main = js(<<~JS)
  (() => {
    const probe = document.createElement("div");
    probe.style.backgroundColor = "hsl(217 100% 66%)";
    document.body.append(probe);
    const answer = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return answer;
  })()
JS

expect("a page link is a 40px tinted square with a 2px ink border, a 5px corner and no shadow") do
  link = look.call(page_one)
  link["width"] == 40 && link["height"] == 40 && link["background"] == tint && link["color"] == ink &&
    link["widths"] == %w[2px 2px 2px 2px] && link["colors"].uniq == [ ink ] && link["corners"].uniq == [ "5px" ] &&
    link["shadow"] == "none" && link["font"] == [ "14px", "20px", "500" ]
end
expect("the current page carries aria-current and the main fill with black words") do
  link = look.call(current)
  attr(current, "aria-current") == "page" && link["background"] == main && link["width"] == 40 &&
    link["colors"].uniq == [ ink ] && link["color"] == black
end
expect("Previous is 40px high with the chevron before its words, padded 10px on the chevron side") do
  link = look.call(previous)
  order = js(<<~JS)
    (() => {
      const link = document.querySelector(#{previous.to_json});
      const icon = link.querySelector("svg");
      const label = link.querySelector("span[class~='sm:block']");
      return Boolean(icon) && Boolean(label) && icon.getBoundingClientRect().right <= label.getBoundingClientRect().left;
    })()
  JS
  order && link["height"] == 40 && link["padding"] == "8px 16px 8px 10px" && link["background"] == tint &&
    link["widths"] == %w[2px 2px 2px 2px] && link["corners"].uniq == [ "5px" ] && link["shadow"] == "none"
end
expect("Next has the chevron after its words and the padding mirrored") do
  link = look.call(following)
  order = js(<<~JS)
    (() => {
      const link = document.querySelector(#{following.to_json});
      const icon = link.querySelector("svg");
      const label = link.querySelector("span[class~='sm:block']");
      return icon.getBoundingClientRect().left >= label.getBoundingClientRect().right;
    })()
  JS
  order && link["padding"] == "8px 10px 8px 16px" && link["height"] == 40
end
expect("the ellipsis is a 36px square with no border and a 16px icon") do
  gap = look.call(ellipsis)
  icon = js(%(document.querySelector(#{(ellipsis + " svg").to_json}).getBoundingClientRect().width))
  gap["width"] == 36 && gap["height"] == 36 && gap["widths"].uniq == [ "0px" ] && icon == 16
end

js(%((document.querySelector(#{page_one.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
before = look.call(page_one)
hover page_one
wait 0.3
expect("hovering a link moves nothing, draws no shadow and keeps its tint") do
  now = look.call(page_one)
  js(%(document.querySelector(#{page_one.to_json}).matches(":hover"))) && now["x"] == before["x"] && now["y"] == before["y"] &&
    now["shadow"] == "none" && now["background"] == tint
end

js(%((document.activeElement.blur(), window.scrollTo(0, 0), true)))
wait 0.2
press "Tab"
expect("Tab reaches Previous and draws the 2px ink outline") do
  poll.call do
    now = look.call(previous)
    focused.call(previous) && now["outline"] == [ "solid", "2px", ink ]
  end
end
js(%((document.activeElement.blur(), true)))

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the ink is the light text colour, the tint is navy and the current page keeps its fill and black words") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    link = look.call(page_one)
    now = look.call(current)
    dark_ink != ink && link["colors"].uniq == [ dark_ink ] && link["background"] != tint &&
      link["color"] == dark_ink && now["background"] == main && now["color"] == black
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
