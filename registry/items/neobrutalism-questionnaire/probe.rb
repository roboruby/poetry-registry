# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: a chosen single answer takes the page tint and an ink dot
# in an emptied circle, its letter key moves the choice, Next shows the
# second question, where a chosen multiple answer fills its square with the
# main blue and a black check; Next and Previous wear the neobrutalism
# button's fill, border and hard shadow and slide onto it on hover; keyboard
# focus rings a row in the ink; a required free answer left empty shows the
# original's red error and holds the step; the step drives the progress bar
# above the controlled questions; a disabled row shows no key; and in dark
# the ink follows the page's text. Every state that follows an event is
# polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      if (!element) return null;
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        display: style.display, hidden: element.hidden,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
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
      document.querySelector(".neobrutalism-questionnaire").append(probe);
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
bordered = lambda do |now, width, color|
  now["widths"].uniq == [ width ] && now["colors"].uniq == [ color ]
end

# The demo has no server: every submit is held back.
js(%((document.addEventListener("submit", (event) => event.preventDefault(), true), true)))

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")
shadow = "#{ink} 4px 4px 0px 0px"

default = "#questionnaire-neobrutalism-default"
choice = ->(root, value) { %(#{root} [data-slot="questionnaire-choice"]:has(input[value="#{value}"])) }
part = ->(root, value, slot) { %(#{choice.call(root, value)} [data-slot="questionnaire-choice-#{slot}"]) }

# At rest: a row on the card's surface with a 2px ink border and a 5px corner.
rest = look.call(choice.call(default, "next"))
expect("a row rests on the card's surface with a 2px ink border, a 5px corner and no shadow") do
  rest["background"] == card && bordered.call(rest, "2px", ink) && rest["corners"].uniq == [ "5px" ] && rest["shadow"] == "none"
end
expect("its indicator is a 16px ink-ringed circle on the card's surface, its key a 20px ink-ringed circle") do
  indicator = look.call(part.call(default, "next", "indicator"))
  chip = look.call(part.call(default, "next", "shortcut"))
  indicator.values_at("width", "height").map(&:round) == [ 16, 16 ] && bordered.call(indicator, "2px", ink) &&
    indicator["background"] == card && chip.values_at("width", "height").map(&:round) == [ 20, 20 ] &&
    bordered.call(chip, "2px", ink) && chip["font"][0] == "12px"
end

# Keyboard: Tab from the top of the page reaches the first answer of the
# first question, and its row takes the ring.
press "Tab"
expect("Tab reaches the first answer and rings its row in 2px of ink, 2px off") do
  poll.call do
    attr(":focus", "value") == "next" && look.call(choice.call(default, "next"))["outline"] == [ "solid", "2px", "2px", ink ] &&
      look.call(choice.call(default, "next"))["shadow"] == "none"
  end
end
js(%((document.activeElement.blur(), true)))
expect("without focus the row has no ring") do
  poll.call { look.call(choice.call(default, "next"))["outline"][1] == "0px" }
end
next_button = %(#{default} [data-slot="questionnaire-next"])
expect("Next is the main blue with black words, a 2px ink border, a 5px corner and the hard 4px shadow, 36px high") do
  now = look.call(next_button)
  now["background"] == blue && now["color"] == black && bordered.call(now, "2px", ink) && now["corners"].uniq == [ "5px" ] &&
    now["shadow"] == shadow && now["height"] == 36
end

# A click chooses the first answer.
click choice.call(default, "next")
expect("a click chooses the row: the page tint, the circle emptied round an 8px ink dot, the key in the tint") do
  poll.call do
    now = look.call(choice.call(default, "next"))
    indicator = look.call(part.call(default, "next", "indicator"))
    dot = look.call(part.call(default, "next", "indicator-dot"))
    chip = look.call(part.call(default, "next", "shortcut"))
    attr(choice.call(default, "next"), "data-checked") && now["background"] == tint &&
      indicator["background"] == "rgba(0, 0, 0, 0)" && dot["width"] == 8 && dot["background"] == ink && chip["background"] == tint
  end
end
expect("the row under the pointer stays on the card's surface") do
  hover choice.call(default, "astro")
  poll.call { look.call(choice.call(default, "astro"))["background"] == card }
end

# The letter key moves the choice.
press "b"
expect("B chooses the second row and clears the first") do
  poll.call do
    attr(choice.call(default, "vite"), "data-checked") && look.call(choice.call(default, "vite"))["background"] == tint &&
      look.call(choice.call(default, "next"))["background"] == card
  end
end
expect("the key's choice takes focus, and its row the 2px ink ring 2px off it") do
  poll.call do
    attr(":focus", "value") == "vite" && look.call(choice.call(default, "vite"))["outline"] == [ "solid", "2px", "2px", ink ] &&
      look.call(choice.call(default, "next"))["outline"][1] == "0px"
  end
end

# Hover on Next: the slide onto the shadow.
hover next_button
expect("hovered, Next slides 4px onto its shadow") do
  poll.call { (now = look.call(next_button)) && now["translate"] == "4px 4px" && now["shadow"] == "none" }
end

click next_button
expect("Next shows the second question") do
  poll.call do
    attr(%(#{default} [data-slot="questionnaire-item"][data-name="features"]), "data-active") &&
      text(%(#{default} [data-slot="questionnaire-progress"])) == "Question 2 of 3"
  end
end
expect("Previous and Skip show as the neutral on the card's surface with the same border and shadow") do
  poll.call do
    %w[previous skip].all? do |slot|
      now = look.call(%(#{default} [data-slot="questionnaire-#{slot}"]))
      now && !now["hidden"] && now["background"] == card && now["color"] == ink && bordered.call(now, "2px", ink) &&
        now["shadow"] == shadow && now["height"] == 36
    end
  end
end
click choice.call(default, "docs")
expect("a chosen multiple answer fills its 5px-cornered square with the main blue round a black 14px check") do
  poll.call do
    indicator = look.call(part.call(default, "docs", "indicator"))
    check = look.call(part.call(default, "docs", "indicator-check"))
    indicator["background"] == blue && indicator["corners"].uniq == [ "5px" ] && bordered.call(indicator, "2px", ink) &&
      check["display"] != "none" && check["height"].round == 14 && check["color"] == black &&
      look.call(choice.call(default, "docs"))["background"] == tint
  end
end

# Validation: Next with the required name empty.
validation = "#questionnaire-neobrutalism-validation"
click %(#{validation} [data-slot="questionnaire-next"])
expect("Next with the name empty shows the error in the original's red, 8px under the field, and stays on step 1") do
  poll.call do
    error = look.call(%(#{validation} [data-slot="questionnaire-item"][data-name="name"] [data-slot="questionnaire-error"]))
    error && !error["hidden"] && error["color"] == red && error["font"] == [ "14px", "20px", "500" ] &&
      js(%(getComputedStyle(document.querySelector('#{validation} [data-name="name"] [data-slot="questionnaire-error"]')).marginTop)) == "8px" &&
      attr(%(#{validation} [data-slot="questionnaire-item"][data-name="name"]), "data-active") &&
      text(%(#{validation} [data-slot="questionnaire-progress"])) == "Question 1 of 2"
  end
end
expect("the invalid field keeps its 2px ink border on the card's surface and takes the ink ring") do
  poll.call do
    field = look.call(%(#{validation} [data-slot="questionnaire-input"]))
    bordered.call(field, "2px", ink) && field["background"] == card && field["height"] == 40 &&
      field["outline"] == [ "solid", "2px", "2px", ink ] && field["shadow"] == "none"
  end
end
type "Ada"
click %(#{validation} [data-slot="questionnaire-next"])
expect("with a name typed, Next shows the second question") do
  poll.call { text(%(#{validation} [data-slot="questionnaire-progress"])) == "Question 2 of 2" }
end

# Controlled: the step drives the bar above the questions.
controlled = "#questionnaire-neobrutalism-controlled"
bar = lambda do
  js(<<~JS)
    (() => {
      const track = document.querySelector(#{"#{controlled} [data-slot=\"progress-track\"]".to_json});
      const fill = track.querySelector('[data-slot="progress-indicator"]');
      return fill.getBoundingClientRect().width / track.clientWidth;
    })()
  JS
end
expect("the controlled bar starts a third full under Step 1 of 3") do
  (bar.call - (1 / 3.0)).abs < 0.01 && text(%(#{controlled} [data-slot="questionnaire-progress"])) == "Step 1 of 3"
end
click choice.call(controlled, "designer")
click %(#{controlled} [data-slot="questionnaire-next"])
expect("Next moves it to two thirds under Step 2 of 3") do
  poll.call { (bar.call - (2 / 3.0)).abs < 0.01 && text(%(#{controlled} [data-slot="questionnaire-progress"])) == "Step 2 of 3" }
end

# Single step: the chosen row on load, and a disabled row with no key.
single = "#questionnaire-neobrutalism-single-step"
expect("the answer chosen on load is in the tint; the disabled row shows no key and is at half strength") do
  look.call(choice.call(single, "tabs"))["background"] == tint &&
    look.call(part.call(single, "both", "shortcut"))["display"] == "none" &&
    js(%(getComputedStyle(document.querySelector(#{choice.call(single, "both").to_json})).opacity)) == "0.5"
end

# Dark: the ink follows the page's text, the chosen row turns navy, the blue stays.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border and the dot are the page's light text, the chosen row the navy tint") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
    now = look.call(choice.call(single, "tabs"))
    dot = look.call(part.call(single, "tabs", "indicator-dot"))
    dark_ink != ink && dark_tint != tint && bordered.call(now, "2px", dark_ink) && now["background"] == dark_tint &&
      dot["background"] == dark_ink
  end
end
expect("and the checked square keeps the main blue and its black check") do
  indicator = look.call(part.call(default, "docs", "indicator"))
  check = look.call(part.call(default, "docs", "indicator-check"))
  indicator["background"] == blue && check["color"] == black
end
js(%((document.documentElement.classList.remove("dark"), true)))
