# frozen_string_literal: true

# The footer is held by what the browser computes: the rule it draws and
# the data-divider the layout reads agree in every case the demo shows
# (divider: true, divider: false over a default of true, unset under a
# default of true, of false and of none, and unset in a layout nested in
# one whose default is true), and the content above it keeps or drops its
# bottom padding with them. The inner box pads 16px when nothing publishes
# the layout's inset, publishes what it applies, holds to the layout's
# content width, and takes the padding step and the height.
rect = lambda do |selector|
  js("(() => { const box = document.querySelector(#{selector.to_json}).getBoundingClientRect(); " \
     "return [box.left, box.top, box.right, box.bottom]; })()")
end
computed = lambda do |selector, property|
  js("getComputedStyle(document.querySelector(#{selector.to_json})).getPropertyValue(#{property.to_json}).trim()")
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
paddings = ->(selector) { %w[top right bottom left].map { computed.call(selector, "padding-#{_1}") } }
inner_of = ->(footer) { "#{footer} > [data-slot=\"astryx-component-layout-footer-inner\"]" }

showcase = "#astryx-component-layout-footer-showcase-footer"
showcase_layout = "#astryx-component-layout-footer-showcase"
expect("divider: true draws a 1px solid rule along the top edge only, and marks it with data-divider") do
  computed.call(showcase, "border-top-width") == "1px" && computed.call(showcase, "border-top-style") == "solid" &&
    %w[bottom left right].all? { computed.call(showcase, "border-#{_1}-width") == "0px" } && attr(showcase, "data-divider") == "true"
end
expect("the rule is the border token") do
  js(<<~JS)
    (() => {
      const footer = document.querySelector(#{showcase.to_json});
      const probe = document.createElement("div");
      probe.style.color = "var(--border)";
      footer.append(probe);
      const token = getComputedStyle(probe).color;
      probe.remove();
      return token === getComputedStyle(footer).borderTopColor;
    })()
  JS
end
expect("with nothing publishing the layout's inset, the inner box pads 16px on every edge") do
  paddings.call(inner_of.call(showcase)) == %w[16px 16px 16px 16px]
end
expect("the inner box publishes the padding it applies, for what bleeds to its edges") do
  %w[inline-start inline-end block-start block-end].all? { resolved.call(inner_of.call(showcase), "--astryx-container-padding-#{_1}") == "16px" }
end
expect("the footer spans the layout at its bottom edge, keeps its height (the rule, 16px, the 32px row, 16px) and does not shrink") do
  footer = rect.call(showcase)
  layout = rect.call(showcase_layout)
  near.call(footer[0], layout[0]) && near.call(footer[2], layout[2]) && near.call(footer[3], layout[3]) &&
    near.call(footer[3] - footer[1], 65) && computed.call(showcase, "flex-shrink") == "0"
end
expect("Cancel and Save sit at the inline end of the padded row, Save last") do
  row = rect.call(inner_of.call(showcase))
  save = rect.call("#{showcase} [data-slot=\"button\"]:last-of-type")
  near.call(save[2], row[2] - 16) && text("#{showcase} [data-slot=\"button\"]:last-of-type") == "Save"
end
expect("the header above composes as the header part, ruled") do
  attr("#{showcase_layout} [data-slot=\"astryx-component-layout-header\"]", "data-divider") == "true"
end

width_layout = "#astryx-component-layout-footer-width"
width_footer = "#astryx-component-layout-footer-width-footer"
expect("with content_width: 360, the footer's rule spans the layout while its inner box is held to 360px and centred over the content") do
  frame = rect.call(width_layout)
  footer = rect.call(width_footer)
  inner = rect.call(inner_of.call(width_footer))
  content = rect.call("#{width_layout} [data-area=\"content\"]")
  near.call(footer[0], frame[0]) && near.call(footer[2], frame[2]) &&
    near.call(inner[2] - inner[0], [ 360, frame[2] - frame[0] ].min) && near.call(inner[0], content[0]) && near.call(inner[2], content[2])
end

# Each case of the rule: the footer's own rule, its data-divider, the row's
# flush variable the layout sets from it, and the content stand-in's bottom
# padding that reads that variable.
{
  "follows" => [ true, "unset under default_has_dividers: true" ],
  "declines" => [ false, "divider: false over a default of true" ],
  "nested" => [ true, "unset in a layout without a default, nested in one whose default is true" ],
  "false-default" => [ false, "unset under default_has_dividers: false" ],
  "no-default" => [ false, "unset where no layout sets a default" ]
}.each do |name, (ruled, what)|
  layout = "#astryx-component-layout-footer-#{name}"
  footer = "#{layout} [data-slot=\"astryx-component-layout-footer\"]"
  middle = "#{layout} > [data-slot=\"astryx-component-layout-inner\"] > [data-slot=\"astryx-component-layout-middle\"]"
  content = "#{middle} > [data-area=\"content\"] > p"
  expect("#{what}: #{ruled ? "the rule is drawn and marked" : "no rule and no mark"}, and the content #{ruled ? "keeps" : "drops"} its bottom padding") do
    [ computed.call(footer, "border-top-width") == (ruled ? "1px" : "0px"),
      attr(footer, "data-divider") == (ruled ? "true" : nil),
      computed.call(middle, "--astryx-layout-flush-block-end") == (ruled ? "" : "0px"),
      computed.call(content, "padding-bottom") == (ruled ? "16px" : "0px") ].all?
  end
end
expect("the nested layout sets no default, and the one around it sets true") do
  attr("#astryx-component-layout-footer-nested", "data-default-has-dividers").nil? &&
    attr("#astryx-component-layout-footer-outer", "data-default-has-dividers") == "true"
end
expect("on the whole page, a footer draws its rule exactly when it carries data-divider") do
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="astryx-component-layout-footer"]'))
      .every((footer) => (getComputedStyle(footer).borderTopWidth === "1px") === footer.hasAttribute("data-divider"))
  JS
end

pages = "#astryx-component-layout-footer-pages-footer"
expect("padding: 2 pads every edge 8px and publishes it") do
  paddings.call(inner_of.call(pages)) == %w[8px 8px 8px 8px] &&
    %w[inline-start inline-end block-start block-end].all? { resolved.call(inner_of.call(pages), "--astryx-container-padding-#{_1}") == "8px" }
end
expect("height: 44 holds the shell to 44px through its own <style> block") do
  box = rect.call(pages)
  near.call(box[3] - box[1], 44) && attr(pages, "data-astryx-component-layout-footer-height").to_s.length == 12 &&
    js("document.querySelectorAll(#{"#{pages} > style".to_json}).length") == 1
end
expect("label: and role: name the landmark") { attr(pages, "aria-label") == "Pages" && attr(pages, "role") == "navigation" }
expect("divider: false draws no rule and the content above it ends at the bar's own top padding") do
  attr(pages, "data-divider").nil? && computed.call(pages, "border-top-width") == "0px" &&
    computed.call("#astryx-component-layout-footer-pages [data-area=\"content\"] > div", "padding-bottom") == "0px"
end
shot "at-rest"
