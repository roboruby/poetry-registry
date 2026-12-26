# frozen_string_literal: true

# The restyle is held by what the browser computes: the whole trail is the
# page's foreground at weight 500 on a 14px/20px line, a link does not change
# on hover, the current page is the same colour and weight as the links, the
# crumbs sit 10px apart at desktop width, the separator is 14px and the
# ellipsis a 36px square holding a 16px icon. In dark the colour is still the
# page's foreground.
soon = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end
# What a value resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-breadcrumb").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
look = lambda do |selector, index = 0|
  js(<<~JS)
    (() => {
      const element = document.querySelectorAll(#{selector.to_json})[#{index}];
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return { color: style.color, weight: style.fontWeight, size: style.fontSize, line: style.lineHeight,
               gap: style.columnGap, decoration: style.textDecorationLine, cursor: style.cursor,
               width: box.width, height: box.height };
    })()
  JS
end
link = '[data-slot="breadcrumb-link"]'
page = '[data-slot="breadcrumb-page"]'

foreground = token.call("color", "var(--foreground)")
rest = look.call(link)
expect("a link is the page's foreground at weight 500, 14px on a 20px line, a pointer, not underlined") do
  rest["color"] == foreground && rest["weight"] == "500" && rest["size"] == "14px" && rest["line"] == "20px" &&
    rest["cursor"] == "pointer" && rest["decoration"] == "none"
end
hover link
wait 0.4
expect("a link does not change on hover") do
  soon.call { look.call(link).values_at("color", "weight", "decoration") == rest.values_at("color", "weight", "decoration") } &&
    look.call(link)["color"] == foreground
end
current = look.call(page)
expect("the current page is aria-current and the same colour and weight as a link") do
  attr(page, "aria-current") == "page" && current["color"] == rest["color"] && current["weight"] == rest["weight"]
end
expect("the list is 14px at weight 500 with a 10px gap at desktop width") do
  list = look.call('[data-slot="breadcrumb-list"]')
  list["gap"] == "10px" && list["size"] == "14px" && list["weight"] == "500" && list["color"] == foreground
end
expect("an item keeps its own 6px gap") { look.call('[data-slot="breadcrumb-item"]')["gap"] == "6px" }
separator = look.call('[data-slot="breadcrumb-separator"] > svg')
expect("the separator is a 14px glyph in the text colour, the custom one too") do
  separator.values_at("width", "height") == [ 14, 14 ] && separator["color"] == foreground &&
    look.call('[data-slot="breadcrumb-separator"] > svg', 4).values_at("width", "height") == [ 14, 14 ]
end
ellipsis = look.call('[data-slot="breadcrumb-ellipsis"]')
expect("the ellipsis is a 36px square holding a 16px icon") do
  ellipsis.values_at("width", "height") == [ 36, 36 ] &&
    js(%(document.querySelector('[data-slot="breadcrumb-ellipsis"] > svg').getBoundingClientRect().width)) == 16
end

js(%(document.documentElement.classList.add("dark"), true))
expect("in dark the link and the current page are still the page's foreground") do
  soon.call do
    dark = token.call("color", "var(--foreground)")
    look.call(link)["color"] == dark && look.call(page)["color"] == dark && dark != foreground
  end
end
js(%(document.documentElement.classList.remove("dark"), true))
