# frozen_string_literal: true

# The pricing section is held by what the browser computes as well as by
# the pointer and the keyboard. At rest the billing switch is on, Yearly is
# bold and the plans read their yearly prices; a click on the switch turns
# it off and every plan reads its monthly price and line with Monthly bold,
# a second click brings the yearly state back, and Space on the focused
# switch does the same. After a Turbo morph puts the server's texts back,
# the section follows the switch again. The look is read too: the section's
# surface and rule, the switch's frame, the badge, the cards and their
# rules, the ticks, the stars, and the sticker, whose star turns under the
# pointer. The probe runs at either width and checks the layout the window
# shows. Every state that follows an event is polled to a deadline.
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
        position: style.position, z: style.zIndex, rotate: style.rotate,
        transition: [style.transitionProperty, style.transitionDuration, style.transitionTimingFunction]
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
      document.querySelector(".neobrutalism-saas-pricing").append(probe);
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

section = '[data-slot="neobrutalism-saas-pricing"]'
toggle = "#{section} [role=\"switch\"]"
frame = "#{section} .neobrutalism-saas-pricing-fill-background"
monthly = '[data-slot="neobrutalism-saas-pricing-monthly"]'
yearly = '[data-slot="neobrutalism-saas-pricing-yearly"]'
badge = "#{section} [data-slot=\"badge\"]"
cards = "#{section} [data-slot=\"card\"]"
pro = "#{cards}:nth-child(2)"
sticker = '[data-slot="neobrutalism-saas-pricing-sticker"]'
sticker_star = "#{sticker} svg"

ink = token.call("color", "var(--foreground)")
card = token.call("background-color", "var(--card)")
black = token.call("color", "oklch(0% 0 0)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")
yellow = token.call("background-color", "#facc00")
green = token.call("background-color", "#05e17a")
violet = token.call("color", "#7a83ff")
green_text = token.call("color", "#05e17a")

# Each plan's price and billing line, in order.
plans = lambda do
  js("Array.from(document.querySelectorAll(#{cards.to_json})).map((card) => " \
     "Array.from(card.querySelectorAll('[data-community--neobrutalism-saas-pricing-target=\"text\"]')).map((element) => element.textContent.trim()))")
end
weights = lambda do
  [ look.call(monthly)["font"][2], look.call(yearly)["font"][2] ]
end
at_rest = [ [ "$0", "Free forever" ], [ "$10", "$120 billed yearly" ], [ "$19", "$228 billed yearly" ] ]
by_month = [ [ "$0", "Free forever" ], [ "$12", "Billed monthly" ], [ "$24", "Billed monthly" ] ]
showing_yearly = lambda do
  attr(toggle, "aria-checked") == "true" && plans.call == at_rest && weights.call == %w[500 700]
end
showing_monthly = lambda do
  attr(toggle, "aria-checked") == "false" && plans.call == by_month && weights.call == %w[700 500]
end

expect("the section is the card's surface with the page's text on it, over a 4px ink rule, with the faint 56px grid") do
  now = look.call(section)
  # One size for both layers: Chrome 159 gives it once, Chrome 158 once per layer.
  grid = js("getComputedStyle(document.querySelector(#{section.to_json})).backgroundSize")
  now["background"] == card && now["color"] == ink && now["widths"] == [ "0px", "0px", "4px", "0px" ] && now["colors"][2] == ink &&
    grid.split(", ").uniq == [ "56px 56px" ]
end
expect("the eyebrow reads PRICING in yellow, outlined in the ink") do
  eyebrow = js("(() => { const element = document.querySelector('.neobrutalism-saas-pricing-eyebrow'); const style = getComputedStyle(element); " \
               "return [element.innerText.trim(), style.color, style.webkitTextStrokeWidth, style.webkitTextStrokeColor, style.paintOrder]; })()")
  # The browser writes "stroke fill" as "stroke": the stroke first, the rest after.
  eyebrow == [ "PRICING", token.call("color", "#facc00"), "2.5px", ink, "stroke" ]
end
expect("the switch's frame is the page tint with a 2px ink border, a 5px corner and a hard 4px shadow, 44px high") do
  now = look.call(frame)
  now["background"] == tint && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
    now["shadow"].include?("4px 4px 0px 0px") && now["height"].round == 44
end
expect("the switch is named Bill yearly and on at rest, in the main blue") do
  attr(toggle, "aria-label") == "Bill yearly" && attr(toggle, "aria-checked") == "true" &&
    look.call(toggle)["background"] == token.call("background-color", "hsl(217 100% 66%)")
end
expect("the badge reads Save 20% in bold black on the green, 24px high with a 2px ink border") do
  now = look.call(badge)
  text(badge) == "Save 20%" && now["background"] == green && now["color"] == black && now["font"][2] == "700" &&
    now["height"].round == 24 && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ]
end
expect("at rest the plans read their yearly prices, and Yearly is bold beside Monthly") { showing_yearly.call }
expect("a plan's name is 24px on a 32px line at weight 700, its price 48px bold") do
  look.call("#{pro} [data-slot=\"card-title\"]")["font"] == [ "24px", "32px", "700" ] &&
    look.call("#{pro} [data-community--neobrutalism-saas-pricing-target=\"text\"]")["font"] == [ "48px", "48px", "700" ]
end
expect("each card is the page tint with a 2px ink border, a 5px corner and a hard 4px shadow") do
  now = look.call(pro)
  now["background"] == tint && now["widths"].uniq == [ "2px" ] && now["colors"].uniq == [ ink ] && now["corners"].uniq == [ "5px" ] &&
    now["shadow"].include?("4px 4px 0px 0px")
end
expect("each feature list sits under a 2px ink rule across the card, 24px above the list") do
  rule = look.call("#{pro} [data-slot=\"card-footer\"]")
  box = look.call(pro)
  rule["widths"][0] == "2px" && rule["colors"][0] == ink && (rule["width"] - (box["width"] - 4)).abs < 0.5 &&
    rule["padding"].start_with?("24px")
end
expect("the popular plan's button is the default in the main blue, the others the outline on the card, full width") do
  fills = js("Array.from(document.querySelectorAll(#{"#{cards} [data-slot=\"button\"]".to_json})).map((button) => " \
             "[button.innerText.trim(), getComputedStyle(button).backgroundColor, Math.round(button.getBoundingClientRect().width)])")
  inner = (look.call(pro)["width"] - 4 - 48).round
  fills.map(&:first) == [ "Start for free", "Start 14-day trial", "Contact sales" ] &&
    fills.map { _1[1] } == [ card, token.call("background-color", "hsl(217 100% 66%)"), card ] && fills.all? { (_1[2] - inner).abs <= 1 }
end
expect("the popular plan's ticks are yellow boxes, the others' white, each 20px with a 2px ink border and a 5px corner") do
  ticks = js("Array.from(document.querySelectorAll(#{cards.to_json})).map((card) => { const box = card.querySelector('li > span'); " \
             "const style = getComputedStyle(box); return [style.backgroundColor, style.borderTopWidth, style.borderTopColor, style.borderTopLeftRadius, " \
             "Math.round(box.getBoundingClientRect().width)]; })")
  ticks.map(&:first) == [ card, yellow, card ] && ticks.all? { _1[1..] == [ "2px", ink, "5px", 20 ] }
end
expect("the section's stars are violet and green with a 2px ink outline that does not scale") do
  stars = js("Array.from(document.querySelectorAll(#{"#{section} > svg".to_json})).map((svg) => { const path = svg.querySelector('path'); " \
             "const style = getComputedStyle(path); return [getComputedStyle(svg).color, style.stroke, style.strokeWidth, style.vectorEffect]; })")
  stars == [ [ violet, ink, "2px", "non-scaling-stroke" ], [ green_text, ink, "2px", "non-scaling-stroke" ] ]
end
expect("the sticker reads Most popular in bold black on a green star, 96px over the popular card's corner") do
  now = look.call(sticker)
  star = js("getComputedStyle(document.querySelector(#{sticker_star.to_json})).color")
  text(sticker) == "Most popular" && now["color"] == black && now["font"][2] == "700" && star == green_text &&
    js("document.querySelector(#{sticker.to_json}).offsetWidth") == 96 && now["position"] == "absolute"
end

if look.call(pro)["x"] - look.call(cards)["x"] > 1
  expect("from md up the three cards sit in a row, top-aligned") do
    tops = js("Array.from(document.querySelectorAll(#{cards.to_json})).map((card) => card.getBoundingClientRect().top)")
    tops.uniq.size == 1
  end
else
  expect("below md the three cards stack, one under another") do
    boxes = js("Array.from(document.querySelectorAll(#{cards.to_json})).map((card) => { const box = card.getBoundingClientRect(); return [box.left, box.top, box.bottom]; })")
    boxes.map(&:first).uniq.size == 1 && boxes.each_cons(2).all? { |upper, lower| lower[1] > upper[2] }
  end
end

# The pointer: the switch turns the prices to monthly and back.
js(%(void document.querySelector(#{toggle.to_json}).scrollIntoView({block: "center"})))
wait(0.2)
click toggle
expect("a click turns the switch off: Pro reads $12 billed monthly, Business $24, Starter stays free, and Monthly is bold") do
  poll.call { showing_monthly.call }
end
expect("off, the switch's track is the card's surface") { poll.call { look.call(toggle)["background"] == card } }
click toggle
expect("a second click brings the yearly prices back, Yearly bold") { poll.call { showing_yearly.call } }

# The keyboard: Space on the focused switch toggles it too.
focus toggle
expect("the switch takes focus") { poll.call { focused.call(toggle) } }
press " "
expect("Space on the focused switch turns it off and the plans read monthly") { poll.call { showing_monthly.call } }
press " "
expect("Space again turns it back on, yearly") { poll.call { showing_yearly.call } }

# A Turbo morph puts the server's yearly texts back while the switch stays
# off; the section follows the switch again.
click toggle
expect("off again before the morph") { poll.call { showing_monthly.call } }
js(<<~JS)
  (() => {
    for (const element of document.querySelectorAll('[data-community--neobrutalism-saas-pricing-target="text"]')) element.textContent = element.dataset.yearly;
    document.querySelector(#{monthly.to_json}).removeAttribute("data-active");
    document.querySelector(#{yearly.to_json}).setAttribute("data-active", "");
    document.querySelector(#{"#{section} h2".to_json}).dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("after a morph the section reads monthly again, as the switch says") { poll.call { showing_monthly.call } }
click toggle
expect("and the switch still brings the yearly prices back") { poll.call { showing_yearly.call } }

# The sticker's star turns 45 degrees under the pointer: over 700ms easing
# out with motion on, at once with motion reduced.
reduced = js("matchMedia('(prefers-reduced-motion: reduce)').matches")
expect("at rest the sticker's star is not turned") { look.call(sticker_star)["rotate"] == "none" }
expect(reduced ? "with motion reduced the star has no transition" : "the star's turn runs 700ms, easing out") do
  transition = look.call(sticker_star)["transition"]
  reduced ? transition[0] == "none" : transition == [ "rotate", "0.7s", "cubic-bezier(0, 0, 0.2, 1)" ]
end
js(%(void document.querySelector(#{sticker.to_json}).scrollIntoView({block: "center"})))
wait(0.2)
hover sticker
expect("under the pointer the sticker's star turns 45 degrees") { poll.call { look.call(sticker_star)["rotate"] == "45deg" } }
hover "#{section} h2"
expect("off the sticker it turns back") { poll.call { look.call(sticker_star)["rotate"] == "none" } }
