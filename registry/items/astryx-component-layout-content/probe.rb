# frozen_string_literal: true

# The content part is held by what the browser computes: each edge's
# padding follows the regions of the layout around it (inner beside a
# panel, the header or the footer, outer on the boundary, none beside a
# header drawn without a rule), it publishes that padding as the container
# padding, padding: 0 lets a section reach its edges, and under a content
# width it spans the row and pads what it holds in to the width. While it
# overflows, its controller makes it a keyboard stop named "Content", and
# takes that back when the content fits or holds something focusable.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# Holds only if the block stays true for a second.
stays = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 1
  while Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    return false unless check.call

    sleep 0.1
  end
  check.call
end
rect = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return [box.left, box.top, box.right, box.bottom]; })()")
end
# An element's padding, top, right, bottom and left, in pixels.
padding = lambda do |selector|
  js("(() => { const style = getComputedStyle(document.querySelector(#{selector.to_json})); " \
     "return [style.paddingTop, style.paddingRight, style.paddingBottom, style.paddingLeft].map(parseFloat); })()")
end
# The container padding an element publishes, in the same order, each read
# off a probe element's width inside it.
published = lambda do |selector|
  js(<<~JS)
    (() => {
      const host = document.querySelector(#{selector.to_json});
      return ["block-start", "inline-end", "block-end", "inline-start"].map((edge) => {
        const probe = document.createElement("div");
        probe.style.position = "absolute";
        probe.style.width = `var(--astryx-container-padding-${edge})`;
        host.append(probe);
        const width = parseFloat(getComputedStyle(probe).width);
        probe.remove();
        return width;
      });
    })()
  JS
end
near = ->(a, b) { (a - b).abs < 0.5 }
same = ->(a, b) { a.zip(b).all? { |x, y| near.call(x, y) } }
attributes = lambda do |selector|
  js("(() => { const region = document.querySelector(#{selector.to_json}); " \
     "return [region.getAttribute('role'), region.getAttribute('aria-label'), region.getAttribute('tabindex')]; })()")
end

main = "#astryx-component-layout-content-main"
showcase = "#astryx-component-layout-content-showcase"
expect("beside the panel, the header and the footer, every edge takes 16px") { same.call(padding.call(main), [ 16, 16, 16, 16 ]) }
expect("it fills the row: from the panel's edge to the card's, from the header's rule to the footer's") do
  region = rect.call(main)
  panel = rect.call("#{showcase} [data-area=\"start\"] > div")
  header = rect.call("#{showcase} [data-area=\"header\"] > div")
  footer = rect.call("#{showcase} [data-area=\"footer\"] > div")
  card = rect.call("#astryx-component-layout-content-showcase-card")
  near.call(region[0], panel[2]) && near.call(region[2], card[2]) && near.call(region[1], header[3]) && near.call(region[3], footer[1])
end
expect("it publishes the padding it applies as the container padding") { same.call(published.call(main), padding.call(main)) }
expect("a region that fits is no keyboard stop and no group") { stays.call { attributes.call(main) == [ nil, nil, nil ] } }

# The edges by what is beside them, with the inner and outer insets told
# apart on the layout for the reading.
insets = lambda do |layout, value|
  js(<<~JS)
    (() => {
      const root = document.querySelector(#{layout.to_json});
      for (const [name, value] of Object.entries(#{value.to_json})) {
        if (value == null) root.style.removeProperty(name); else root.style.setProperty(name, value);
      }
    })()
  JS
end
told_apart = { "--astryx-layout-padding-inner-x" => "24px", "--astryx-layout-padding-inner-y" => "20px",
               "--astryx-layout-padding-outer-x" => "8px", "--astryx-layout-padding-outer-y" => "4px" }
insets.call(showcase, told_apart)
expect("beside the start panel the inner inset, at the end edge the outer, top and bottom the inner") do
  same.call(padding.call(main), [ 20, 8, 20, 24 ])
end
expect("and what it publishes follows") { same.call(published.call(main), [ 20, 8, 20, 24 ]) }
insets.call(showcase, told_apart.transform_values { nil })

scroll = "#astryx-component-layout-content-scroll"
scroll_layout = "#astryx-component-layout-content-scroll-layout"
insets.call(scroll_layout, told_apart)
expect("with only a header, the top takes the inner inset and the other three the outer") do
  same.call(padding.call(scroll), [ 20, 8, 4, 8 ])
end
insets.call(scroll_layout, told_apart.transform_values { nil })

expect("a header part drawn without a rule lets the top drop its padding; drawn with one it keeps it") do
  js(<<~JS) == [ 0, 16 ]
    (() => {
      const header = document.querySelector('#{showcase} [data-area="header"] > div');
      const region = document.querySelector(#{main.to_json});
      header.dataset.slot = "astryx-component-layout-header";
      const bare = parseFloat(getComputedStyle(region).paddingTop);
      header.dataset.divider = "";
      const ruled = parseFloat(getComputedStyle(region).paddingTop);
      delete header.dataset.slot;
      delete header.dataset.divider;
      return [bare, ruled];
    })()
  JS
end

expect("a region that overflows is a keyboard stop, a group named Content") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }
js("void document.querySelector(#{scroll.to_json}).scrollIntoView({ block: 'center' })")
focus scroll
expect("the keyboard reaches it") { soon.call { js("document.activeElement === document.querySelector(#{scroll.to_json})") } }
press "ArrowDown"
expect("and an arrow key scrolls it") { soon.call { js("document.querySelector(#{scroll.to_json}).scrollTop") > 0 } }
js(%(void document.querySelector(#{scroll.to_json}).firstElementChild.insertAdjacentHTML("beforeend", '<a href="#" id="astryx-component-layout-content-probe-link">Read the full notes</a>')))
expect("holding a link, it stays a group but is no keyboard stop of its own") { soon.call { attributes.call(scroll) == [ "group", "Content", nil ] } }
js(%(void document.getElementById("astryx-component-layout-content-probe-link").remove()))
expect("without it, it is a stop again") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }
js(<<~JS)
  (() => {
    const region = document.querySelector(#{scroll.to_json});
    for (const name of ["role", "aria-label", "tabindex"]) region.removeAttribute(name);
    region.dispatchEvent(new Event("turbo:morph-element", { bubbles: true }));
  })()
JS
expect("a morph that put the server's attributes back is answered again") { soon.call { attributes.call(scroll) == [ "group", "Content", "0" ] } }

width = "#astryx-component-layout-content-width"
width_layout = "#astryx-component-layout-content-width-layout"
expect("under a content width with no panel, the content spans the row") do
  near.call(rect.call(width)[0], rect.call(width_layout)[0]) && near.call(rect.call(width)[2], rect.call(width_layout)[2])
end
expect("and holds what it holds to 360px less its padding, centred, on the header's text") do
  column = rect.call("#{width} > div")
  frame = rect.call(width_layout)
  header = rect.call("#{width_layout} [data-area=\"header\"] > div > div")
  near.call(column[2] - column[0], [ 360, frame[2] - frame[0] ].min - 32) && near.call(column[0] - frame[0], frame[2] - column[2]) &&
    near.call(column[0], header[0] + 16)
end

bleed = "#astryx-component-layout-content-bleed"
expect("padding: 0 takes no padding and publishes none") do
  same.call(padding.call(bleed), [ 0, 0, 0, 0 ]) && same.call(published.call(bleed), [ 0, 0, 0, 0 ])
end
expect("so the muted section inside reaches its edges") do
  section = rect.call("#astryx-component-layout-content-bleed-section")
  region = rect.call(bleed)
  same.call(section, region)
end
shot "at-rest"

js(<<~JS)
  (() => {
    const column = document.querySelector(#{scroll.to_json}).firstElementChild;
    while (column.children.length > 1) column.lastElementChild.remove();
  })()
JS
expect("once its content fits, it is neither a stop nor a group") { soon.call { attributes.call(scroll) == [ nil, nil, nil ] } }
