# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: the active trigger wears the main fill, black
# words and a 2px ink border, an inactive one is bare, the list is the page
# tint in a 2px frame, a click moves the active look and shows its panel,
# the arrow keys move focus, a disabled trigger does nothing, and the line
# variant marks its active tab with a 4px main bar. Every state that
# follows an event is polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      const after = getComputedStyle(element, "::after");
      return {
        width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight], opacity: style.opacity,
        bar: { opacity: after.opacity, height: after.height, background: after.backgroundColor, display: after.display }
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
      document.querySelector(".neobrutalism-tabs").append(probe);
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
scroll = lambda do |selector|
  js(%(document.querySelector(#{selector.to_json}).scrollIntoView({ block: "center" })))
  wait 0.2
end
focused = lambda do |selector|
  js("document.activeElement === document.querySelector(#{selector.to_json})")
end

main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")

list = '#neobrutalism-tabs-default [data-slot="tabs-list"]'
account = '#neobrutalism-tabs-default [data-slot="tabs-trigger"][data-value="account"]'
password = '#neobrutalism-tabs-default [data-slot="tabs-trigger"][data-value="password"]'
account_panel = '#neobrutalism-tabs-default [data-slot="tabs-content"][data-value="account"]'
password_panel = '#neobrutalism-tabs-default [data-slot="tabs-content"][data-value="password"]'
scroll.call(list)

expect("the list is the page tint in a 2px ink frame, 5px corners, 4px of padding, 48px high, spanning its set") do
  now = look.call(list)
  now["background"] == tint && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] &&
    now["corners"] == %w[5px 5px 5px 5px] && now["padding"] == "4px" && now["height"] == 48 && now["width"] == 400
end
expect("the active trigger is main with black words, a 2px ink border and 5px corners, 32px high in 14px bold") do
  now = look.call(account)
  now["background"] == main && now["color"] == black && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["corners"] == %w[5px 5px 5px 5px] && now["height"] == 32 &&
    now["padding"] == "4px 8px" && now["font"] == [ "14px", "20px", "700" ]
end
expect("an inactive trigger has no fill and a transparent 2px border, its words in the page's text") do
  now = look.call(password)
  now["background"] == "rgba(0, 0, 0, 0)" && now["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] &&
    now["widths"] == %w[2px 2px 2px 2px] && now["color"] == ink
end
expect("the triggers share the list's width equally") do
  (look.call(account)["width"] - look.call(password)["width"]).abs < 0.5
end

click password
expect("clicking Password shows its panel and hides Account's") do
  poll.call { visible?(password_panel) && !visible?(account_panel) }
end
expect("Password takes the active look and Account gives it up") do
  poll.call do
    now = look.call(password)
    before = look.call(account)
    now["background"] == main && now["colors"].uniq == [ ink ] && before["background"] == "rgba(0, 0, 0, 0)"
  end
end

# Keyboard: the active trigger holds the tab stop.
scroll.call(password)
focus password
expect("the active trigger has focus") { poll.call { focused.call(password) } }
press "ArrowLeft"
expect("ArrowLeft moves focus to Account and activates it") do
  poll.call { focused.call(account) && look.call(account)["background"] == main && visible?(account_panel) }
end
press "ArrowRight"
expect("ArrowRight moves focus back to Password") { poll.call { focused.call(password) } }
expect("keyboard focus draws a 2px ink ring set 2px off the trigger") do
  shadow = js("getComputedStyle(document.querySelector(#{password.to_json})).boxShadow")
  shadow.include?("0px 0px 0px 2px") && shadow.include?("#{ink} 0px 0px 0px 4px")
end

# Vertical: the list is a column that fits its content.
vertical = '#neobrutalism-tabs-vertical [data-slot="tabs-list"]'
scroll.call(vertical)
expect("the vertical list is a column fitting its content, its triggers filling it and left-aligned") do
  list_box = look.call(vertical)
  trigger = '#neobrutalism-tabs-vertical [data-slot="tabs-trigger"][data-value="notifications"]'
  list_box["width"] < 200 && list_box["background"] == tint &&
    (look.call(trigger)["width"] - (list_box["width"] - 12)).abs < 0.5 &&
    js("getComputedStyle(document.querySelector(#{trigger.to_json})).justifyContent").end_with?("start")
end

# Disabled: a click does nothing.
disabled = '#neobrutalism-tabs-disabled [data-slot="tabs-trigger"][data-value="settings"]'
home = '#neobrutalism-tabs-disabled [data-slot="tabs-trigger"][data-value="home"]'
scroll.call(disabled)
expect("the disabled trigger is at half opacity") { look.call(disabled)["opacity"].to_f == 0.5 }
js(%(document.querySelector(#{disabled.to_json}).click()))
wait 0.3
expect("clicking the disabled trigger leaves Home active") do
  look.call(home)["background"] == main && look.call(disabled)["background"] == "rgba(0, 0, 0, 0)" &&
    attr(disabled, "aria-selected") == "false"
end

# Icons: 16px.
expect("an icon in a trigger is 16px") do
  js(%(document.querySelector('#neobrutalism-tabs-icons [data-slot="tabs-trigger"] svg').getBoundingClientRect().width)) == 16
end

# Line variant: the bar is 4px and main on the active tab only.
overview = '#neobrutalism-tabs-line [data-slot="tabs-trigger"][data-value="overview"]'
analytics = '#neobrutalism-tabs-line [data-slot="tabs-trigger"][data-value="analytics"]'
line_list = '#neobrutalism-tabs-line [data-slot="tabs-list"]'
scroll.call(line_list)
expect("the line list has no fill and only a 2px ink rule at its foot") do
  now = look.call(line_list)
  now["background"] == "rgba(0, 0, 0, 0)" && now["widths"] == %w[0px 0px 2px 0px] && now["colors"][2] == ink
end
expect("the active line tab has no fill or border and a 4px main bar; the others show none") do
  active = look.call(overview)
  other = look.call(analytics)
  active["background"] == "rgba(0, 0, 0, 0)" && active["colors"].uniq == [ "rgba(0, 0, 0, 0)" ] &&
    active["bar"]["height"] == "4px" && active["bar"]["background"] == main && active["bar"]["opacity"] == "1" &&
    other["bar"]["opacity"] == "0"
end
click analytics
expect("clicking Analytics moves the bar to it") do
  poll.call { look.call(analytics)["bar"]["opacity"] == "1" && look.call(overview)["bar"]["opacity"] == "0" }
end
