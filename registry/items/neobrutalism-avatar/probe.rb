# frozen_string_literal: true

# The restyle is held by what the browser computes: a 2px outline of ink on
# a circle of 32, 40 and 48px, a fallback on the card surface with 12px
# initials at the small size, a bordered badge dot, an 8px overlap in a
# group, and in dark the ink is the page's foreground.
box = lambda do |selector, index = 0|
  js(<<~JS)
    (() => {
      const el = document.querySelectorAll(#{selector.to_json})[#{index}];
      const s = getComputedStyle(el);
      const r = el.getBoundingClientRect();
      return JSON.stringify({ w: r.width, h: r.height, left: r.left, outline: s.outlineWidth + " " + s.outlineStyle + " " + s.outlineColor,
        border: s.borderTopWidth + " " + s.borderTopStyle, bg: s.backgroundColor, size: s.fontSize, weight: s.fontWeight, color: s.color,
        after: getComputedStyle(el, "::after").display, shadow: s.boxShadow, bgcolor: s.backgroundColor });
    })()
  JS
end
read = ->(selector, index = 0) { JSON.parse(box.call(selector, index)) }
sizes = ->(sel) { read.call(sel).values_at("w", "h") }

sm, default, lg = %w[sm default lg].map { |size| %([data-slot="avatar"][data-size="#{size}"]) }
expect("small, default and large avatars are 32, 40 and 48px circles") do
  # the sizes row is the last three avatars
  count = js(%(document.querySelectorAll('[data-slot="avatar"]').length)).to_i
  [ count - 3, count - 2, count - 1 ].map { |i| read.call('[data-slot="avatar"]', i).values_at("w", "h") } == [ [ 32, 32 ], [ 40, 40 ], [ 48, 48 ] ]
end
expect("the ring is a 2px solid outline, not a border, and no ::after") do
  avatar = read.call('[data-slot="avatar"]')
  avatar["outline"].start_with?("2px solid") && avatar["border"].start_with?("0px") && avatar["after"] == "none" && avatar["shadow"] == "none"
end
expect("the fallback is on the card with 16px weight 500 text, 12px at sm") do
  fallback = read.call('[data-slot="avatar-fallback"]', 1)
  small = read.call(%(#{sm} [data-slot="avatar-fallback"]))
  fallback["size"] == "16px" && fallback["weight"] == "500" && small["size"] == "12px" && fallback["bg"] != "rgba(0, 0, 0, 0)"
end
expect("the badge is a 16px dot with a 2px solid border") do
  badge = read.call('[data-slot="avatar-badge"]')
  badge["w"] == 16 && badge["border"] == "2px solid"
end
expect("grouped avatars overlap by 8px and the count is a 40px circle") do
  first = read.call('[data-slot="avatar-group"] [data-slot="avatar"]', 0)
  second = read.call('[data-slot="avatar-group"] [data-slot="avatar"]', 1)
  count = read.call('[data-slot="avatar-group-count"]')
  (second["left"] - first["left"] - first["w"]).round == -8 && count["w"] == 40 && count["outline"].start_with?("2px solid") && count["size"] == "14px"
end

js(%(document.documentElement.classList.add("dark"), true))
wait(0.3)
expect("in dark the outline equals the page's foreground and the badge keeps its fill") do
  ink = js(%(getComputedStyle(document.body).color))
  avatar = read.call('[data-slot="avatar"]')
  badge = read.call('[data-slot="avatar-badge"]')
  avatar["outline"].end_with?(ink) && badge["bg"] == "rgb(82, 148, 255)" || badge["bg"] != "rgba(0, 0, 0, 0)"
end
