# frozen_string_literal: true

# The restyle is held by what the browser computes: a label is 14px on a
# 14px line at weight 700 in the page's text colour; the label of a disabled
# checkbox is at 0.7 with a not-allowed cursor; a click on the enabled
# label checks its checkbox. Every state that follows an event is polled to a
# deadline.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const label = document.querySelector('label[for=#{id}]');
      const style = getComputedStyle(label);
      return {
        font: [style.fontSize, style.lineHeight, style.fontWeight],
        color: style.color, opacity: style.opacity, cursor: style.cursor,
        transform: style.textTransform, spacing: style.letterSpacing
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-label").append(probe);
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

ink = token.call("color", "var(--foreground)")
enabled = look.call("neobrutalism-label-terms")
expect("a label is 14px on a 14px line at weight 700, no case change and no spacing") do
  enabled["font"] == [ "14px", "14px", "700" ] && enabled["transform"] == "none" && enabled["spacing"] == "normal"
end
expect("it is in the page's text colour at full strength") do
  enabled["color"] == ink && enabled["opacity"] == "1"
end

disabled = look.call("neobrutalism-label-disabled")
expect("the label of a disabled checkbox is at 0.7 with a not-allowed cursor") do
  poll.call { (now = look.call("neobrutalism-label-disabled"))["opacity"] == "0.7" && now["cursor"] == "not-allowed" }
end
expect("its type is the same as the enabled label's") do
  disabled["font"] == enabled["font"] && disabled["color"] == ink
end

click 'label[for="neobrutalism-label-terms"]'
expect("clicking the enabled label checks its checkbox") do
  poll.call { attr("#neobrutalism-label-terms", "aria-checked") == "true" }
end

js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the label follows the page's light text colour") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call("neobrutalism-label-terms")["color"] == dark_ink
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
