# frozen_string_literal: true

# The layout is held by what the browser computes: its edges meet the
# edges of the section and the card it sits in, fill gives the card's
# height to the frame and the rest of it to the content row, which
# scrolls while the header and footer hold their place, and content_width
# holds the content to 360px and centres it while the rules stay full
# width. The column sets the container padding back to zero and publishes
# the padding step; the root and the region wrappers say which regions
# are filled and where each one is.
rect = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return [box.left, box.top, box.right, box.bottom]; })()")
end
# What a length custom property resolves to inside an element, read off a
# probe element's width.
resolved = lambda do |selector, property|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.position = "absolute";
      probe.style.width = "var(#{property})";
      document.querySelector(#{selector.to_json}).append(probe);
      const answer = getComputedStyle(probe).width;
      probe.remove();
      return answer;
    })()
  JS
end
near = ->(a, b) { (a - b).abs < 0.5 }
same = ->(a, b) { a.zip(b).all? { |x, y| near.call(x, y) } }
width = ->(box) { box[2] - box[0] }
height = ->(box) { box[3] - box[1] }

showcase = "#astryx-component-layout-showcase"
section = rect.call('#astryx-component-layout-section > [data-slot="astryx-component-section-container"]')
layout = rect.call(showcase)
expect("inside a section with padding 4, the layout's edges meet the section's on all four sides") { same.call(layout, section) }
expect("the header and footer span the layout, their rules full width") do
  header = rect.call("#{showcase} [data-area=\"header\"] > div")
  footer = rect.call("#{showcase} [data-area=\"footer\"] > div")
  near.call(header[0], layout[0]) && near.call(header[2], layout[2]) && near.call(header[1], layout[1]) &&
    near.call(footer[0], layout[0]) && near.call(footer[2], layout[2]) && near.call(footer[3], layout[3])
end
expect("the start panel sits at the start edge, 140px wide, the content beside it filling the row") do
  panel = rect.call("#{showcase} [data-area=\"start\"] > nav")
  content = rect.call("#{showcase} [data-area=\"content\"]")
  near.call(panel[0], layout[0]) && near.call(width.call(panel), 140) && near.call(content[0], panel[2]) &&
    near.call(content[2], layout[2]) && near.call(height.call(panel), height.call(content))
end
expect("the root says which regions are filled and the height behaviour") do
  js(<<~JS) == [ "fill", true, true, false, true, nil ]
    (() => {
      const root = document.querySelector(#{showcase.to_json});
      return [root.dataset.height, root.hasAttribute("data-has-header"), root.hasAttribute("data-has-start"),
              root.hasAttribute("data-has-end"), root.hasAttribute("data-has-footer"), root.getAttribute("data-default-has-dividers")];
    })()
  JS
end
expect("each region's wrapper names its region, in the original's order") do
  js("Array.from(document.querySelectorAll('#{showcase} [data-slot=\"astryx-component-layout-area\"]')).map((area) => area.dataset.area)") ==
    %w[header start content footer]
end
expect("the column publishes the padding step, 16px on both axes") do
  inner = "#{showcase} > [data-slot=\"astryx-component-layout-inner\"]"
  resolved.call(inner, "--astryx-layout-padding-own-outer-x") == "16px" && resolved.call(inner, "--astryx-layout-padding-own-outer-y") == "16px"
end
expect("the column sets the container padding back to zero for what it holds") do
  inner = "#{showcase} > [data-slot=\"astryx-component-layout-inner\"]"
  %w[inline-start inline-end block-start block-end].all? { resolved.call(inner, "--astryx-container-padding-#{_1}") == "0px" }
end

card_layout = "#astryx-component-layout-card-layout"
card = rect.call("#astryx-component-layout-card")
framed = rect.call(card_layout)
header = rect.call("#{card_layout} [data-area=\"header\"] > div")
footer = rect.call("#{card_layout} [data-area=\"footer\"] > div")
middle = rect.call("#{card_layout} [data-slot=\"astryx-component-layout-middle\"]")
expect("inside a card held to 300px, the layout fills it edge to edge") { near.call(height.call(card), 300) && same.call(framed, card) }
expect("fill gives the content row the height the header and footer leave") do
  near.call(header[1], card[1]) && near.call(footer[3], card[3]) && near.call(middle[1], header[3]) && near.call(middle[3], footer[1]) &&
    near.call(height.call(middle), 300 - height.call(header) - height.call(footer))
end
expect("the root carries the dividers' default for the header and footer parts") do
  js("document.querySelector(#{card_layout.to_json}).dataset.defaultHasDividers") == "true"
end
scroller = "#{card_layout} [role=\"region\"]"
expect("the content is taller than its row and scrolls inside it") do
  js("(() => { const region = document.querySelector(#{scroller.to_json}); return region.scrollHeight > region.clientHeight + 40; })()") &&
    near.call(height.call(rect.call(scroller)), height.call(middle))
end
js("document.querySelector(#{scroller.to_json}).scrollTop = 10000")
expect("scrolled to its end, the header and footer hold their place") do
  js("document.querySelector(#{scroller.to_json}).scrollTop") > 40 &&
    same.call(rect.call("#{card_layout} [data-area=\"header\"] > div"), header) &&
    same.call(rect.call("#{card_layout} [data-area=\"footer\"] > div"), footer)
end
focus scroller
expect("the keyboard reaches the scrolling content") { js("document.activeElement === document.querySelector(#{scroller.to_json})") }

width_layout = "#astryx-component-layout-width"
held_area = "#{width_layout} [data-area=\"content\"]"
held = rect.call(held_area)
frame = rect.call(width_layout)
expect("content_width: 360 holds the content region to 360px, centred in the row") do
  [ near.call(width.call(held), [ 360, width.call(frame) ].min),
    near.call(held[0] - frame[0], frame[2] - held[2]),
    js("document.querySelector('#{width_layout} [data-slot=\"astryx-component-layout-middle\"]').dataset.contentWidth") == "column" ].all?
end
expect("the header's rule stays full width while what it holds is held to the content width") do
  shell = rect.call("#{width_layout} [data-area=\"header\"] > div")
  inside = rect.call("#{width_layout} [data-area=\"header\"] > div > div")
  near.call(shell[0], frame[0]) && near.call(shell[2], frame[2]) && near.call(inside[0], held[0]) && near.call(inside[2], held[2])
end
expect("the column publishes the content width") { resolved.call(held_area, "--astryx-layout-content-width") == "360px" }
expect("a layout without content_width publishes none") do
  js(<<~JS) == "none"
    (() => {
      const probe = document.createElement("div");
      probe.style.maxWidth = "var(--astryx-layout-content-width, none)";
      document.querySelector('#{showcase} [data-area="content"]').append(probe);
      const answer = getComputedStyle(probe).maxWidth;
      probe.remove();
      return answer;
    })()
  JS
end
shot "at-rest"

# What the header, content and footer parts will meet, with an element
# wearing each part's slot put in for the reading and taken out again.
expect("a content part in a held row spans it and makes the row a query container") do
  js(<<~JS) == [ "none", "inline-size", "360px", "normal" ]
    (() => {
      const area = document.querySelector('#{width_layout} [data-area="content"]');
      const part = document.createElement("div");
      part.dataset.slot = "astryx-component-layout-content";
      area.append(part);
      const read = () => [getComputedStyle(area).maxWidth, getComputedStyle(area.parentElement).containerType];
      const held = read();
      part.remove();
      return [...held, ...read()];
    })()
  JS
end
expect("a header or footer part without a rule lets the content drop its padding on that side; with one it does not") do
  js(<<~JS) == [ "0px", "0px", "", "" ]
    (() => {
      const header = document.querySelector('#{showcase} [data-area="header"] > div');
      const footer = document.querySelector('#{showcase} [data-area="footer"] > div');
      const row = document.querySelector('#{showcase} [data-slot="astryx-component-layout-middle"]');
      const read = () => ["start", "end"].map((side) => getComputedStyle(row).getPropertyValue(`--astryx-layout-flush-block-${side}`).trim());
      header.dataset.slot = "astryx-component-layout-header";
      footer.dataset.slot = "astryx-component-layout-footer";
      const bare = read();
      header.dataset.divider = footer.dataset.divider = "";
      const ruled = read();
      for (const part of [header, footer]) { delete part.dataset.slot; delete part.dataset.divider; }
      return [...bare, ...ruled];
    })()
  JS
end
