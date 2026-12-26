# frozen_string_literal: true

# The questions open one at a time and close again on their own trigger,
# by pointer and by keyboard, and the contact card keeps the original's
# frame: a 2px ink border, a 5px corner and the hard 4px shadow in the ink.
# Every state that follows an event is polled to a deadline.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      return {
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, overflow: style.overflowX,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        font: [style.fontSize, style.lineHeight, style.fontWeight]
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector("#faq").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
expanded = lambda do |index|
  js(%(document.querySelectorAll('#faq [data-slot="accordion-trigger"]')[#{index}].getAttribute("aria-expanded") === "true"))
end
answer_shown = lambda do |index|
  js(<<~JS)
    (() => {
      const panel = document.querySelectorAll('#faq [data-slot="accordion-content"]')[#{index}];
      const box = panel.getBoundingClientRect();
      return box.height > 20 && getComputedStyle(panel).visibility !== "hidden" && !panel.hidden;
    })()
  JS
end
trigger = ->(index) { %(#faq [data-slot="accordion-item"]:nth-of-type(#{index + 1}) [data-slot="accordion-trigger"]) }
card = "#faq .neobrutalism-saas-faq-fill-background"

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "var(--neobrutalism-background, light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86)))")

expect("five questions are on the page, all closed at first") do
  count('#faq [data-slot="accordion-trigger"]') == 5 && (0..4).none? { expanded.call(_1) }
end

js(%(document.querySelector(#{trigger.call(1).to_json}).scrollIntoView({block: "center"})))
wait(0.2)
click trigger.call(1)
expect("a click on the second question opens it and shows its answer") do
  poll.call { expanded.call(1) && answer_shown.call(1) }
end
expect("the answer is 16px on a 24px line") do
  poll.call { look.call('#faq [data-slot="accordion-item"]:nth-of-type(2) [data-slot="accordion-content"]')["font"].first(2) == %w[16px 24px] }
end
expect("the answer's own words are on the page") do
  text("#faq").include?("Starter is free forever for up to 10 members")
end

click trigger.call(0)
expect("opening the first closes the second: one at a time") do
  poll.call { expanded.call(0) && !expanded.call(1) }
end
click trigger.call(0)
expect("a click on the open question closes it again") { poll.call { !expanded.call(0) } }

focus trigger.call(2)
press "Enter"
expect("Enter on a focused trigger opens it") { poll.call { expanded.call(2) && answer_shown.call(2) } }
press "Enter"
expect("Enter again closes it") { poll.call { !expanded.call(2) } }
press "Space"
expect("Space opens it too") { poll.call { expanded.call(2) } }
press "Space"
expect("and closes it") { poll.call { !expanded.call(2) } }

now = look.call(card)
expect("the contact card is the page tint") { now["background"] == tint && now["color"] == ink }
expect("the card's border is 2px of ink on every side, 5px corners, overflow clipped") do
  now["widths"] == %w[2px 2px 2px 2px] && now["colors"].uniq == [ ink ] && now["corners"] == %w[5px 5px 5px 5px] && now["overflow"] == "hidden"
end
expect("the card's shadow is the ink 4px down and to the right, with no blur") do
  now["shadow"].end_with?("4px 4px 0px 0px") && now["shadow"].start_with?(ink)
end
expect("the star is red and cut off by the card: it sits inside it and paints a 2px ink outline") do
  js(<<~JS)
    (() => {
      const star = document.querySelector("#{card} svg");
      const path = star.querySelector("path");
      const style = getComputedStyle(path);
      return getComputedStyle(star).color === "rgb(255, 77, 80)" && style.strokeWidth === "2px" && style.vectorEffect === "non-scaling-stroke";
    })()
  JS
end
expect("Chat with us is a neutral button on the card's surface with the original's hard shadow") do
  button = look.call("#{card} [data-slot=\"button\"]")
  button["shadow"].end_with?("4px 4px 0px 0px") && button["widths"] == %w[2px 2px 2px 2px]
end
