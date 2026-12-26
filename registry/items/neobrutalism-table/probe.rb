# frozen_string_literal: true

# The restyle is held by what the browser computes: the table's frame, the
# rows' fill and rules, the bold heads, the footer's rule and the caption,
# then the Actions table's menu, which opens from a cell's icon button and
# gives focus back on Escape. Every state that follows an event is polled
# to a deadline.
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
        font: [style.fontSize, style.lineHeight, style.fontWeight], padding: style.padding, align: style.textAlign
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-table").append(probe);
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

first = "[data-slot='table-container']:nth-of-type(1)"
table = "#neobrutalism-table-default [data-slot='table']"
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
ink = token.call("color", "var(--foreground)")

expect("the table is a 2px ink frame with square corners and no shadow, 14px on 20px at weight 500") do
  now = look.call(table)
  now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "0px" ] &&
    now["shadow"] == "none" && now["font"] == %w[14px 20px 500]
end
expect("the scroll container paints no frame or corner") do
  now = look.call("#neobrutalism-table-default [data-slot='table-container']")
  now["widths"].uniq == [ "0px" ] && now["corners"].uniq == [ "0px" ] && now["shadow"] == "none"
end
expect("a body row is the page tint with the page's text and a 2px ink rule below") do
  now = look.call("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']")
  now["background"] == tint && now["color"] == ink && now["widths"][2] == "2px" && now["colors"][2] == ink && now["height"] == 54
end
expect("the last body row has no rule below") do
  look.call("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:last-child")["widths"][2] == "0px"
end
expect("a head cell is 48px high, 0 16px across, left, at weight 700 in the page's text") do
  now = look.call("#neobrutalism-table-default [data-slot='table-head']")
  now["height"] == 48 && now["padding"] == "0px 16px" && now["align"] == "left" && now["font"] == %w[14px 20px 700] && now["color"] == ink
end
expect("the header row is the tint with a 2px rule below") do
  now = look.call("#neobrutalism-table-default [data-slot='table-header'] [data-slot='table-row']")
  now["background"] == tint && now["widths"][2] == "2px"
end
expect("a body cell is 16px all round at weight 500") do
  now = look.call("#neobrutalism-table-default [data-slot='table-cell']")
  now["padding"] == "16px" && now["font"] == %w[14px 20px 500]
end
expect("the footer is the tint with a 2px ink rule above it, weight 500, no rule below its row") do
  foot = look.call("#neobrutalism-table-default [data-slot='table-footer']")
  row = look.call("#neobrutalism-table-default [data-slot='table-footer'] [data-slot='table-row']")
  foot["background"] == tint && foot["widths"][0] == "2px" && foot["colors"][0] == ink && foot["font"][2] == "500" && row["widths"][2] == "0px"
end
expect("the caption is the page's text, 14px on 20px at weight 500, below the table") do
  now = look.call("#neobrutalism-table-default [data-slot='table-caption']")
  below = look.call("#neobrutalism-table-default [data-slot='table-footer']")
  now["color"] == ink && now["font"] == %w[14px 20px 500] && now["y"] >= below["y"] + below["height"]
end
expect("the Footer example's first column is bold") do
  look.call("#neobrutalism-table-footer [data-slot='table-body'] [data-slot='table-cell']")["font"][2] == "700"
end
expect("a hover changes nothing on a row") do
  selector = "#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:nth-child(2)"
  before = look.call(selector)
  hover selector
  wait 0.3
  look.call(selector)["background"] == before["background"] && before["background"] == tint
end

# The Actions table: the flat white icon button opens a menu and Escape gives focus back.
trigger = "#neobrutalism-table-actions-0 [data-slot='dropdown-menu-trigger']"
js(%((document.querySelector(#{trigger.to_json}).scrollIntoView({ block: "center" }), true)))
wait 0.2
expect("the action button is a 32px square flat white button with a 2px ink border and 5px corners") do
  now = look.call(trigger)
  now["width"] == 32 && now["height"] == 32 && now["shadow"] == "none" && now["widths"].uniq == [ "2px" ] && now["corners"].uniq == [ "5px" ]
end
expect("a product name is bold") do
  look.call("#neobrutalism-table-actions [data-slot='table-body'] [data-slot='table-cell']")["font"][2] == "700"
end
click trigger
expect("a click opens the menu with the neobrutalism look: the tint and a 2px ink border") do
  poll.call do
    attr(trigger, "aria-expanded") == "true" && visible?(text: "Duplicate") && begin
      panel = look.call("[data-slot='dropdown-menu-content']")
      panel["background"] == tint && panel["widths"].uniq == [ "2px" ] && panel["colors"].uniq == [ ink ]
    end
  end
end
expect("a row stays the tint while its menu is open") do
  look.call("#neobrutalism-table-actions [data-slot='table-body'] [data-slot='table-row']")["background"] == tint
end
press "Escape"
expect("Escape closes the menu and gives focus back to the trigger") do
  poll.call { attr(trigger, "aria-expanded") == "false" && !visible?(text: "Duplicate") && focused.call(trigger) }
end

# A selected row takes main with black words, in both schemes.
js(<<~JS)
  (() => {
    document.querySelector("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:nth-child(3)").setAttribute("data-selected", "");
    return true;
  })()
JS
expect("a selected row is the main blue with black words") do
  now = look.call("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:nth-child(3)")
  poll.call { look.call("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:nth-child(3)")["background"] == token.call("background-color", "hsl(217 100% 66%)") } &&
    now["color"] == token.call("color", "oklch(0% 0 0)")
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the ink is the light text colour and the tint turns navy") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "oklch(29.12% 0.0633 270.86)")
    now = look.call(table)
    row = look.call("#neobrutalism-table-default [data-slot='table-body'] [data-slot='table-row']:nth-child(2)")
    dark_ink != ink && now["colors"].uniq == [ dark_ink ] && row["background"] == dark_tint && row["color"] == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
