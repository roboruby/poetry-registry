# frozen_string_literal: true

# The panel is held by what the browser computes: each edge's padding for a
# start and an end panel with and without a header and a footer, the rule on
# the side facing the content, the gap the panel shares with the content
# when it has no rule, its width (and 0), padding: 0, and the scroll region
# its controller makes while the content overflows.

# Polls until the block holds or about five seconds pass.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.1
  end
  held
end
# A computed style's properties for an element, as strings.
style = lambda do |selector, *properties|
  js(<<~JS)
    (() => {
      const computed = getComputedStyle(document.querySelector(#{selector.to_json}));
      return #{properties.to_json}.map((name) => computed.getPropertyValue(name));
    })()
  JS
end
edges = %w[padding-top padding-right padding-bottom padding-left]
width = ->(selector) { js("document.querySelector(#{selector.to_json}).getBoundingClientRect().width") }

nav = "#astryx-component-layout-panel-nav"
expect("a start panel with a header and a footer: the start edge takes the outer inset, the rest the inner, all 16px") do
  style.call(nav, *edges) == %w[16px 16px 16px 16px]
end
expect("it publishes the padding it applies as the container padding") do
  style.call(nav, "--astryx-container-padding-inline-start", "--astryx-container-padding-inline-end",
             "--astryx-container-padding-block-start", "--astryx-container-padding-block-end").map(&:strip).none?(&:empty?)
end
expect("the showcase panel is 140px wide, ruled on its inline end only") do
  (width.call(nav) - 140).abs < 0.5 &&
    style.call(nav, "border-right-width", "border-left-width", "border-top-width", "border-bottom-width") == %w[1px 0px 0px 0px]
end
expect("a panel with role navigation is a landmark named Sections") do
  attr(nav, "role") == "navigation" && attr(nav, "aria-label") == "Sections"
end
expect("the rule is the border colour") do
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.borderTop = "1px solid var(--border)";
      document.body.append(probe);
      const colour = getComputedStyle(probe).borderTopColor;
      probe.remove();
      return colour === getComputedStyle(document.querySelector(#{nav.to_json})).borderRightColor;
    })()
  JS
end
expect("a divider panel takes no margin toward the content") do
  style.call(nav, "margin-left", "margin-right") == %w[0px 0px]
end

# Layout padding step: the layout's own outer inset replaces the outer edges.
folders = "#astryx-component-layout-panel-folders"
details = "#astryx-component-layout-panel-details"
expect("with a header and no footer the top is inner, the bottom outer, still 16px") { style.call(folders, *edges) == %w[16px 16px 16px 16px] }
expect("the end panel is ruled on its inline start only, 120px wide") do
  style.call(details, "border-left-width", "border-right-width") == %w[1px 0px] && (width.call(details) - 120).abs < 0.5
end
expect("the start panel's rule is on its inline end") { style.call(folders, "border-right-width", "border-left-width") == %w[1px 0px] }

# With no header and no footer, the block edges take the outer-y inset; set it
# apart from the inner one to tell them apart.
expect("the top and bottom edges follow the layout's header and footer: inner beside them, outer without") do
  js(<<~JS)
    (() => {
      const layout = document.createElement("div");
      layout.innerHTML = `<div data-slot="astryx-component-layout" #{"data-has-header"}>
        <div data-slot="astryx-component-layout-inner" style="--astryx-layout-padding-inner-y: 7px; --astryx-layout-padding-own-outer-y: 3px; --astryx-layout-padding-inner-x: 5px; --astryx-layout-padding-own-outer-x: 9px">
          <div data-slot="astryx-component-layout-middle"><div data-slot="astryx-component-layout-area" data-area="start"><div data-slot="astryx-component-layout-panel" data-divider id="panel-a"></div></div></div>
        </div></div>
        <div data-slot="astryx-component-layout" data-has-footer>
        <div data-slot="astryx-component-layout-inner" style="--astryx-layout-padding-inner-y: 7px; --astryx-layout-padding-own-outer-y: 3px; --astryx-layout-padding-inner-x: 5px; --astryx-layout-padding-own-outer-x: 9px">
          <div data-slot="astryx-component-layout-middle"><div data-slot="astryx-component-layout-area" data-area="end"><div data-slot="astryx-component-layout-panel" data-divider id="panel-b"></div></div></div>
        </div></div>`;
      document.body.append(layout);
      const read = (id) => { const c = getComputedStyle(document.getElementById(id)); return [c.paddingTop, c.paddingRight, c.paddingBottom, c.paddingLeft].join(" "); };
      const answer = [read("panel-a"), read("panel-b")];
      layout.remove();
      return answer.join("|") === "7px 5px 3px 9px|3px 9px 7px 5px";
    })()
  JS
end

# No divider, no padding, a width: the panel and the content share one gap.
gap = "#astryx-component-layout-panel-scroll"
expect("without a divider the panel's margin toward the content is the inner inset taken back") do
  style.call(gap, "margin-right", "margin-left", "border-right-width") == %w[-16px 0px 0px]
end
expect("the content starts 16px inside the panel's box, so the content's own padding is the one gap") do
  js(<<~JS)
    (() => {
      const panel = document.querySelector(#{gap.to_json}).getBoundingClientRect();
      const content = document.querySelector('#astryx-component-layout-panel-gap [data-area="content"]').getBoundingClientRect();
      return Math.abs(content.left - (panel.right - 16)) < 0.5;
    })()
  JS
end
expect("the panel is 112px wide") { (width.call(gap) - 112).abs < 0.5 }

# The scroll region.
expect("a panel whose list overflows becomes a group named Content, a keyboard stop") do
  soon.call { attr(gap, "role") == "group" && attr(gap, "aria-label") == "Content" && attr(gap, "tabindex") == "0" }
end
expect("a panel that fits is not a stop") do
  js("(() => { const panel = document.querySelector(#{folders.to_json}); return !panel.hasAttribute('tabindex') && !panel.hasAttribute('role'); })()")
end
expect("the overflowing panel scrolls on its own") do
  js("(() => { const panel = document.querySelector(#{gap.to_json}); return getComputedStyle(panel).overflowY === 'auto' && panel.scrollHeight > panel.clientHeight; })()")
end
expect("a host role keeps only its own label: the navigation panel never becomes a group") do
  sleep 0.3
  attr(nav, "role") == "navigation" && attr(nav, "aria-label") == "Sections"
end

# padding: 0 is edge to edge.
flush = "#astryx-component-layout-panel-flush"
expect("padding: 0 takes no padding on any edge and publishes 0") do
  style.call(flush, *edges) == %w[0px 0px 0px 0px] &&
    js(<<~JS) == %w[0px 0px 0px 0px]
      (() => {
        const panel = document.querySelector(#{flush.to_json});
        const probe = document.createElement("div");
        probe.style.cssText = "position:absolute;width:var(--astryx-container-padding-inline-start);height:var(--astryx-container-padding-block-end);padding-left:var(--astryx-container-padding-inline-end);padding-top:var(--astryx-container-padding-block-start)";
        panel.append(probe);
        const c = getComputedStyle(probe);
        const answer = [c.width, c.height, c.paddingLeft, c.paddingTop];
        probe.remove();
        return answer;
      })()
    JS
end
expect("padding: 0 takes no margin toward the content and is ruled on its inline start") do
  style.call(flush, "margin-left", "margin-right", "border-left-width") == %w[0px 0px 1px]
end

# width: 0 zeroes the inline padding and clips.
zero = "#astryx-component-layout-panel-zero"
expect("width: 0 is a panel of no width with no inline padding, clipped") do
  style.call(zero, "padding-left", "padding-right", "overflow-x") == %w[0px 0px clip] && width.call(zero) < 2
end
expect("width: 0 takes no shared-gap margin and is not a scroll stop") do
  style.call(zero, "margin-right") == %w[0px] && attr(zero, "tabindex").nil?
end
expect("the width is a rule in a <style> block, never an attribute") do
  js("(() => { const panel = document.querySelector(#{nav.to_json}); return !panel.hasAttribute('style') && [...document.querySelectorAll('style')].some((s) => s.textContent.includes('data-astryx-component-layout-panel-width')); })()")
end
shot("panel")
