# frozen_string_literal: true

# The landing page is held by what the browser computes as well as by the
# pointer. It is the twelve section blocks in the original's order (the
# navbar, a main element holding the ten middle sections, the footer) on
# the page tint, with each id the navbar links to present once and no id
# twice, and every controller the sections name connected. The demo frames
# the page at a window's height and the page scrolls inside the frame: the
# sticky navbar stays at the frame's top, over every section. One
# section's own control, the pricing switch, turns the prices to monthly
# on the shared page; then, from md up, a click on the bar's Pricing link
# brings the pricing section under the bar, and below md the menu button
# opens the panel and its FAQ link closes it and brings the FAQ under the
# bar. The link scrolls in place, as the original's does: no Turbo visit,
# the same page, the prices still monthly. The probe runs at either width
# and checks the one the window shows. Every state that follows an event is
# polled to a deadline.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        x: box.left, y: box.top, width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color, shadow: style.boxShadow, translate: style.translate,
        widths: [style.borderTopWidth, style.borderRightWidth, style.borderBottomWidth, style.borderLeftWidth],
        colors: [style.borderTopColor, style.borderRightColor, style.borderBottomColor, style.borderLeftColor],
        corners: [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius],
        padding: style.padding, font: [style.fontSize, style.lineHeight, style.fontWeight],
        position: style.position, z: style.zIndex, minHeight: style.minHeight
      };
    })()
  JS
end
# What a value resolves to in the page's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".neobrutalism-saas-landing").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end
# Asks until the answer holds or three seconds pass.
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

root = '[data-slot="neobrutalism-saas-landing"]'
frame = '[role="region"][aria-label="Landing page"]'
header = '[data-slot="neobrutalism-saas-navbar"]'
bar = "#{header} > div:first-child"
toggle = ".neobrutalism-saas-navbar-toggle"
menu = "#neobrutalism-saas-navbar-menu"
sections = %w[navbar hero logos features product-tabs how-it-works stats pricing testimonials faq cta footer].map { "neobrutalism-saas-#{_1}" }
anchors = %w[#features #product #pricing #faq]

ink = token.call("color", "var(--foreground)")
tint = token.call("background-color", "light-dark(hsl(214 95% 93%), oklch(29.12% 0.0633 270.86))")

# Where the bar and a section sit, measured from the top of the frame's
# scrolling box: the header's top, its height, and the section's top.
placed = lambda do |target|
  js(<<~JS)
    (() => {
      const frame = document.querySelector(#{frame.to_json});
      const inner = frame.getBoundingClientRect().top + frame.clientTop;
      const bar = document.querySelector(#{header.to_json}).getBoundingClientRect();
      const section = document.querySelector(#{target.to_json}).getBoundingClientRect();
      return [bar.top - inner, bar.height, section.top - inner];
    })()
  JS
end
# The section sits at its 64px scroll margin, its top within the bar's 4px
# rule, and the bar is still at the top of the frame.
under_bar = lambda do |target|
  top, height, section = placed.call(target)
  top.abs < 0.5 && (height - 68).abs < 0.5 && (section - 64).abs < 1.5 && (section - height).abs <= 4.5
end

# Composition.
expect("the page is the navbar, a main element and the footer") do
  js("Array.from(document.querySelector(#{root.to_json}).children).map((element) => element.tagName.toLowerCase())") == %w[header main footer]
end
expect("the twelve sections sit in the original's order") do
  js(<<~JS) == sections
    (() => {
      const root = document.querySelector(#{root.to_json});
      const names = #{sections.to_json};
      const parts = [root.querySelector(":scope > header"), ...root.querySelectorAll(":scope > main > *"), root.querySelector(":scope > footer")];
      return parts.map((part) => Array.from(part.classList).find((name) => names.includes(name)) || part.tagName);
    })()
  JS
end
expect("main holds the ten middle sections, four of them with the ids the navbar links to") do
  js("Array.from(document.querySelectorAll(#{"#{root} > main > *".to_json})).map((element) => element.tagName.toLowerCase() + (element.id ? '#' + element.id : ''))") ==
    [ "section", "section", "section#features", "section#product", "section", "section", "section#pricing", "section", "section#faq", "section" ]
end
expect("each id the navbar links to is on the page exactly once") do
  anchors.all? { count(_1) == 1 } && js("Array.from(document.querySelectorAll(#{"#{header} a[href^='#']".to_json})).map((link) => link.getAttribute('href'))").uniq.sort == [ "#", *anchors ].sort
end
expect("no id is written twice on the page") do
  ids = js("Array.from(document.querySelectorAll(#{"#{root} [id]".to_json})).map((element) => element.id)")
  note("ids on the page", ids.size)
  ids.size == ids.uniq.size
end
expect("every controller the sections name has connected") do
  poll.call do
    wanted = js(<<~JS)
      (() => {
        const wanted = new Set();
        document.querySelectorAll(#{"#{root} [data-controller]".to_json}).forEach((element) =>
          element.getAttribute("data-controller").split(/\\s+/).filter(Boolean).forEach((id) => wanted.add(id)));
        return Array.from(wanted).sort();
      })()
    JS
    connected = js("Array.from(new Set(window.Stimulus.controllers.map((controller) => controller.identifier)))")
    missing = wanted - connected
    note("controllers on the page", wanted.join(" ")) if missing.empty?
    missing.empty? && wanted.include?("community--neobrutalism-saas-navbar") && wanted.include?("community--neobrutalism-saas-pricing")
  end
end
expect("the page is the tint with the theme's text at weight 500, and no minimum height") do
  now = look.call(root)
  now["background"] == tint && now["color"] == ink && now["font"][2] == "500" && %w[0px auto].include?(now["minHeight"])
end
expect("the frame scrolls the page, which is no wider than the frame") do
  js("(() => { const frame = document.querySelector(#{frame.to_json}); " \
     "return frame.scrollHeight > frame.clientHeight * 4 && frame.scrollWidth <= frame.clientWidth && frame.scrollTop === 0; })()")
end
expect("at rest the header is sticky at the top of the frame, z-index 40") do
  now = look.call(header)
  now["position"] == "sticky" && now["z"] == "40" && placed.call(header)[0].abs < 0.5
end

# One section's control on the shared page: the pricing switch, turned to
# monthly before the navbar is used, so the visit can be seen to keep it.
pricing = '[data-slot="neobrutalism-saas-pricing"]'
switch = "#{pricing} [role=\"switch\"]"
plans = lambda do
  js("Array.from(document.querySelectorAll(#{"#{pricing} [data-slot=\"card\"]".to_json})).map((card) => " \
     "Array.from(card.querySelectorAll('[data-community--neobrutalism-saas-pricing-target=\"text\"]')).map((element) => element.textContent.trim()))")
end
at_rest = [ [ "$0", "Free forever" ], [ "$10", "$120 billed yearly" ], [ "$19", "$228 billed yearly" ] ]
by_month = [ [ "$0", "Free forever" ], [ "$12", "Billed monthly" ], [ "$24", "Billed monthly" ] ]
monthly = -> { attr(switch, "aria-checked") == "false" && plans.call == by_month }
yearly = -> { attr(switch, "aria-checked") == "true" && plans.call == at_rest }
expect("at rest the switch is on and the plans read their yearly prices") { yearly.call }
js(%(void document.querySelector(#{switch.to_json}).scrollIntoView({block: "center"})))
wait(0.2)
click switch
expect("a click on the switch turns the plans to their monthly prices") { poll.call { monthly.call } }

# Back to the top of the frame, and a watch on the page: a Turbo visit, or
# a body rendered anew, would drop what the visitor changed.
js(<<~JS)
  (() => {
    document.querySelector(#{frame.to_json}).scrollTop = 0;
    window.scrollTo(0, 0);
    window.landingVisits = 0;
    document.addEventListener("turbo:visit", () => { window.landingVisits += 1; });
    window.landingPricing = document.querySelector(#{pricing.to_json});
  })()
JS
expect("back at the top of the frame") { poll.call { js("document.querySelector(#{frame.to_json}).scrollTop") == 0 } }
kept = lambda do
  js("window.landingVisits === 0 && window.landingPricing === document.querySelector(#{pricing.to_json}) && window.landingPricing.isConnected") &&
    monthly.call
end

if visible?(toggle)
  # Below md: the menu button.
  expect("the bar's links are hidden and the menu button shows") do
    js("Array.from(document.querySelectorAll(#{"#{bar} nav a".to_json})).every((link) => link.getBoundingClientRect().width === 0)")
  end
  expect("at rest the panel is closed and the button named Open menu") do
    attr(toggle, "aria-expanded") == "false" && !visible?(menu) && attr(toggle, "aria-label") == "Open menu"
  end
  click toggle
  expect("a click on the menu button opens the panel, the button expanded and named Close menu") do
    poll.call { attr(toggle, "aria-expanded") == "true" && visible?(menu) && attr(toggle, "aria-label") == "Close menu" }
  end
  expect("the open panel shows the four links") do
    js("Array.from(document.querySelectorAll(#{"#{menu} nav > a".to_json})).map((link) => link.getAttribute('href'))") == anchors
  end
  click "#{menu} nav > a[href=\"#faq\"]"
  expect("a click on the panel's FAQ link closes the panel") do
    poll.call { attr(toggle, "aria-expanded") == "false" && !visible?(menu) && attr(toggle, "aria-label") == "Open menu" }
  end
  expect("and brings the FAQ under the bar, the bar still at the top of the frame") { poll.call { under_bar.call("#faq") } }
else
  # From md up: the links in the bar.
  expect("the menu button and its panel are hidden, the four links show") do
    !visible?(toggle) && !visible?(menu) &&
      js("Array.from(document.querySelectorAll(#{"#{bar} nav a".to_json})).filter((link) => link.getBoundingClientRect().width > 0).map((link) => link.getAttribute('href'))") == anchors
  end
  click "#{bar} nav a[href=\"#pricing\"]"
  expect("a click on Pricing brings the pricing section under the bar, the bar still at the top of the frame") do
    poll.call { under_bar.call("#pricing") }
  end
end
expect("the frame scrolled to get there, and the address names the section") do
  js("document.querySelector(#{frame.to_json}).scrollTop") > 1000 && %w[#pricing #faq].include?(js("location.hash"))
end
expect("the link scrolled in place: no Turbo visit, the same page, the plans still monthly") { kept.call }

js(%(void document.querySelector(#{switch.to_json}).scrollIntoView({block: "center"})))
wait(0.2)
click switch
expect("a second click on the switch brings the yearly prices back") { poll.call { yearly.call } }

# The sticky bar paints over every section that scrolls under it: the
# hero's stars, the logo marquee, the pricing, the testimonial marquee and
# the call to action's waves.
over = lambda do |target|
  js(<<~JS)
    (() => {
      const frame = document.querySelector(#{frame.to_json});
      const section = document.querySelector(#{target.to_json});
      frame.scrollTop += section.getBoundingClientRect().top - frame.getBoundingClientRect().top - frame.clientTop - 20;
      const header = document.querySelector(#{header.to_json});
      const bar = header.getBoundingClientRect();
      const y = bar.top + bar.height / 2;
      return [0.02, 0.25, 0.5, 0.75, 0.98].every((at) => header.contains(document.elementFromPoint(bar.left + bar.width * at, y)));
    })()
  JS
end
%w[hero logos pricing testimonials cta].each do |part|
  expect("scrolled under the bar, the #{part} section is painted below it") do
    poll.call { over.call(".neobrutalism-saas-#{part}") && placed.call(header)[0].abs < 0.5 }
  end
end
