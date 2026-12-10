# frozen_string_literal: true

# The section is held by what the browser computes: each variant's fill,
# the padding a step gives and the 16px default, the padding the painted
# box publishes as --astryx-container-padding-*, the dividers, the first
# and last sections inside an Astryx card reaching the card's edges, a
# section inside a section reaching its edges and taking its padding, the
# painted box filling a minimum height, and the theme's section tokens
# moving the padding a section without one takes.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const outer = document.getElementById(#{id.to_json});
      const painted = outer.querySelector(':scope > [data-slot="astryx-component-section-container"]');
      const style = getComputedStyle(painted);
      const rect = (element) => { const box = element.getBoundingClientRect(); return [box.left, box.top, box.right, box.bottom]; };
      const published = {};
      for (const side of ["inline-start", "inline-end", "block-start", "block-end"]) {
        const probe = document.createElement("div");
        probe.style.width = `var(--astryx-container-padding-${side})`;
        probe.style.position = "absolute";
        painted.append(probe);
        published[side] = getComputedStyle(probe).width;
        probe.remove();
      }
      return {
        outer: rect(outer), painted: rect(painted), variant: painted.dataset.variant,
        padding: [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft],
        borders: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        background: style.backgroundColor, rule: style.borderBottomColor, published: published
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
      document.body.append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
rect = ->(selector) { js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); return [box.left, box.top, box.right, box.bottom]; })()") }
near = ->(a, b) { (a - b).abs < 0.5 }
every = ->(px) { { "inline-start" => px, "inline-end" => px, "block-start" => px, "block-end" => px } }

section = look.call("astryx-component-section-section")
expect("the section variant paints the theme's background") do
  section["variant"] == "section" && section["background"] == token.call("background-color", "var(--background)")
end
expect("the wash paints the theme's muted") { look.call("astryx-component-section-muted")["background"] == token.call("background-color", "var(--muted)") }
expect("the transparent section paints nothing") { look.call("astryx-component-section-transparent")["background"] == "rgba(0, 0, 0, 0)" }
expect("padding 5 pads 20px all round and publishes it") do
  section["padding"] == %w[20px 20px 20px 20px] && section["published"] == every.call("20px")
end
expect("padding 6 pads 24px") { look.call("astryx-component-section-price")["padding"] == %w[24px 24px 24px 24px] }

expect("a bottom divider is a 1px rule in the border colour, on that side only") do
  account = look.call("astryx-component-section-account")
  account["borders"] == %w[0px 0px 1px 0px] && account["rule"] == token.call("border-bottom-color", "var(--border)")
end
expect("the last section of the group draws no rule") { look.call("astryx-component-section-privacy")["borders"] == %w[0px 0px 0px 0px] }

card = rect.call("#astryx-component-section-card")
head = look.call("astryx-component-section-card-head")
foot = look.call("astryx-component-section-card-foot")
expect("the card's first section meets its top and both sides") do
  near.call(head["outer"][0], card[0]) && near.call(head["outer"][1], card[1]) && near.call(head["outer"][2], card[2])
end
expect("the card's last section meets its bottom and both sides") do
  near.call(foot["outer"][0], card[0]) && near.call(foot["outer"][2], card[2]) && near.call(foot["outer"][3], card[3])
end
expect("a section without padding takes the 16px default and publishes it") do
  foot["padding"] == %w[16px 16px 16px 16px] && foot["published"] == every.call("16px")
end
expect("the text between them stays at the card's padding") do
  near.call(rect.call('#astryx-component-section-card [data-slot="card-content"] > p')[0], card[0] + 16)
end

outer = look.call("astryx-component-section-outer")
inner = look.call("astryx-component-section-inner")
expect("a section inside a section reaches its edges, inside its 1px dividers") do
  near.call(inner["outer"][0], outer["painted"][0] + 1) && near.call(inner["outer"][1], outer["painted"][1] + 1) &&
    near.call(inner["outer"][2], outer["painted"][2] - 1)
end
expect("it takes the outer section's padding, 20px") { inner["padding"] == %w[20px 20px 20px 20px] }
expect("the outer section's painted box fills its minimum height") do
  near.call(outer["painted"][3], outer["outer"][3]) && outer["outer"][3] - outer["outer"][1] >= 255.5
end

expect("the theme's section tokens move a section without padding, and leave a step alone") do
  moved = js(<<~JS)
    (() => {
      const card = document.getElementById("astryx-component-section-card");
      const page = document.getElementById("astryx-component-section-section").parentElement;
      for (const host of [card, page]) {
        host.style.setProperty("--astryx-section-padding", "24px");
        host.style.setProperty("--astryx-section-padding-inline", "12px");
      }
      const foot = getComputedStyle(card.querySelector('#astryx-component-section-card-foot > [data-slot="astryx-component-section-container"]'));
      const stepped = getComputedStyle(document.querySelector('#astryx-component-section-section > [data-slot="astryx-component-section-container"]'));
      const answer = [foot.paddingTop, foot.paddingLeft, stepped.paddingTop, stepped.paddingLeft];
      for (const host of [card, page]) {
        host.style.removeProperty("--astryx-section-padding");
        host.style.removeProperty("--astryx-section-padding-inline");
      }
      return answer;
    })()
  JS
  moved == %w[24px 12px 20px 20px]
end
