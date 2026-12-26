# frozen_string_literal: true

# The block is held by what the browser computes: the section is the page
# tint with a 4px ink rule at its foot and the original's height at each
# breakpoint; the big star is the main colour under a 2px ink outline that
# does not scale; behind it 600 wave stars are drawn from four symbols, the
# first and last of them exactly where the original's generator puts them,
# each in a chart colour; the headline, the copy and the perks are black on
# the star, and the email capture is the neutral one in a row. In dark the
# ink and the tint follow the page; the fills and the black text do not.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow,
        fill: style.fill, stroke: style.stroke, stroke_width: style.strokeWidth, vector: style.vectorEffect,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        direction: style.flexDirection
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
      document.querySelector(".neobrutalism-saas-cta").append(probe);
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
# A use's attributes, as the original's dump lists them.
use = lambda do |index|
  js(<<~JS)
    (() => {
      const uses = document.querySelectorAll(".neobrutalism-saas-cta use");
      const element = uses[#{index} < 0 ? uses.length + #{index} : #{index}];
      return ["href", "x", "y", "width", "height", "transform", "class"].map((name) => element.getAttribute(name));
    })()
  JS
end

section = ".neobrutalism-saas-cta"
big_star = "#{section} .neobrutalism-saas-cta-star-main"
big_path = "#{big_star} path"
heading = "#{section} h2"
form = "#{section} form[data-slot='neobrutalism-saas-email-capture']"

ink = token.call("color", "var(--foreground)")
black = token.call("color", "oklch(0% 0 0)")
tint = "rgb(220, 235, 254)"
main = "rgb(82, 148, 255)"
charts = { "neobrutalism-saas-cta-wave-chart-2" => "rgb(255, 77, 80)", "neobrutalism-saas-cta-wave-chart-3" => "rgb(250, 204, 0)",
           "neobrutalism-saas-cta-wave-chart-4" => "rgb(5, 225, 122)", "neobrutalism-saas-cta-wave-chart-5" => "rgb(122, 131, 255)" }

expect("the section is the page tint with a 4px ink rule at its foot") do
  now = look.call(section)
  now["background"] == tint && now["widths"] == %w[0px 0px 4px 0px] && now["colors"][2] == ink
end
expect("the section is the original's height at this window's breakpoint, with the star box inside it") do
  width = js("window.innerWidth")
  height = if width >= 1024 then 584 elsif width >= 768 then 404 elsif width >= 640 then 584 else 424 end
  star = look.call("#{section} > div > div:first-child")
  look.call(section)["height"].round == height && star["width"] == (width >= 640 ? 780 : 620) && star["height"] == star["width"]
end

expect("four wave shapes are defined once each, as the landed stars s15, s22, s26 and s30") do
  js(<<~JS) == [ [ "neobrutalism-saas-cta-star-0", "neobrutalism-s15" ], [ "neobrutalism-saas-cta-star-1", "neobrutalism-s22" ], [ "neobrutalism-saas-cta-star-2", "neobrutalism-s26" ], [ "neobrutalism-saas-cta-star-3", "neobrutalism-s30" ] ]
    [...document.querySelectorAll(".neobrutalism-saas-cta symbol")].map((symbol) => [symbol.id, symbol.querySelector("svg").dataset.slot])
  JS
end
expect("600 wave stars are drawn from them") { count("#{section} use") == 600 }
expect("the first wave stars are the original's outermost, where its generator puts them") do
  use.call(0) == [ "#neobrutalism-saas-cta-star-1", "-202.82", "5.91", "7.68", "7.68", "rotate(78 -198.99 9.75)", "neobrutalism-saas-cta-wave-chart-2" ] &&
    use.call(1) == [ "#neobrutalism-saas-cta-star-0", "-203.77", "12.31", "7.68", "7.68", "rotate(41 -199.94 16.14)", "neobrutalism-saas-cta-wave-chart-3" ] &&
    use.call(2) == [ "#neobrutalism-saas-cta-star-2", "-204.56", "18.73", "7.68", "7.68", "rotate(4 -200.72 22.56)", "neobrutalism-saas-cta-wave-chart-4" ]
end
expect("the last wave stars are the original's innermost, the very last on top at the centre's head") do
  use.call(-3) == [ "#neobrutalism-saas-cta-star-1", "70.53", "5.47", "24", "24", "rotate(74 82.53 17.47)", "neobrutalism-saas-cta-wave-chart-3" ] &&
    use.call(-2) == [ "#neobrutalism-saas-cta-star-3", "55.6", "-4.5", "24", "24", "rotate(37 67.6 7.5)", "neobrutalism-saas-cta-wave-chart-5" ] &&
    use.call(-1) == [ "#neobrutalism-saas-cta-star-1", "38", "-8", "24", "24", "rotate(0 50 4)", "neobrutalism-saas-cta-wave-chart-3" ]
end
expect("every wave star wears one of the four chart colours, never the main blue") do
  painted = js(<<~JS)
    [...document.querySelectorAll(".neobrutalism-saas-cta use")].map((element) => [element.getAttribute("class"), getComputedStyle(element).color])
  JS
  painted.all? { |name, color| charts[name] == color } && painted.map(&:first).uniq.sort == charts.keys.sort
end
expect("each wave shape fills with its use's colour under a 2px ink outline that does not scale") do
  js(<<~JS).all? { |fill, stroke, width, vector| fill == "currentcolor" && stroke == ink && width == "2px" && vector == "non-scaling-stroke" }
    [...document.querySelectorAll(".neobrutalism-saas-cta symbol path")].map((path) => {
      const style = getComputedStyle(path);
      return [path.getAttribute("fill").toLowerCase(), style.stroke, style.strokeWidth, style.vectorEffect];
    })
  JS
end

expect("the big star fills its box in the main colour under a 2px ink outline that does not scale") do
  now = look.call(big_path)
  star = look.call(big_star)
  now["fill"] == main && now["stroke"] == ink && now["stroke_width"] == "2px" && now["vector"] == "non-scaling-stroke" &&
    star["width"] == look.call("#{section} > div > div:first-child")["width"]
end
expect("the big star sits over the waves and is hidden from assistive technology") do
  attr(big_star, "aria-hidden") == "true" && attr("#{section} svg[viewBox='0 0 100 100']", "aria-hidden") == "true" &&
    js(%(document.querySelector(#{big_star.to_json}).previousElementSibling.getAttribute("viewBox"))) == "0 0 100 100"
end

expect("the headline says it, bold and black on the star") do
  now = look.call(heading)
  text(heading).split.join(" ") == "Your backlog won't triage itself. Well, now it will." && now["color"] == black && now["font"][2] == "700"
end
expect("the copy under it is black too") do
  copy = "#{section} h2 + p"
  text(copy).strip == "Join 2,000+ teams who plan less and ship more with Planly." && look.call(copy)["color"] == black
end
expect("the email capture is the neutral one in a row, saying Get started") do
  now = look.call(form)
  button = look.call("#{form} button")
  now["direction"] == "row" && text("#{form} button").strip == "Get started" &&
    button["background"] == token.call("background-color", "var(--card)") && button["color"] == ink
end
expect("the three perks follow it, each with a 14px check, black") do
  perks = js(%([...document.querySelectorAll(".neobrutalism-saas-cta li")].map((item) => [item.textContent.trim(), item.querySelector("svg").getBoundingClientRect().width, getComputedStyle(item).color])))
  perks == [ [ "14-day free trial", 14, black ], [ "No credit card required", 14, black ], [ "Cancel anytime", 14, black ] ]
end

# In dark the ink and the tint follow the page; the fills and the black do not.
js(%((document.documentElement.classList.add("dark"), true)))
expect("in dark the tint turns navy and the rule and the outlines turn to the light ink") do
  poll.call do
    dark_ink = token.call("color", "var(--foreground)")
    now = look.call(section)
    dark_ink != ink && now["background"] != tint && now["colors"][2] == dark_ink && look.call(big_path)["stroke"] == dark_ink &&
      js(%(getComputedStyle(document.querySelector(".neobrutalism-saas-cta symbol path")).stroke)) == dark_ink
  end
end
expect("and the star fills and the black headline stay as they were") do
  poll.call do
    look.call(big_path)["fill"] == main && look.call(heading)["color"] == black &&
      js(%(getComputedStyle(document.querySelector(".neobrutalism-saas-cta use")).color)) == charts["neobrutalism-saas-cta-wave-chart-2"]
  end
end
js(%((document.documentElement.classList.remove("dark"), true)))
