# frozen_string_literal: true

# The navbar is held by what the browser computes as well as by the pointer
# and the keyboard. From md up the bar shows the four links (underlined on
# hover) and the two small buttons, the menu button and its panel stay
# hidden, and the header is the card's surface over a 4px ink rule with the
# mark in the main fill. Below md the bar shows the mark and the menu
# button, which opens the panel under the bar (named Close menu, the x
# drawn, a 4px ink rule on its top, the four links and both buttons) without
# moving the bar; a click on a panel link closes it, and the keyboard opens
# it from the button with Enter. The probe runs at either width and checks
# the one the window shows. Every state that follows an event is polled to
# a deadline.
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
        position: style.position, z: style.zIndex,
        decoration: [style.textDecorationLine, style.textDecorationThickness, style.textUnderlineOffset]
      };
    })()
  JS
end
# What a value resolves to in the block's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-saas-navbar").append(probe);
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

header = '[data-slot="neobrutalism-saas-navbar"]'
bar = "#{header} > div:first-child"
mark = "#{bar} > a"
square = ".neobrutalism-saas-navbar-fill-main"
toggle = ".neobrutalism-saas-navbar-toggle"
menu = "#neobrutalism-saas-navbar-menu"
names = %w[Features Product Pricing FAQ]
anchors = %w[#features #product #pricing #faq]
words = [ "Sign in", "Start free trial" ]

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
main = token.call("background-color", "hsl(217 100% 66%)")
black = token.call("color", "oklch(0% 0 0)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
shown = lambda do |selector|
  js("Array.from(document.querySelectorAll(#{selector.to_json})).filter((element) => { const box = element.getBoundingClientRect(); " \
     "return box.width > 0 && box.height > 0; }).map((element) => (element.innerText || '').trim())")
end
open = lambda do
  attr(toggle, "aria-expanded") == "true" && visible?(menu)
end
closed = lambda do
  attr(toggle, "aria-expanded") == "false" && !attr(menu, "hidden").nil? && !visible?(menu)
end

expect("the header is sticky at the top on the card's surface, the page's text on it, over a 4px ink rule") do
  now = look.call(header)
  now["position"] == "sticky" && now["z"] == "40" && now["background"] == card && now["color"] == ink &&
    now["widths"] == [ "0px", "0px", "4px", "0px" ] && now["colors"][2] == ink
end
expect("the bar is 64px high") { look.call(bar)["height"].round == 64 }
expect("the mark is a 32px square in the main fill with a black letter, a 2px ink border and a 5px corner, beside the name at 20px weight 700") do
  box = look.call(square)
  link = look.call(mark)
  box["width"].round == 32 && box["height"].round == 32 && box["background"] == main && box["color"] == black &&
    box["widths"].uniq == [ "2px" ] && box["colors"].uniq == [ ink ] && box["corners"].uniq == [ "5px" ] &&
    text(square) == "P" && text(mark) == "P Planly" && link["font"] == [ "20px", "28px", "700" ]
end

if visible?(toggle)
  # Below md: the menu button.
  expect("the bar's links and buttons are hidden") do
    shown.call("#{bar} nav a").empty? && shown.call("#{bar} > div [data-slot=\"button\"]").empty?
  end
  expect("at rest the panel is closed: hidden, the button not expanded and named Open menu, controlling the panel") do
    closed.call && attr(toggle, "aria-label") == "Open menu" && attr(toggle, "aria-controls") == "neobrutalism-saas-navbar-menu"
  end
  expect("at rest the button draws the menu icon, not the x") do
    visible?("#{toggle} .neobrutalism-saas-navbar-icon-open") && !visible?("#{toggle} .neobrutalism-saas-navbar-icon-close")
  end
  expect("the menu button is the neutral 36px square: the card's surface, a 2px ink border, a 5px corner, a hard 4px shadow") do
    now = look.call(toggle)
    now["width"].round == 36 && now["height"].round == 36 && now["background"] == card &&
      now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
      now["shadow"].include?("4px 4px 0px 0px")
  end

  before = look.call(bar)
  click toggle
  expect("a click opens the panel under the bar") { poll.call { open.call } }
  expect("open, the button is named Close menu") { poll.call { attr(toggle, "aria-label") == "Close menu" } }
  expect("open, the button draws the x, not the menu icon") do
    visible?("#{toggle} .neobrutalism-saas-navbar-icon-close") && !visible?("#{toggle} .neobrutalism-saas-navbar-icon-open")
  end
  expect("the bar does not move when the panel opens") do
    after = look.call(bar)
    (after["y"] - before["y"]).abs < 0.01 && (after["height"] - before["height"]).abs < 0.01
  end
  expect("the panel sits under the bar with a 4px ink rule on its top") do
    now = look.call(menu)
    now["widths"][0] == "4px" && now["colors"][0] == ink && (now["y"] - (before["y"] + before["height"])).abs < 1
  end
  expect("the panel shows the four links, to the sections' anchors") do
    shown.call("#{menu} nav > a") == names &&
      js("Array.from(document.querySelectorAll(#{"#{menu} nav > a".to_json})).map((link) => link.getAttribute('href'))") == anchors
  end
  expect("the panel shows Sign in and Start free trial") { shown.call("#{menu} [data-slot=\"button\"]") == words }
  expect("the panel's buttons share one row, 40px high, the neutral on the card and the default in the main fill") do
    first, second = js("Array.from(document.querySelectorAll(#{"#{menu} [data-slot=\"button\"]".to_json})).map((button) => { " \
                       "const box = button.getBoundingClientRect(); const style = getComputedStyle(button); " \
                       "return [box.top, box.height, box.width, style.backgroundColor]; })")
    first[0] == second[0] && first[1].round == 40 && (first[2] - second[2]).abs < 1 && first[3] == card && second[3] == main
  end
  expect("a panel link is 16px at weight 500 with a 5px corner, 8px by 12px of padding, and no fill at rest") do
    now = look.call("#{menu} nav > a")
    now["font"][0] == "16px" && now["font"][2] == "500" && now["corners"].uniq == [ "5px" ] && now["padding"] == "8px 12px" &&
      now["background"] == "rgba(0, 0, 0, 0)"
  end
  hover "#{menu} nav > a"
  expect("a panel link takes the page tint under the pointer") { poll.call { look.call("#{menu} nav > a")["background"] == tint } }

  click "#{menu} nav > a:nth-child(2)"
  expect("a click on a panel link closes the panel") { poll.call { closed.call } }
  expect("closed again, the button is named Open menu") { poll.call { attr(toggle, "aria-label") == "Open menu" } }

  # The keyboard: Tab reaches the menu button from the mark, Enter opens and
  # closes the panel.
  js(%(void document.querySelector(#{toggle.to_json}).scrollIntoView({block: "center"})))
  wait(0.2)
  focus mark
  press "Tab"
  expect("Tab from the mark reaches the menu button") { poll.call { focused.call(toggle) } }
  press "Enter"
  expect("Enter on the menu button opens the panel") { poll.call { open.call } }
  expect("focus stays on the menu button") { focused.call(toggle) }
  press "Enter"
  expect("Enter again closes it") { poll.call { closed.call } }
else
  # From md up: the links and the buttons.
  expect("the menu button and its panel are hidden") { !visible?(toggle) && !visible?(menu) }
  expect("the bar shows the four links, to the sections' anchors") do
    shown.call("#{bar} nav a") == names &&
      js("Array.from(document.querySelectorAll(#{"#{bar} nav a".to_json})).map((link) => link.getAttribute('href'))") == anchors
  end
  expect("the links are 14px at weight 500, 32px apart") do
    gaps = js("(() => { const links = Array.from(document.querySelectorAll(#{"#{bar} nav a".to_json})).map((link) => link.getBoundingClientRect()); " \
              "return links.slice(1).map((box, index) => box.left - links[index].right); })()")
    look.call("#{bar} nav a")["font"][0] == "14px" && look.call("#{bar} nav a")["font"][2] == "500" && gaps.all? { (_1 - 32).abs < 0.5 }
  end
  expect("the bar shows Sign in and Start free trial") { shown.call("#{bar} > div [data-slot=\"button\"]") == words }
  expect("the bar's buttons are 36px high, the neutral on the card and the default in the main fill, 12px apart") do
    first, second = js("Array.from(document.querySelectorAll(#{"#{bar} > div [data-slot=\"button\"]".to_json})).map((button) => { " \
                       "const box = button.getBoundingClientRect(); const style = getComputedStyle(button); " \
                       "return [box.left, box.right, box.height, style.backgroundColor]; })")
    first[2].round == 36 && second[2].round == 36 && first[3] == card && second[3] == main && (second[0] - first[1] - 12).abs < 0.5
  end
  expect("a link at rest is not underlined") { look.call("#{bar} nav a")["decoration"][0] == "none" }
  hover "#{bar} nav a"
  expect("a hovered link is underlined, 2px thick and 4px below") do
    poll.call { look.call("#{bar} nav a")["decoration"] == [ "underline", "2px", "4px" ] }
  end
end
