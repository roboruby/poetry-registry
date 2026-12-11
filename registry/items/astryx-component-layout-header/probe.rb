# frozen_string_literal: true

# The header is held by what the browser computes: the rule it draws and
# the data-divider the layout reads agree in every case the demo shows
# (divider: true, divider: false over a default of true, unset under a
# default of true, of false and of none, and unset in a layout nested in
# one whose default is true), and the content under it keeps or drops its
# top padding with them. The inner box pads 16px when nothing publishes
# the layout's inset, publishes what it applies, and takes the padding
# steps and the height.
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
inner_of = ->(header) { "#{header} > [data-slot=\"astryx-component-layout-header-inner\"]" }

showcase = "#astryx-component-layout-header-showcase-header"
showcase_layout = "#astryx-component-layout-header-showcase"
expect("divider: true draws a 1px solid rule along the bottom edge only, and marks it with data-divider") do
  computed.call(showcase, "border-bottom-width") == "1px" && computed.call(showcase, "border-bottom-style") == "solid" &&
    %w[top left right].all? { computed.call(showcase, "border-#{_1}-width") == "0px" } && attr(showcase, "data-divider") == "true"
end
expect("the rule is the border token") do
  js(<<~JS)
    (() => {
      const header = document.querySelector(#{showcase.to_json});
      const probe = document.createElement("div");
      probe.style.color = "var(--border)";
      header.append(probe);
      const token = getComputedStyle(probe).color;
      probe.remove();
      return token === getComputedStyle(header).borderBottomColor;
    })()
  JS
end
expect("with nothing publishing the layout's inset, the inner box pads 16px on every edge") do
  paddings.call(inner_of.call(showcase)) == %w[16px 16px 16px 16px]
end
expect("the inner box publishes the padding it applies, for what bleeds to its edges") do
  %w[inline-start inline-end block-start block-end].all? { resolved.call(inner_of.call(showcase), "--astryx-container-padding-#{_1}") == "16px" }
end
expect("the header spans the layout, keeps its height (16px, the 32px row, 16px and the rule) and does not shrink") do
  header = rect.call(showcase)
  layout = rect.call(showcase_layout)
  near.call(header[0], layout[0]) && near.call(header[2], layout[2]) && near.call(header[1], layout[1]) &&
    near.call(header[3] - header[1], 65) && computed.call(showcase, "flex-shrink") == "0"
end
expect("the actions sit at the inline end of the padded row") do
  row = rect.call(inner_of.call(showcase))
  last = rect.call("#{showcase} [data-slot=\"button\"]:last-of-type")
  near.call(last[2], row[2] - 16)
end
expect("without a content width the inner box is not held") { computed.call(inner_of.call(showcase), "max-width") == "none" }

# Each case of the rule: the header's own rule, its data-divider, the row's
# flush variable the layout sets from it, and the content stand-in's top
# padding that reads that variable.
{
  "follows" => [ true, "unset under default_has_dividers: true" ],
  "declines" => [ false, "divider: false over a default of true" ],
  "nested" => [ true, "unset in a layout without a default, nested in one whose default is true" ],
  "false-default" => [ false, "unset under default_has_dividers: false" ],
  "no-default" => [ false, "unset where no layout sets a default" ]
}.each do |name, (ruled, what)|
  layout = "#astryx-component-layout-header-#{name}"
  header = "#{layout} [data-slot=\"astryx-component-layout-header\"]"
  middle = "#{layout} > [data-slot=\"astryx-component-layout-inner\"] > [data-slot=\"astryx-component-layout-middle\"]"
  content = "#{middle} > [data-area=\"content\"] > p"
  expect("#{what}: #{ruled ? "the rule is drawn and marked" : "no rule and no mark"}, and the content #{ruled ? "keeps" : "drops"} its top padding") do
    [ computed.call(header, "border-bottom-width") == (ruled ? "1px" : "0px"),
      attr(header, "data-divider") == (ruled ? "true" : nil),
      computed.call(middle, "--astryx-layout-flush-block-start") == (ruled ? "" : "0px"),
      computed.call(content, "padding-top") == (ruled ? "16px" : "0px") ].all?
  end
end
expect("the nested layout sets no default, and the one around it sets true") do
  attr("#astryx-component-layout-header-nested", "data-default-has-dividers").nil? &&
    attr("#astryx-component-layout-header-outer", "data-default-has-dividers") == "true"
end
expect("on the whole page, a header draws its rule exactly when it carries data-divider") do
  js(<<~JS)
    Array.from(document.querySelectorAll('[data-slot="astryx-component-layout-header"]'))
      .every((header) => (getComputedStyle(header).borderBottomWidth === "1px") === header.hasAttribute("data-divider"))
  JS
end

tabs = "#astryx-component-layout-header-tabs-header"
expect("padding_block_end: 0 takes the bottom padding alone, and the published block end follows it") do
  paddings.call(inner_of.call(tabs)) == %w[16px 16px 0px 16px] &&
    resolved.call(inner_of.call(tabs), "--astryx-container-padding-block-end") == "0px" &&
    resolved.call(inner_of.call(tabs), "--astryx-container-padding-block-start") == "16px"
end
expect("the current tab's underline meets the rule") do
  underline = rect.call("#{tabs} [aria-current=\"page\"]")
  header = rect.call(tabs)
  near.call(underline[3], header[3] - 1)
end

toolbar = "#astryx-component-layout-header-toolbar-header"
expect("padding: 3 pads every edge 12px and publishes it") do
  paddings.call(inner_of.call(toolbar)) == %w[12px 12px 12px 12px] &&
    %w[inline-start inline-end block-start block-end].all? { resolved.call(inner_of.call(toolbar), "--astryx-container-padding-#{_1}") == "12px" }
end
expect("height: 56 holds the shell to 56px through its own <style> block") do
  box = rect.call(toolbar)
  near.call(box[3] - box[1], 56) && attr(toolbar, "data-astryx-component-layout-header-height").to_s.length == 12 &&
    js("document.querySelectorAll(#{"#{toolbar} > style".to_json}).length") == 1
end
expect("label: and role: name the landmark") { attr(toolbar, "aria-label") == "Selection actions" && attr(toolbar, "role") == "region" }
expect("divider: false draws no rule and the content under it starts at the toolbar's own bottom padding") do
  attr(toolbar, "data-divider").nil? && computed.call(toolbar, "border-bottom-width") == "0px" &&
    computed.call("#astryx-component-layout-header-toolbar [data-area=\"content\"] > div", "padding-top") == "0px"
end
shot "at-rest"
