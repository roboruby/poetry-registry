# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by the
# pointer and the keyboard: each of the original's four variants is its
# fill (the main blue, the card, the page tint, black) inside a 2px ink
# border with 5px corners and no shadow, padded 10px by 12px with 14px words
# at weight 500, at most 80% of its row; the reactions are round pills on
# the card with the same border, three quarters off their bubble's edge;
# hovering a quick reply changes its fill; Tab reaches the button and draws
# a 2px outline of ink 2px off it; and in dark the ink follows the page's
# text while the blue and black fills stay. Every state that follows an
# event is polled to a deadline.
look = lambda do |id, part = "bubble-content"|
  selector = %(##{id} > [data-slot="#{part}"])
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const root = document.getElementById(#{id.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      const bubble = root.getBoundingClientRect();
      const row = root.parentElement.getBoundingClientRect();
      return {
        top: box.top, bottom: box.bottom, left: box.left, right: box.right, width: box.width, height: box.height,
        bubble: { top: bubble.top, bottom: bubble.bottom, left: bubble.left, right: bubble.right, width: bubble.width },
        row: row.width, gap: getComputedStyle(root).rowGap,
        background: style.backgroundColor, color: style.color,
        border: [style.borderTopStyle, style.borderTopWidth, style.borderTopColor],
        radius: style.borderTopLeftRadius, shadow: style.boxShadow, padding: style.padding,
        font: [style.fontSize, style.lineHeight, style.fontWeight],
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
      document.querySelector(".neobrutalism-bubble").append(probe);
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
near = ->(a, b) { (a - b).abs < 0.5 }

main = "hsl(217 100% 66%)"
tint = "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))"
ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
fills = {
  "default" => [ token.call("background-color", main), token.call("color", "oklch(0% 0 0)") ],
  "secondary" => [ card, ink ],
  "muted" => [ token.call("background-color", tint), ink ],
  "destructive" => [ token.call("background-color", "oklch(0% 0 0)"), token.call("color", "oklch(100% 0 0)") ]
}

fills.each do |variant, (fill, words)|
  expect("the #{variant} bubble is its fill with its words") do
    poll.call do
      now = look.call("neobrutalism-bubble-#{variant}")
      now["background"] == fill && now["color"] == words
    end
  end
  expect("the #{variant} bubble has a 2px solid ink border, a 5px corner and no shadow") do
    now = look.call("neobrutalism-bubble-#{variant}")
    now["border"] == [ "solid", "2px", ink ] && now["radius"] == "5px" && now["shadow"] == "none"
  end
  expect("the #{variant} bubble is padded 10px by 12px, its words 14px on 20px at weight 500") do
    now = look.call("neobrutalism-bubble-#{variant}")
    now["padding"] == "10px 12px" && now["font"] == [ "14px", "20px", "500" ]
  end
end
expect("the main blue is the original's") { fills["default"][0] == "rgb(82, 148, 255)" }

received = look.call("neobrutalism-bubble-received")
expect("a bubble that wraps is 80% of its row, a column 4px apart") do
  near.call(received["bubble"]["width"], received["row"] * 0.8) && received["gap"] == "4px"
end
expect("a one-line bubble is 44px high and a two-line one 64px") do
  look.call("neobrutalism-bubble-default")["height"] == 44 && received["height"] == 64
end
sent = look.call("neobrutalism-bubble-sent")
expect("align end hugs the far side of the row") { sent["bubble"]["right"] > received["bubble"]["right"] }

# The reactions: round pills on the card, 24px high, hanging 18px off the edge.
hearts = look.call("neobrutalism-bubble-hearts", "bubble-reactions")
thumbs = look.call("neobrutalism-bubble-thumbs", "bubble-reactions")
expect("a reactions pill is round, on the card, with the page's text and a 2px ink border") do
  [ hearts, thumbs ].all? do |pill|
    pill["radius"] == "9999px" && pill["background"] == card && pill["color"] == ink &&
      pill["border"] == [ "solid", "2px", ink ] && pill["shadow"] == "none"
  end
end
expect("it is 24px high, padded 2px by 6px") do
  [ hearts, thumbs ].all? { |pill| pill["height"] == 24 && pill["padding"] == "2px 6px" }
end
expect("the hearts hang three quarters below their bubble, 12px in from its start") do
  near.call(hearts["bottom"] - hearts["bubble"]["bottom"], 18) && hearts["top"] < hearts["bubble"]["bottom"] &&
    near.call(hearts["left"] - hearts["bubble"]["left"], 12)
end
expect("the thumbs hang three quarters above their bubble, 12px in from its end") do
  near.call(thumbs["bubble"]["top"] - thumbs["top"], 18) && thumbs["bottom"] > thumbs["bubble"]["top"] &&
    near.call(thumbs["bubble"]["right"] - thumbs["right"], 12)
end

# The quick replies.
button = "neobrutalism-bubble-reply-button"
link = "neobrutalism-bubble-reply-link"
expect("the quick replies are a button and a link") do
  js(%(document.querySelector("##{button} > [data-slot=bubble-content]").tagName)) == "BUTTON" &&
    js(%(document.querySelector("##{link} > [data-slot=bubble-content]").tagName)) == "A"
end
expect("a quick reply's fill and words move over 150ms on the original's curve, at once with motion reduced") do
  reduced = js(%(matchMedia("(prefers-reduced-motion: reduce)").matches))
  look.call(button)["transition"] == [ "color, background-color, border-color", reduced ? "0s" : "0.15s", "cubic-bezier(0.4, 0, 0.2, 1)" ]
end
js(%(document.getElementById(#{button.to_json}).scrollIntoView({ block: "center" }), true))
wait 0.1
hover %(##{button} > [data-slot="bubble-content"])
expect("hovering the muted button turns its fill to the card") { poll.call { look.call(button)["background"] == card } }
hover %(##{link} > [data-slot="bubble-content"])
expect("hovering the default link turns its fill to the main at 80%") do
  faded = token.call("background-color", "color-mix(in oklab, #{fills["default"][0]} 80%, transparent)")
  poll.call { look.call(link)["background"] == faded }
end
expect("and the button it left returns to the tint") { poll.call { look.call(button)["background"] == fills["muted"][0] } }

# Nothing has focus yet: Tab starts from the top of the page, and the button
# is the first stop.
js(%((document.activeElement && document.activeElement.blur(), true)))
press "Tab"
expect("Tab reaches the button quick reply") { poll.call { js(%(document.activeElement.parentElement.id)) == button } }
expect("its focus outline is 2px solid in the ink, 2px off, with no ring and the border kept") do
  poll.call do
    now = look.call(button)
    now["outline"] == [ "solid", "2px", "2px", ink ] && now["shadow"] == "none" && now["border"] == [ "solid", "2px", ink ]
  end
end
press "Tab"
expect("Tab moves on to the link, which draws the same outline") do
  poll.call { js(%(document.activeElement.parentElement.id)) == link && look.call(link)["outline"] == [ "solid", "2px", "2px", ink ] }
end
js(%((document.activeElement.blur(), true)))
click %(##{button} > [data-slot="bubble-content"])
expect("a click draws no focus outline") { look.call(button)["outline"][0] == "none" }
js(%((document.activeElement.blur(), true)))

# Dark: the ink turns to the page's light text; the blue and black fills and
# their words stay, the card and the tint turn dark.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the destructive border is the page's foreground") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    dark_ink != ink && look.call("neobrutalism-bubble-destructive")["border"] == [ "solid", "2px", dark_ink ]
  end
end
expect("and the black fill keeps its white words, the blue its black ones") do
  look.call("neobrutalism-bubble-destructive").values_at("background", "color") == fills["destructive"] &&
    look.call("neobrutalism-bubble-default").values_at("background", "color") == fills["default"]
end
expect("the tint turns navy and the card dark, both with the light text") do
  dark_ink = token.call("color", "var(--foreground)")
  muted = look.call("neobrutalism-bubble-muted")
  secondary = look.call("neobrutalism-bubble-secondary")
  muted["background"] == token.call("background-color", tint) && muted["background"] != fills["muted"][0] &&
    muted["color"] == dark_ink && secondary["background"] == token.call("background-color", "var(--card)") &&
    secondary["color"] == dark_ink
end
js(%((document.documentElement.classList.remove("dark"), true)))
