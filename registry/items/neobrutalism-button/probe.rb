# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: the default is the bright fill with a 2px ink
# border, a 5px corner and a hard 4px shadow, 40px high; hovering it slides
# it onto its shadow, reverse lifts onto one, no shadow stays put; a
# disabled button takes no click; keyboard focus draws a 2px outline in the
# ink, 2px off; and in dark the ink follows the page's text while the fill
# stays. Every state that follows an event is polled to a deadline.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const button = document.getElementById(#{id.to_json});
      const style = getComputedStyle(button);
      const box = button.getBoundingClientRect();
      const frame = button.parentElement.getBoundingClientRect();
      return {
        x: box.left - frame.left, y: box.top - frame.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color,
        border: [style.borderTopStyle, style.borderTopWidth, style.borderTopColor],
        radius: style.borderTopLeftRadius, shadow: style.boxShadow, translate: style.translate,
        padding: style.padding, gap: style.columnGap, font: [style.fontSize, style.lineHeight, style.fontWeight],
        opacity: style.opacity, pointer: style.pointerEvents,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        transition: [style.transitionProperty, style.transitionDuration, style.transitionTimingFunction]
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
      document.querySelector(".neobrutalism-button").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or two seconds pass.
poll = lambda do |&check|
  deadline = Time.now + 2
  until check.call
    return false if Time.now > deadline

    sleep 0.05
  end
  true
end
# Whether a button sits dx and dy from where it was, to a hundredth of a pixel.
moved = lambda do |now, before, dx, dy|
  (now["x"] - before["x"] - dx).abs < 0.01 && (now["y"] - before["y"] - dy).abs < 0.01
end
icon_size = lambda do |id|
  js(%((() => { const box = document.querySelector("##{id} svg").getBoundingClientRect(); return [box.width, box.height]; })()))
end

main = look.call("neobrutalism-button-default")
ink = token.call("color", "var(--foreground)")
expect("the default's fill is the original's blue, its words black") do
  main["background"] == "rgb(82, 148, 255)" && main["color"] == token.call("color", "oklch(0% 0 0)")
end
expect("it has a 2px solid border in the ink and a 5px corner") do
  main["border"] == [ "solid", "2px", ink ] && main["radius"] == "5px"
end
expect("its shadow is a hard 4px by 4px in the ink") do
  main["shadow"] == token.call("box-shadow", "4px 4px 0 0 var(--foreground)")
end
expect("it is 40px high, padded 8px by 16px, its words 14px on 20px at weight 500") do
  main["height"] == 40 && main["padding"] == "8px 16px" && main["font"] == [ "14px", "20px", "500" ]
end
expect("every property moves over 150ms on the original's curve, at once with motion reduced") do
  reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
  main["transition"] == [ "all", reduced ? "0s" : "0.15s", "cubic-bezier(0.4, 0, 0.2, 1)" ]
end

neutral = look.call("neobrutalism-button-neutral")
expect("the neutral is the card's surface with the page's text, the same border and shadow") do
  neutral["background"] == token.call("background-color", "var(--card)") && neutral["color"] == ink &&
    neutral["border"] == main["border"] && neutral["shadow"] == main["shadow"]
end
expect("no shadow and reverse rest flat on the main fill") do
  %w[neobrutalism-button-no-shadow neobrutalism-button-reverse].all? do |id|
    resting = look.call(id)
    resting["shadow"] == "none" && resting["background"] == main["background"] && resting["border"] == main["border"]
  end
end

# The size ladder: 32, 36, 40 and 44px, each icon button a square of its row's height.
expect("the text sizes are 32, 36, 40 and 44px high") do
  %w[xs sm md lg].map { look.call("neobrutalism-button-#{_1}")["height"] } == [ 32, 36, 40, 44 ]
end
expect("the icon buttons are 32, 36, 40 and 44px squares") do
  %w[icon-xs icon-sm icon icon-lg].map { look.call("neobrutalism-button-#{_1}").values_at("width", "height") } ==
    [ [ 32, 32 ], [ 36, 36 ], [ 40, 40 ], [ 44, 44 ] ]
end
expect("extra small is padded 10px across with 12px words") do
  xs = look.call("neobrutalism-button-xs")
  xs["padding"] == "0px 10px" && xs["font"] == [ "12px", "16px", "500" ] && xs["gap"] == "6px"
end
expect("small is padded 12px across and large 32px") do
  look.call("neobrutalism-button-sm")["padding"] == "0px 12px" && look.call("neobrutalism-button-lg")["padding"] == "0px 32px"
end
expect("icons are 14px at the extra small sizes and 16px elsewhere") do
  icon_size.call("neobrutalism-button-icon-xs") == [ 14, 14 ] && icon_size.call("neobrutalism-button-icon") == [ 16, 16 ] &&
    icon_size.call("neobrutalism-button-send") == [ 16, 16 ]
end
expect("an icon beside the words keeps the default's padding and an 8px gap") do
  send = look.call("neobrutalism-button-send")
  send["padding"] == "8px 16px" && send["gap"] == "8px"
end

# Nothing has focus yet: Tab starts from the top of the page.
press "Tab"
expect("Tab reaches the first button") { poll.call { attr(":focus", "id") == "neobrutalism-button-default" } }
expect("its outline is 2px solid in the ink, 2px off the button") do
  poll.call { look.call("neobrutalism-button-default")["outline"] == [ "solid", "2px", "2px", ink ] }
end
js(%((document.activeElement.blur(), true)))

# Hover: the default slides onto its shadow and drops it.
hover "#neobrutalism-button-default"
expect("hovering the default moves it 4px right and 4px down and drops its shadow") do
  poll.call do
    now = look.call("neobrutalism-button-default")
    moved.call(now, main, 4, 4) && now["shadow"] == "none"
  end
end
hover "#neobrutalism-button-neutral"
expect("hovering the neutral does the same") do
  poll.call do
    now = look.call("neobrutalism-button-neutral")
    moved.call(now, neutral, 4, 4) && now["shadow"] == "none"
  end
end
expect("and the default it left returns to rest") do
  poll.call { (now = look.call("neobrutalism-button-default")) && moved.call(now, main, 0, 0) && now["shadow"] == main["shadow"] }
end
reverse = look.call("neobrutalism-button-reverse")
hover "#neobrutalism-button-reverse"
expect("hovering reverse lifts it 4px up and left onto the shadow") do
  poll.call do
    now = look.call("neobrutalism-button-reverse")
    moved.call(now, reverse, -4, -4) && now["shadow"] == main["shadow"]
  end
end
flat = look.call("neobrutalism-button-no-shadow")
hover "#neobrutalism-button-no-shadow"
wait 0.3
expect("hovering no shadow moves nothing and draws no shadow") do
  now = look.call("neobrutalism-button-no-shadow")
  moved.call(now, flat, 0, 0) && now["shadow"] == "none"
end

# A disabled button: half strength, no click, no move.
js(<<~JS)
  (() => {
    window.neobrutalismButtonClicks = { main: 0, disabled: 0 };
    document.getElementById("neobrutalism-button-default").addEventListener("click", () => window.neobrutalismButtonClicks.main++);
    document.getElementById("neobrutalism-button-disabled").addEventListener("click", () => window.neobrutalismButtonClicks.disabled++);
    return true;
  })()
JS
disabled = look.call("neobrutalism-button-disabled")
expect("a disabled button sits at half opacity and takes no pointer") { disabled["opacity"] == "0.5" && disabled["pointer"] == "none" }
click "#neobrutalism-button-disabled"
wait 0.3
expect("clicking it does nothing and it does not move") do
  now = look.call("neobrutalism-button-disabled")
  js("window.neobrutalismButtonClicks.disabled").zero? && moved.call(now, disabled, 0, 0) &&
    now["shadow"] == disabled["shadow"]
end

# A click focuses without the outline; the keyboard draws it.
click "#neobrutalism-button-default"
expect("an enabled button takes its click") { poll.call { js("window.neobrutalismButtonClicks.main") == 1 } }
expect("a click draws no focus outline") { look.call("neobrutalism-button-default")["outline"][0] == "none" }
js(%((document.activeElement.blur(), true)))

# In dark the ink follows the page's text, and the fill and its black words
# stay. The pointer leaves the default first (over the disabled button, which
# takes no pointer), so it rests with its shadow.
hover "#neobrutalism-button-disabled"
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border and shadow take the page's light text colour") do
  poll.call do
    dark = look.call("neobrutalism-button-default")
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && dark["border"] == [ "solid", "2px", dark_ink ] &&
      dark["shadow"] == token.call("box-shadow", "4px 4px 0 0 var(--foreground)")
  end
end
expect("and the fill and its black words are unchanged") do
  dark = look.call("neobrutalism-button-default")
  dark["background"] == main["background"] && dark["color"] == main["color"]
end
expect("the neutral turns to the dark card with the light text") do
  dark = look.call("neobrutalism-button-neutral")
  dark["background"] == token.call("background-color", "var(--card)") && dark["color"] == token.call("color", "var(--foreground)")
end
js(%((document.documentElement.classList.remove("dark"), true)))
