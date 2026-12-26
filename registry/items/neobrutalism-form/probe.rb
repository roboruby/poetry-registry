# frozen_string_literal: true

# The restyle is held by what the browser computes. In the form the record
# refused, the label and the hint stay in the page's text colour and only
# the error line is red-500 at weight 500; the valid form's label, hint and
# field gap are the same. A held-back submit leaves the page where it is.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      return { color: style.color, font: [style.fontSize, style.lineHeight, style.fontWeight], gap: style.rowGap };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-form").append(probe);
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

js(%(document.addEventListener("submit", (event) => event.preventDefault(), true)))
ink = token.call("color", "var(--foreground)")
red = token.call("color", "oklch(63.7% 0.237 25.331)")

invalid = "#neobrutalism-form-invalid"
label = "#{invalid} [data-slot=field-label]"
hint = "#{invalid} [data-slot=field-description]"
error = "#{invalid} [data-slot=field-error]"
expect("the invalid field is marked invalid and shows its message") do
  attr("#{invalid} [data-slot=field]", "data-invalid") == "true" && text(error) == "Username must be at least 2 characters."
end
expect("its label stays in the ink, 14px on a 14px line at weight 700") do
  now = look.call(label)
  now["color"] == ink && now["font"] == [ "14px", "14px", "700" ]
end
expect("its hint is in the ink too, 14px on 20px at weight 500") do
  now = look.call(hint)
  now["color"] == ink && now["font"] == [ "14px", "20px", "500" ]
end
expect("its error line is red-500, 14px at weight 500") do
  now = look.call(error)
  now["color"] == red && now["font"][0] == "14px" && now["font"][2] == "500"
end
expect("the field is a column with an 8px gap") do
  look.call("#{invalid} [data-slot=field]")["gap"] == "8px"
end
expect("the valid form's label is the same ink") do
  look.call("#neobrutalism-form-default [data-slot=field-label]")["color"] == ink
end

click "#neobrutalism-form-invalid button[type=submit]"
expect("a held-back submit leaves the error where it was") do
  poll.call { text(error) == "Username must be at least 2 characters." }
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the label follows the light text colour and the error stays red") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call(label)["color"] == dark_ink && look.call(error)["color"] == red
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
