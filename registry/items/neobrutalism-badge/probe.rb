# frozen_string_literal: true

# The restyle is held by what the browser computes: the default is the page
# tint and the neutral the card, both 24px high with a 2px ink border and a
# 5px corner; Tab reaches the linked badge and its focus ring is the ink;
# and in dark the border follows the page's text. Every state that follows
# an event is polled to a deadline.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const badge = document.getElementById(#{id.to_json});
      const style = getComputedStyle(badge);
      const box = badge.getBoundingClientRect();
      return {
        width: box.width, height: box.height, background: style.backgroundColor, color: style.color,
        border: [style.borderTopStyle, style.borderTopWidth, style.borderTopColor],
        radius: style.borderTopLeftRadius, padding: style.padding, gap: style.columnGap,
        font: [style.fontSize, style.lineHeight, style.fontWeight], shadow: style.boxShadow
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
      document.querySelector(".neobrutalism-badge").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
poll = lambda do |&check|
  deadline = Time.now + 2
  until check.call
    return false if Time.now > deadline

    sleep 0.05
  end
  true
end

main = look.call("neobrutalism-badge-default")
neutral = look.call("neobrutalism-badge-neutral")
ink = token.call("color", "var(--foreground)")
expect("the default's fill is the page tint with the page's text") do
  main["background"] == token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))") &&
    main["color"] == ink
end
expect("the neutral's fill is the card with the page's text") do
  neutral["background"] == token.call("background-color", "var(--card)") && neutral["color"] == ink
end
expect("both have a 2px solid ink border, a 5px corner and are 24px high") do
  [ main, neutral ].all? { _1["border"] == [ "solid", "2px", ink ] && _1["radius"] == "5px" && _1["height"] == 24 }
end
expect("the words are 12px on 16px at weight 500, padded 2px by 10px, with no shadow") do
  [ main, neutral ].all? { _1["font"] == [ "12px", "16px", "500" ] && _1["padding"] == "2px 10px" && _1["shadow"] == "none" }
end
expect("an icon beside the words is 12px with a 4px gap") do
  with_icon = look.call("neobrutalism-badge-icon")
  with_icon["gap"] == "4px" && js(%(document.querySelector("#neobrutalism-badge-icon svg").getBoundingClientRect().width)) == 12
end

# Tab to the linked badge: the ring is the ink at half strength, 3px.
focused = -> { js(%(document.activeElement && document.activeElement.id)) }
js(%((document.getElementById("neobrutalism-badge-linked").scrollIntoView({ block: "center" }), true)))
wait 0.3
press "Tab"
poll.call { focused.call == "neobrutalism-badge-linked" }
expect("Tab reaches the linked badge") { poll.call { focused.call == "neobrutalism-badge-linked" } }
expect("its focus ring is 3px in the ink at half strength and its border the ink") do
  poll.call do
    linked = look.call("neobrutalism-badge-linked")
    shadow = linked["shadow"]
    shadow.include?("3px") && shadow.include?("0px 0px 0px 3px") && linked["border"][2] == ink
  end
end

js(%((document.activeElement.blur(), true)))
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border follows the page's light text colour") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark = look.call("neobrutalism-badge-default")
    dark_ink != ink && dark["border"] == [ "solid", "2px", dark_ink ] && dark["color"] == dark_ink
  end
end
expect("the tint turns navy and the neutral the dark card") do
  dark = look.call("neobrutalism-badge-default")
  dark["background"] == token.call("background-color", "oklch(29.12% 0.0633 270.86)") &&
    look.call("neobrutalism-badge-neutral")["background"] == token.call("background-color", "var(--card)")
end
