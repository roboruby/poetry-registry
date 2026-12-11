# frozen_string_literal: true

# The restyle is held by what the browser computes: the card is the page tint
# with a 2px ink border, a 5px corner and a 4px shadow; the sm class makes
# the gap and padding 16px, the default 24px; the title is bold and the
# description the card's own ink; and in dark the border and shadow follow
# the page's text.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const card = document.getElementById(#{id.to_json});
      const style = getComputedStyle(card);
      const part = (slot) => getComputedStyle(card.querySelector(`[data-slot="${slot}"]`));
      return {
        background: style.backgroundColor, color: style.color,
        border: [style.borderTopStyle, style.borderTopWidth, style.borderTopColor],
        radius: style.borderTopLeftRadius, shadow: style.boxShadow, gap: style.rowGap,
        padding: [style.paddingTop, style.paddingBottom], font: style.fontWeight,
        title: [part("card-title").fontSize, part("card-title").fontWeight],
        description: [part("card-description").fontSize, part("card-description").fontWeight, part("card-description").color],
        headerPadding: part("card-header").paddingLeft
      };
    })()
  JS
end

plain = look.call("neobrutalism-card-image")
small = look.call("neobrutalism-card-size")
expect("the card has a 2px solid border and a 5px corner") { small["border"][0, 2] == %w[solid 2px] && small["radius"] == "5px" }
expect("the card carries a hard shadow 4px down and right") { small["shadow"].match?(/ 4px 4px 0px 0px\z/) }
expect("the card is a tinted fill, not the card surface") { small["background"] != "rgba(0, 0, 0, 0)" && small["background"] == plain["background"] }
expect("the sm card is 16px apart and padded") { small["gap"] == "16px" && small["padding"] == %w[16px 16px] && small["headerPadding"] == "16px" }
expect("the cover card is 24px apart, with no top padding") { plain["gap"] == "24px" && plain["padding"] == %w[0px 24px] && plain["headerPadding"] == "24px" }
expect("the title is 16px bold and the description 14px at 500 in the card's ink") do
  small["title"] == %w[16px 700] && small["description"][0, 2] == %w[14px 500] && small["description"][2] == small["color"]
end
expect("the image fills the card's width") do
  js(%((() => { const card = document.getElementById("neobrutalism-card-image"); const image = card.querySelector("img").getBoundingClientRect(); const box = card.getBoundingClientRect(); return Math.abs(image.width - (box.width - 4)) < 1; })())) == true
end

js(%(document.documentElement.classList.add("dark"), true))
wait(0.3)
dark = look.call("neobrutalism-card-size")
expect("in dark the border is the page's text colour") do
  dark["border"][2] == dark["color"] && dark["shadow"].start_with?(dark["color"].sub(/\)\z/, "")) || dark["shadow"].include?(dark["border"][2])
end
expect("in dark the fill is the navy tint") { dark["background"] != small["background"] }
