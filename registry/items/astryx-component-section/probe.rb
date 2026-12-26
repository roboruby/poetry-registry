# frozen_string_literal: true

# The section is held by what the browser computes: each variant's fill,
# the padding a step gives and the 16px default, the padding the painted
# box publishes as --astryx-container-padding-*, the dividers, the first
# and last sections inside an Astryx card reaching the card's edges, a
# section inside a section reaching its edges and taking its padding, the
# painted box filling a minimum height, a layout's parts inside a section
# padding with its padding: (or the default, or a section's around it)
# and not with its per-edge padding, and the theme's section tokens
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

# The layout insets. A copy of a demo section, placed beside it so it keeps
# what it inherits there, holds the original's card layout (a ruled header,
# the content, a ruled footer) as the layout ports render it; the parts'
# padding is read, and the copy taken away.
layout_markup = <<~HTML.delete("\n")
  <div data-slot="astryx-component-layout" data-height="fill" data-has-header data-has-footer><div data-slot="astryx-component-layout-inner" class="flex flex-col">
  <div data-slot="astryx-component-layout-area" class="contents" data-area="header"><div class="shrink-0" data-slot="astryx-component-layout-header" data-divider="true"><div data-slot="astryx-component-layout-header-inner" class="box-border mx-auto"><h3 class="astryx-component-text astryx-component-heading" data-slot="astryx-component-heading" data-color="primary" data-display="block" data-level="3">Edit Profile</h3></div></div></div>
  <div data-slot="astryx-component-layout-middle" class="flex flex-row flex-1 min-h-0"><div data-slot="astryx-component-layout-area" class="grow min-h-0 min-w-0" data-area="content"><div class="box-border h-full flex-1 min-h-0" data-slot="astryx-component-layout-content"><span class="astryx-component-text" data-slot="astryx-component-text" data-type="body" data-color="secondary" data-display="inline">Update your display name, bio, and profile photo. Changes are saved immediately.</span></div></div></div>
  <div data-slot="astryx-component-layout-area" class="contents" data-area="footer"><div class="shrink-0" data-slot="astryx-component-layout-footer" data-divider="true"><div data-slot="astryx-component-layout-footer-inner" class="box-border mx-auto"><div class="flex flex-row justify-end gap-2" data-slot="astryx-component-stack"><button class="cn-button cn-button-variant-ghost cn-button-size-default inline-flex shrink-0 items-center justify-center whitespace-nowrap" data-slot="button" data-variant="ghost" type="button">Cancel</button><button class="cn-button cn-button-variant-default cn-button-size-default inline-flex shrink-0 items-center justify-center whitespace-nowrap" data-slot="button" data-variant="default" type="button">Save changes</button></div></div></div></div>
  </div></div>
HTML
inset = lambda do |source, extra = nil|
  js(<<~JS)
    (() => {
      const source = document.getElementById(#{source.to_json});
      const copy = source.cloneNode(true);
      copy.id = "astryx-component-section-probe-copy";
      const painted = copy.querySelector(':scope > [data-slot="astryx-component-section-container"]');
      painted.innerHTML = #{layout_markup.to_json};
      const extra = #{extra.to_json};
      if (extra) {
        // The class replaces the one the copy carries for the same property.
        const property = extra.slice(0, extra.indexOf(":") + 1);
        for (const name of [...painted.classList]) if (name.startsWith(property)) painted.classList.remove(name);
        painted.classList.add(extra);
      }
      source.after(copy);
      const padding = (slot) => { const style = getComputedStyle(copy.querySelector(`[data-slot="astryx-component-layout-${slot}"]`)); return [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft]; };
      const box = painted.getBoundingClientRect(), header = copy.querySelector('[data-slot="astryx-component-layout-header"]').getBoundingClientRect();
      const style = getComputedStyle(painted);
      const answer = { header: padding("header-inner"), content: padding("content"), footer: padding("footer-inner"),
                       box: [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft],
                       reach: [header.left - box.left - parseFloat(style.borderLeftWidth), header.top - box.top - parseFloat(style.borderTopWidth), box.right - header.right - parseFloat(style.borderRightWidth)] };
      copy.remove();
      return answer;
    })()
  JS
end
expect("in a padding: 6 section a layout's header, content and footer pad 24px, not 16px, and the layout reaches its edges") do
  layout = inset.call("astryx-component-section-price")
  layout["header"] == every.call("24px").values && layout["content"] == every.call("24px").values &&
    layout["footer"] == every.call("24px").values && layout["reach"] == [ 0, 0, 0 ]
end
expect("in a section without padding they pad the 16px default") do
  layout = inset.call("astryx-component-section-card-foot")
  layout["header"] == every.call("16px").values && layout["content"] == every.call("16px").values
end
expect("in a section without padding inside a padding: 5 section they pad the propagated 20px") do
  inset.call("astryx-component-section-inner")["header"] == every.call("20px").values
end
expect("padding_inline moves the section's own padding and leaves the layout's insets, as the original's does") do
  layout = inset.call("astryx-component-section-price", "[--astryx-container-padding-inline-start:calc(var(--spacing)*8)]")
  layout["box"] == %w[24px 24px 24px 32px] && layout["header"] == every.call("24px").values && layout["reach"] == [ 0, 0, 0 ]
end
expect("the theme's section padding moves a section's layout insets, and an enclosing layout's own padding stops at the section") do
  moved = js(<<~JS)
    (() => {
      const card = document.getElementById("astryx-component-section-card");
      card.style.setProperty("--astryx-section-padding", "28px");
      card.style.setProperty("--astryx-layout-padding-own-outer-x", "40px");
      card.style.setProperty("--astryx-layout-padding-own-outer-y", "40px");
      const painted = getComputedStyle(card.querySelector('#astryx-component-section-card-foot > [data-slot="astryx-component-section-container"]'));
      const read = (name) => painted.getPropertyValue(`--astryx-layout-padding-${name}`).trim();
      const answer = [read("own-outer-x"), read("own-outer-y"), read("outer-x"), read("outer-y"), read("inner-x"), read("inner-y")];
      for (const name of ["--astryx-section-padding", "--astryx-layout-padding-own-outer-x", "--astryx-layout-padding-own-outer-y"]) card.style.removeProperty(name);
      return answer;
    })()
  JS
  moved == [ "", "", "28px", "28px", "28px", "28px" ]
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
