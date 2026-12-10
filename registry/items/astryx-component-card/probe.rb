# frozen_string_literal: true

# The restyle is held by what the browser computes: the default card's
# content sits 16px in, its 1px border inside that padding, and the card
# publishes the padding as --astryx-container-padding-* for parts that
# bleed to its edge; the other variants draw no border and keep the same
# inset; a theme's card tokens and a padding step move the padding; the
# elevations are the original's shadows; Poetry's parts sit at the padding
# and a ruled footer spans the card; a fixed height scrolls and the
# keyboard reaches it.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const card = document.getElementById(#{id.to_json});
      const style = getComputedStyle(card);
      const box = card.getBoundingClientRect();
      const first = card.firstElementChild.getBoundingClientRect();
      const published = {};
      for (const side of ["inline-start", "inline-end", "block-start", "block-end"]) {
        const probe = document.createElement("div");
        probe.style.width = `var(--astryx-container-padding-${side})`;
        probe.style.position = "absolute";
        card.append(probe);
        published[side] = getComputedStyle(probe).width;
        probe.remove();
      }
      return {
        inset: [first.left - box.left, first.top - box.top],
        padding: style.padding, border: style.borderTopWidth, radius: style.borderTopLeftRadius,
        background: style.backgroundColor, shadow: style.boxShadow, overflow: style.overflow,
        published: published
      };
    })()
  JS
end
# What a token resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".astryx-component-card").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
sixteen = { "inline-start" => "16px", "inline-end" => "16px", "block-start" => "16px", "block-end" => "16px" }

card = look.call("astryx-component-card-default")
expect("the default card's content sits 16px in, the border inside the padding") do
  card["inset"] == [16, 16] && card["padding"] == "15px" && card["border"] == "1px"
end
expect("it publishes its 16px padding on all four sides") { card["published"] == sixteen }
expect("it wears the card fill, the container corner and no shadow, and clips") do
  card["background"] == token.call("background-color", "var(--card)") &&
    card["radius"] == token.call("border-top-left-radius", "var(--radius-xl)") &&
    card["shadow"].match?(/\A(none|rgba\(0, 0, 0, 0\) 0px 0px 0px 0px)\z/) && card["overflow"] == "clip"
end

muted = look.call("astryx-component-card-muted-variant")
expect("a muted card draws no border and keeps the 16px inset") do
  muted["border"] == "0px" && muted["padding"] == "16px" && muted["inset"] == [16, 16] && muted["published"] == sixteen
end
expect("its fill is the theme's muted") { muted["background"] == token.call("background-color", "var(--muted)") }
expect("a transparent card has no fill and no border") do
  clear = look.call("astryx-component-card-transparent-variant")
  clear["background"] == "rgba(0, 0, 0, 0)" && clear["border"] == "0px"
end
expect("the blue card is the original's 20% blue") do
  look.call("astryx-component-card-blue-variant")["background"].match?(/\Argba\(1, 113, 227, 0\.2\d*\)\z/)
end

expect("a theme's card padding moves the inset and what the card publishes") do
  moved = js(<<~JS)
    (() => {
      const card = document.getElementById("astryx-component-card-default");
      card.parentElement.style.setProperty("--astryx-card-padding", "20px");
      card.parentElement.style.setProperty("--astryx-card-padding-inline", "24px");
      const box = card.getBoundingClientRect();
      const first = card.firstElementChild.getBoundingClientRect();
      const answer = [first.left - box.left, first.top - box.top];
      card.parentElement.style.removeProperty("--astryx-card-padding");
      card.parentElement.style.removeProperty("--astryx-card-padding-inline");
      return answer;
    })()
  JS
  moved == [24, 20]
end
expect("padding 6 puts the content 24px in and publishes 24px") do
  roomy = look.call("astryx-component-card-padding-6")
  roomy["inset"] == [24, 24] && roomy["published"]["inline-start"] == "24px" && roomy["published"]["block-end"] == "24px"
end
expect("padding 2 puts the content 8px in") { look.call("astryx-component-card-padding-2")["inset"] == [8, 8] }

expect("the elevations are the original's shadows, low, med and high") do
  shadows = %w[none low med high].to_h { [ _1, look.call("astryx-component-card-elevation-#{_1}")["shadow"] ] }
  shadows["low"].include?("0px 2px 8px") && shadows["med"].include?("0px 2px 12px") &&
    shadows["high"].include?("0px 8px 24px") && !shadows["none"].match?(/[1-9]px/)
end

parts = js(<<~JS)
  (() => {
    const card = document.getElementById("astryx-component-card-parts");
    const box = card.getBoundingClientRect();
    const at = (slot) => card.querySelector(`[data-slot="${slot}"]`).getBoundingClientRect();
    const header = at("card-header"), content = at("card-content"), footer = at("card-footer");
    const footerStyle = getComputedStyle(card.querySelector('[data-slot="card-footer"]'));
    return {
      header: [header.left - box.left, header.top - box.top],
      content: [content.left - box.left, content.top - header.bottom],
      footer: [footer.left - box.left, footer.right - box.right, footer.top - content.bottom],
      footerPadding: [footerStyle.paddingLeft, footerStyle.paddingTop], rule: footerStyle.borderTopWidth
    };
  })()
JS
expect("Poetry's header and content sit at the padding, one padding apart") do
  parts["header"] == [16, 16] && parts["content"] == [16, 16]
end
expect("a ruled footer spans the card and pads itself back in") do
  parts["footer"] == [0, 0, 16] && parts["footerPadding"] == %w[16px 16px] && parts["rule"] == "1px"
end

scroller = "#astryx-component-card-scroll"
expect("a card held to a fixed height scrolls") do
  attr(scroller, "role") == "region" && look.call("astryx-component-card-scroll")["overflow"] == "auto" &&
    js(%(document.querySelector("#{scroller}").scrollHeight > document.querySelector("#{scroller}").clientHeight))
end
focus text: "Send now"
press "Tab"
expect("Tab from the footer's last button reaches the scrolling card") { js("document.activeElement.id") == "astryx-component-card-scroll" }
