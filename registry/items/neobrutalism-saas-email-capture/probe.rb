# frozen_string_literal: true

# The form is held by what the browser computes: the field is an email field
# named by its label and placeholder, the default button is the main blue with
# a 2px ink border and a 4px shadow, the neutral one the white surface, the
# thank-you line is the green status in black, and the form posts the address
# to its url. In dark the ink and the white surfaces follow the page.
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
        direction: style.flexDirection, gap: style.columnGap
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
      document.body.append(probe);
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

form = "#neobrutalism-saas-email-capture-default"
neutral = "#neobrutalism-saas-email-capture-neutral"
line = "#neobrutalism-saas-email-capture-line"
field = "#{form} input[type=email]"
button = "#{form} button"
neutral_button = "#{neutral} button"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
green = "rgb(5, 225, 122)"
blue = "rgb(82, 148, 255)"
black = token.call("color", "oklch(0% 0 0)")

expect("the field is a required email field named by its label and placeholder") do
  id = attr(field, "id")
  attr(field, "type") == "email" && attr(field, "required") && attr(field, "placeholder") == "Work email" &&
    attr(field, "name") == "email" && !id.to_s.empty? &&
    attr("#{form} label", "for") == id && text("#{form} label").strip == "Work email"
end
expect("the two forms' fields have their own ids") do
  attr(field, "id") != attr("#{neutral} input[type=email]", "id")
end
expect("the default form and its button are 44px high") do
  now = look.call(field)
  now["height"] == 44 && look.call(button)["height"] == 44
end
expect("the field is on the card with a 2px ink border and a 5px corner") do
  now = look.call(field)
  now["background"] == card && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ]
end
expect("the default button is the main blue in black with a 2px ink border and a 4px shadow") do
  now = look.call(button)
  now["background"] == blue && now["color"] == black && now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] &&
    now["shadow"] == "#{ink} 4px 4px 0px 0px" && now["corners"].uniq == [ "5px" ] && now["font"] == [ "14px", "20px", "500" ]
end
expect("the neutral button is the white surface in the page's text") do
  now = look.call(neutral_button)
  now["background"] == card && now["color"] == ink && now["height"] == 44 && now["shadow"] == "#{ink} 4px 4px 0px 0px"
end
expect("the neutral form is a row and says Get started") do
  look.call(neutral)["direction"] == "row" && text(neutral_button).strip == "Get started"
end
expect("the thank-you line is a status, green with black text, a 2px ink border, a 4px shadow, 44px high") do
  now = look.call(line)
  attr(line, "role") == "status" && now["background"] == green && now["color"] == black && now["widths"] == %w[2px 2px 2px 2px] &&
    now["colors"].uniq == [ ink ] && now["shadow"] == "#{ink} 4px 4px 0px 0px" && now["height"] == 44 &&
    now["corners"].uniq == [ "5px" ] && now["font"] == [ "14px", "20px", "700" ] && now["padding"] == "0px 16px" && now["gap"] == "8px"
end
expect("the line says it") { text(line).strip == "You're on the list. Check your inbox." }
expect("the line hugs its words, not the frame") { look.call(line)["width"] < 340 }

# Submit held back: the address is typed and the form posts it.
js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
js(%((() => { window.__posted = null; document.addEventListener("submit", (event) => { window.__posted = { action: event.target.getAttribute("action"), method: event.target.method, email: new FormData(event.target).get("email") }; }, true); return true; })()))
click field
type "ada@example.com"
click button
expect("the default form's button posts the address to its url") do
  poll.call do
    posted = js("window.__posted")
    posted && posted["action"] == "#" && posted["method"] == "post" && posted["email"] == "ada@example.com"
  end
end

# In dark the ink and the white surfaces follow the page; the fills do not.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the field and the neutral button turn to the dark card with light ink") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_card = token.call("background-color", "var(--card)")
    field_now = look.call(field)
    neutral_now = look.call(neutral_button)
    dark_ink != ink && field_now["background"] == dark_card && field_now["colors"].uniq == [ dark_ink ] &&
      neutral_now["background"] == dark_card && neutral_now["color"] == dark_ink
  end
end
expect("and the default button and the line keep their fills with black text") do
  poll.call do
    now = look.call(button)
    seen = look.call(line)
    now["background"] == blue && now["color"] == black && seen["background"] == green && seen["color"] == black &&
      seen["colors"].uniq == [ token.call("color", "var(--foreground)") ]
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
