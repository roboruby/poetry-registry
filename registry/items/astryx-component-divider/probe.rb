# frozen_string_literal: true

# What the browser computes: the rule is 1px, strong is a different colour
# from subtle, the label has a line either side and no fill, and a full-bleed
# line's edges meet the padded box's edges.
box_of = lambda do |id|
  js(<<~JS)
    (() => {
      const el = document.getElementById(#{id.to_json});
      const r = el.getBoundingClientRect();
      const s = getComputedStyle(el);
      return {left: r.left, right: r.right, width: r.width, height: r.height, color: s.backgroundColor};
    })()
  JS
end

subtle = box_of.call("astryx-component-divider-subtle")
strong = box_of.call("astryx-component-divider-strong")
expect("the rule is one pixel high") { subtle["height"] == 1 && strong["height"] == 1 }
expect("strong differs from subtle") { subtle["color"] != strong["color"] }

vertical = box_of.call("astryx-component-divider-vertical")
expect("the vertical rule is one pixel wide and as tall as its row") { vertical["width"] == 1 && vertical["height"] > 40 }

label = js(<<~JS)
  (() => {
    const row = document.getElementById("astryx-component-divider-label");
    const content = row.querySelector('[data-slot="field-separator-content"]');
    const before = getComputedStyle(row, "::before");
    const after = getComputedStyle(row, "::after");
    const c = getComputedStyle(content);
    return {before: before.height, after: after.height, fill: c.backgroundColor, padding: c.paddingLeft + " " + c.paddingRight,
            size: c.fontSize, leading: c.lineHeight, hidden: getComputedStyle(row.querySelector('[data-slot="separator"]')).display,
            beforeWidth: row.getBoundingClientRect().width, text: content.textContent};
  })()
JS
expect("the label has a one pixel line either side") { label["before"] == "1px" && label["after"] == "1px" }
expect("the label has no fill and 12px padding") { label["fill"] == "rgba(0, 0, 0, 0)" && label["padding"] == "12px 12px" }
expect("the label is 12px on 20px") { label["size"] == "12px" && label["leading"] == "20px" }
expect("the label's own rule is not drawn twice") { label["hidden"] == "none" }

bleed = box_of.call("astryx-component-divider-bleed")
edges = box_of.call("astryx-component-divider-box")
expect("the full-bleed line reaches the box's inner edges") do
  (bleed["left"] - (edges["left"] + 1)).abs < 0.5 && ((edges["right"] - 1) - bleed["right"]).abs < 0.5
end
