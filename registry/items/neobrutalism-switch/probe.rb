# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the pointer
# and the keyboard: the default track is 48px by 24px with a 2px ink border
# and the card's surface; its thumb is a white 16px circle with a 2px ink
# border, 4px in; a click fills the track with the main blue and slides the
# thumb 20px, Space toggles it back; a switch on at load is filled; the
# small track is 36px by 20px with a 12px thumb; Tab shows a 2px ink ring,
# 2px off; a disabled switch takes no click; and in dark the border follows
# the page's text while the thumb stays white. Every state that follows an
# event is polled to a deadline.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const track = document.getElementById(#{id.to_json});
      const thumb = track.querySelector('[data-slot="switch-thumb"]');
      const style = getComputedStyle(track);
      const thumbStyle = getComputedStyle(thumb);
      const rect = track.getBoundingClientRect();
      const thumbRect = thumb.getBoundingClientRect();
      return {
        width: rect.width, height: rect.height, radius: style.borderTopLeftRadius,
        border: [style.borderTopWidth, style.borderTopStyle, style.borderTopColor],
        background: style.backgroundColor, opacity: style.opacity, cursor: style.cursor,
        shadow: style.boxShadow, outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor],
        checked: track.getAttribute("aria-checked"),
        thumbSize: [thumbRect.width, thumbRect.height], thumbBackground: thumbStyle.backgroundColor,
        thumbBorder: [thumbStyle.borderTopWidth, thumbStyle.borderTopColor], thumbRadius: thumbStyle.borderTopLeftRadius,
        thumbShadow: thumbStyle.boxShadow, offset: thumbRect.left - rect.left
      };
    })()
  JS
end
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-switch").append(probe);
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

plain = "neobrutalism-switch-plain"
ink = token.call("color", "var(--foreground)")
card = token.call("color", "var(--card)")
blue = "rgb(82, 148, 255)"
white = token.call("color", "oklch(100% 0 0)")

rest = look.call(plain)
expect("the default track is 48px by 24px, round, with a 2px ink border and the card's surface") do
  rest.values_at("width", "height") == [ 48, 24 ] && rest["border"] == [ "2px", "solid", ink ] &&
    rest["background"] == card && rest["shadow"] == "none" && rest["radius"].to_f >= 12
end
expect("its thumb is a white 16px circle with a 2px ink border, 4px in from the track's edge border") do
  rest["thumbSize"] == [ 16, 16 ] && rest["thumbBackground"] == white && rest["thumbBorder"] == [ "2px", ink ] &&
    rest["thumbRadius"].to_f >= 8 && rest["thumbShadow"] == "none" && rest["offset"] == 6
end

# Keyboard focus: Tab from the top of the page reaches the first switch.
js(%((window.scrollTo(0, 0), true)))
press "Tab"
expect("Tab reaches the first switch") { poll.call { js("document.activeElement.id") == plain } }
expect("its ring is 2px solid in the ink, 2px off the track") do
  poll.call { look.call(plain)["outline"] == [ "solid", "2px", "2px", ink ] && look.call(plain)["shadow"] == "none" }
end
js(%((document.activeElement.blur(), true)))

# A click turns it on: the main fill, the thumb 20px further along.
click "##{plain}"
expect("a click fills the track with the main blue and slides the thumb 20px") do
  poll.call do
    now = look.call(plain)
    now["checked"] == "true" && now["background"] == blue && now["offset"] == 26 && now["thumbBackground"] == white
  end
end

# Space on the focused switch toggles it back.
focus "##{plain}"
press "Space"
expect("Space turns it off again") do
  poll.call do
    now = look.call(plain)
    now["checked"] == "false" && now["background"] == card && now["offset"] == 6
  end
end
js(%((document.activeElement.blur(), true)))

# On at load.
on = look.call("neobrutalism-switch-card-notifications")
expect("a switch on at load has the main fill and its thumb slid across") do
  on["checked"] == "true" && on["background"] == blue && on["offset"] == 26 && on["border"] == [ "2px", "solid", ink ]
end

# Small.
small = look.call("neobrutalism-switch-small")
expect("the small track is 36px by 20px with a 12px thumb") do
  small.values_at("width", "height") == [ 36, 20 ] && small["thumbSize"] == [ 12, 12 ]
end
click "#neobrutalism-switch-small"
expect("and its thumb slides 16px when on") do
  poll.call { (now = look.call("neobrutalism-switch-small")) && now["checked"] == "true" && now["offset"] == 18 }
end

# Disabled.
disabled = look.call("neobrutalism-switch-disabled")
expect("a disabled switch is at half strength with a not-allowed cursor") do
  disabled["opacity"] == "0.5" && disabled["cursor"] == "not-allowed"
end
click "#neobrutalism-switch-disabled"
wait 0.3
expect("clicking it changes nothing") do
  now = look.call("neobrutalism-switch-disabled")
  now["checked"] == disabled["checked"] && now["background"] == disabled["background"] && now["offset"] == disabled["offset"]
end

# Invalid keeps the ink border.
expect("an invalid switch keeps its ink border and its shadowless look") do
  now = look.call("neobrutalism-switch-invalid")
  now["border"] == [ "2px", "solid", ink ] && now["shadow"] == "none"
end

# Dark: the border follows the page's text; the thumb stays white.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the border turns light, the thumb stays white and the fill stays blue when on") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(plain)
    lit = look.call("neobrutalism-switch-card-notifications")
    dark_ink != ink && now["border"][2] == dark_ink && now["thumbBackground"] == white &&
      now["thumbBorder"][1] == dark_ink && lit["background"] == blue
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
