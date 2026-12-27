# frozen_string_literal: true

# A crumb switched off, a block item holding poetry_link(disabled: true), is
# the original's disabled crumb: it has no href, so a click goes nowhere
# and Tab passes it, and it is drawn like the current crumb, in the crumbs'
# colour at full strength (Poetry dims a disabled link to half and colours
# it as a link), with no underline and a default cursor, on the crumbs'
# line at their size, in light and in dark. The trail's page stays its only
# aria-current. A trail switched off whole, the original's isDisabled,
# keeps no tab stop at all.
scope = "react-aria-tailwind-breadcrumbs"
trail = ->(nth) { ".#{scope} > div:nth-child(#{nth})" }
off = %(#{trail.call(2)} [data-slot="breadcrumb-item"] > [data-slot="link"][aria-disabled="true"])
page = %(#{trail.call(2)} [data-slot="breadcrumb-page"])
home = %(#{trail.call(2)} [data-slot="breadcrumb-link"])
look = lambda do |target|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{target.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return { colour: style.color, opacity: style.opacity, cursor: style.cursor, line: style.textDecorationLine,
               underline: style.textDecorationColor, size: style.fontSize, weight: style.fontWeight,
               top: box.top, height: box.height };
    })()
  JS
end
# The restyle taken off the demo and put back, and the page's scheme.
restyled = lambda do |on|
  js(%((() => { (window.probedRoot ||= document.querySelector(#{".#{scope}".to_json})).classList.toggle(#{scope.to_json}, #{on}); })()))
  wait 0.5
end
dark = lambda do |on|
  js(%((() => { document.documentElement.classList.toggle("dark", #{on}); })()))
  wait 0.5
end

expect("the second trail holds one crumb switched off, the third two") do
  count(off) == 1 && count(%(#{trail.call(3)} [data-slot="breadcrumb-item"] > [data-slot="link"][aria-disabled="true"])) == 2
end
expect("it is an anchor that says it is a link, with no href, no tab stop of its own and no aria-current") do
  js(<<~JS) == "A link false false false"
    ((link) => [link.tagName, link.getAttribute("role"), link.hasAttribute("href"), link.hasAttribute("tabindex"),
                link.hasAttribute("aria-current")].join(" "))(document.querySelector(#{off.to_json}))
  JS
end
expect("each trail's page is its only aria-current") do
  (1..3).all? do |nth|
    js(%(((marked) => marked.length === 1 && marked[0].getAttribute("data-slot") === "breadcrumb-page" && marked[0].getAttribute("aria-current") === "page")
         (document.querySelectorAll(#{"#{trail.call(nth)} [aria-current]".to_json}))))
  end
end

rest = look.call(off)
current = look.call(page)
expect("it wears the crumbs' colour, the current crumb's and a live crumb's") do
  rest["colour"] == current["colour"] && rest["colour"] == look.call(home)["colour"]
end
expect("at full strength") { rest["opacity"] == "1" }
expect("with no underline and a default cursor, as the current crumb") do
  rest["line"] == "none" && rest["cursor"] == "default" && current["line"] == "none" && current["cursor"] == "default"
end
expect("on the crumbs' line, at their size and weight") do
  rest["top"] == current["top"] && rest["height"] == current["height"] && rest["size"] == current["size"] && rest["weight"] == current["weight"]
end
expect("a live crumb is underlined, with a pointer") { look.call(home)["line"] == "underline" && look.call(home)["cursor"] == "pointer" }

# The control: with the restyle off, the same crumb wears Poetry's own
# disabled link, so the strength and the colour above are the restyle's doing.
restyled.call(false)
bare = js(%(((style) => ({ opacity: style.opacity, colour: style.color }))(getComputedStyle(document.querySelector('[data-slot="breadcrumb-item"] > [data-slot="link"][aria-disabled="true"]')))))
expect("with the restyle off, Poetry dims the same crumb and colours it as a link") { bare["opacity"].to_f < 1 && bare["colour"] != rest["colour"] }
restyled.call(true)
expect("and with it back the crumb is at full strength again") { look.call(off)["opacity"] == "1" }

dark.call(true)
night = look.call(off)
expect("in dark it wears that scheme's crumb colour, at full strength") do
  night["colour"] == look.call(page)["colour"] && night["colour"] != rest["colour"] && night["opacity"] == "1"
end
dark.call(false)

soft = look.call(home)["underline"]
hover home
wait 0.4
expect("a live crumb's underline firms up under the pointer") { look.call(home)["underline"] != soft }
hover off
wait 0.4
expect("the disabled crumb draws none") { look.call(off)["line"] == "none" }

# What the page is asked to follow: every click that reaches an anchor with
# an href, held back so the demo stays where it is. (The host's Turbo takes
# a click on href="#" as a visit and the address never shows it.)
js(<<~JS)
  (() => {
    window.probedFollows = [];
    document.addEventListener("click", (event) => {
      const link = event.target.closest("a[href]");
      if (link) { window.probedFollows.push(link.getAttribute("href")); event.preventDefault(); }
    }, true);
  })()
JS
follows = -> { js("JSON.stringify(window.probedFollows)") }
before = js("location.href")
click off
wait 0.3
expect("a click on it goes nowhere") { follows.call == "[]" && js("location.href") == before }
expect("and it cannot be given focus") do
  js(%(((link) => { link.focus(); return document.activeElement !== link; })(document.querySelector(#{off.to_json}))))
end
click home
wait 0.3
expect("a click on a live crumb asks the page to follow its href") { follows.call == %(["#"]) }

# Tab from the first trail's first crumb stops at each live crumb in turn:
# the second trail's disabled crumb is passed, and the third trail, switched
# off whole, is passed altogether.
focus %(#{trail.call(1)} [data-slot="breadcrumb-link"])
where = <<~JS
  ((element) => {
    const held = element && element.closest(#{".#{scope} > div".to_json});
    return !!held && (Array.from(held.parentElement.children).indexOf(held) + 1) + " " + element.innerText.trim();
  })(document.activeElement)
JS
stops = [ js(where) ]
6.times do
  press "Tab"
  inside = js(where)
  break unless inside

  stops << inside
end
note "tab stops", stops
expect("Tab stops at the live crumbs alone") { stops == [ "1 Home", "1 React Aria", "2 Home", "2 Navigation" ] }
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-tailwind-breadcrumbs [data-slot="breadcrumb-link"]' ]
lengths = lambda do |setting|
  js(<<~JS)
    (() => {
      const root = document.documentElement;
      if (#{setting.to_json}) root.dataset.motion = #{setting.to_json};
      const read = #{parts_that_move.to_json}.map((part) => getComputedStyle(document.querySelector(part)).transitionDuration);
      delete root.dataset.motion;
      return read;
    })()
  JS
end
expect("with motion reduced a crumb's underline firms up at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.15s" ]
end
