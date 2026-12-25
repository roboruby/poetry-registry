# frozen_string_literal: true

# A link switched off with disabled: true is the original's disabled link:
# it has no href, so a click goes nowhere and Tab passes it, and it reads
# in the muted text colour at full strength (Poetry dims a disabled link
# to half, the original pales it by colour alone), still underlined, with
# a default cursor and no hover look, in light and in dark. A live link
# beside it keeps the link colour, thickens under the pointer and follows
# its href.
scope = "react-aria-css-link"
off = %(.#{scope} [data-slot="link"][aria-disabled="true"])
first = %(.#{scope} [data-slot="link"][href])
look = lambda do |target|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.querySelector(#{target.to_json}));
      return { colour: style.color, opacity: style.opacity, cursor: style.cursor,
               line: style.textDecorationLine, thickness: style.textDecorationThickness };
    })()
  JS
end
# What a colour token resolves to in the scheme the page is in, read off a swatch.
token = lambda do |name|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("span");
      swatch.style.color = #{"var(#{name})".to_json};
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).color;
      swatch.remove();
      return colour;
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

expect("one link in the demo is switched off") { count(off) == 1 }
expect("it is an anchor that says it is a link, with no href and no tab stop of its own") do
  js(%(((link) => [link.tagName, link.getAttribute("role"), link.hasAttribute("href"), link.hasAttribute("tabindex")].join(" "))(document.querySelector(#{off.to_json})))) ==
    "A link false false"
end

rest = look.call(off)
expect("it reads in the muted text colour") { rest["colour"] == token.call("--muted-foreground") }
expect("at full strength") { rest["opacity"] == "1" }
expect("still underlined, with a default cursor") { rest["line"] == "underline" && rest["cursor"] == "default" }
expect("a live link wears the link colour, another one, and a pointer") do
  live = look.call(first)
  live["colour"] == token.call("--chart-5") && live["colour"] != rest["colour"] && live["cursor"] == "pointer"
end

# The control: with the restyle off, the same link wears Poetry's own
# disabled look, so the full strength above is the restyle's doing.
restyled.call(false)
expect("with the restyle off, Poetry dims the same link") do
  js(%(getComputedStyle(document.querySelector('[data-slot="link"][aria-disabled="true"]')).opacity)).to_f < 1
end
restyled.call(true)
expect("and with it back the link is at full strength again") { look.call(off)["opacity"] == "1" }

dark.call(true)
night = look.call(off)
expect("in dark it reads in that scheme's muted colour, at full strength") do
  night["colour"] == token.call("--muted-foreground") && night["colour"] != rest["colour"] && night["opacity"] == "1"
end
dark.call(false)

hover first
wait 0.4
expect("a live link thickens its underline under the pointer") { look.call(first)["thickness"] == "1.5px" }
hover off
wait 0.4
expect("the disabled link does not") { look.call(off)["thickness"] == rest["thickness"] && rest["thickness"] != "1.5px" }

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
click first
wait 0.3
expect("a click on a live link asks the page to follow its href") { follows.call == %(["#"]) }

# Tab from the first link stops at each live link in turn and leaves the
# demo after the last: the disabled link, which follows it, is passed.
focus first
stops = [ js("document.activeElement.innerText.trim()") ]
5.times do
  press "Tab"
  inside = js(%(((element) => !!element && !!element.closest(#{".#{scope}".to_json}) && element.innerText.trim())(document.activeElement)))
  break unless inside

  stops << inside
end
note "tab stops", stops
expect("Tab stops at the four live links and passes the disabled one") { stops == [ "getting started guide", "release notes", "GitHub", "Link" ] }
