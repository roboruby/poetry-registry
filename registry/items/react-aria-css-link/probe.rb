# frozen_string_literal: true

# A live link wears the theme's primary, the colour Poetry's own link
# wears, in light and in dark, and reads at 4.5:1 or better on the page in
# both (the chart colour it wore before was 2.24:1 in dark). It thickens
# under the pointer, takes the pressed colour while held down, follows its
# href, and on keyboard focus draws the original's 2px outline in place of
# Poetry's ring.
#
# A link switched off with disabled: true is the original's disabled link:
# it has no href, so a click goes nowhere and Tab passes it, and it reads
# in the muted text colour at full strength (Poetry dims a disabled link
# to half, the original pales it by colour alone), still underlined, with
# a default cursor and no hover look, in light and in dark.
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
# The contrast of an element's words on what is painted behind them, as
# WCAG counts it, from the two colours as the browser paints them.
contrast = lambda do |target|
  js(<<~JS)
    (() => {
      const canvas = document.createElement("canvas");
      canvas.width = canvas.height = 1;
      const context = canvas.getContext("2d", { willReadFrequently: true });
      const painted = (colour) => {
        context.clearRect(0, 0, 1, 1);
        context.fillStyle = colour;
        context.fillRect(0, 0, 1, 1);
        return Array.from(context.getImageData(0, 0, 1, 1).data);
      };
      const light = (colour) => painted(colour).slice(0, 3)
        .map((value) => value / 255)
        .map((value) => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4))
        .reduce((sum, value, index) => sum + value * [0.2126, 0.7152, 0.0722][index], 0);
      const link = document.querySelector(#{target.to_json});
      let behind = link;
      while (behind && painted(getComputedStyle(behind).backgroundColor)[3] === 0) behind = behind.parentElement;
      if (!behind) return 0;
      const [upper, lower] = [light(getComputedStyle(link).color), light(getComputedStyle(behind).backgroundColor)].sort((a, b) => b - a);
      return Math.round(((upper + 0.05) / (lower + 0.05)) * 100) / 100;
    })()
  JS
end
# What keyboard focus draws on the element that has it.
focused = lambda do
  js(<<~JS)
    (() => {
      const link = document.activeElement;
      const style = getComputedStyle(link);
      return { words: link.innerText.trim(), keyboard: link.matches(":focus-visible"),
               outline: [style.outlineWidth, style.outlineStyle, style.outlineColor].join(" "),
               style: style.outlineStyle, shadow: style.boxShadow };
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
day = look.call(first)
expect("it reads in the muted text colour") { rest["colour"] == token.call("--muted-foreground") }
expect("at full strength") { rest["opacity"] == "1" }
expect("still underlined, with a default cursor") { rest["line"] == "underline" && rest["cursor"] == "default" }
expect("a live link wears the theme's primary, another colour, and a pointer") do
  day["colour"] == token.call("--primary") && day["colour"] != rest["colour"] && day["cursor"] == "pointer"
end
note "a live link on the page in light", [ day["colour"], contrast.call(first) ]
expect("and reads at 4.5:1 or better on the page") { contrast.call(first) >= 4.5 }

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
evening = look.call(first)
expect("in dark a live link wears that scheme's primary, which is another colour") do
  evening["colour"] == token.call("--primary") && evening["colour"] != day["colour"]
end
note "a live link on the page in dark", [ evening["colour"], contrast.call(first) ]
expect("and reads at 4.5:1 or better on the dark page") { contrast.call(first) >= 4.5 }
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

# Pressed: the pointer held down on a live link. The colour is primary mixed
# a fifth of the way to the foreground, read here off a swatch.
mixed = js(<<~JS)
  (() => {
    const swatch = document.createElement("span");
    swatch.style.color = "color-mix(in oklab, var(--primary) 80%, var(--foreground))";
    document.body.append(swatch);
    const colour = getComputedStyle(swatch).color;
    swatch.remove();
    return colour;
  })()
JS
x, y = js(%(((box) => [box.x + box.width / 2, box.y + box.height / 2])(document.querySelector(#{first.to_json}).getBoundingClientRect())))
@page.mouse.move(x: x, y: y)
@page.mouse.down
wait 0.5
held = look.call(first)["colour"]
@page.mouse.up
wait 0.5
note "pressed", [ held, mixed ]
expect("held down, a live link takes the pressed colour, primary mixed with the foreground") { held == mixed }
expect("and wears primary again when let go") { look.call(first)["colour"] == day["colour"] }

# Keyboard focus. The original draws a 2px outline in its focus colour and
# nothing else; Poetry's own link draws a 3px ring, a box shadow. With the
# restyle off the same focused link shows that ring and no outline, so the
# two readings can tell one from the other.
focus first
press "Tab"
wait 0.3
ring = focused.call
note "keyboard focus", ring
expect("Tab moves to the next link and draws a 2px outline in the ring colour") do
  ring["words"] == "release notes" && ring["keyboard"] && ring["outline"] == "2px solid #{token.call("--ring")}"
end
expect("with no ring of Poetry's round it") { ring["shadow"] == "none" }
restyled.call(false)
plain = focused.call
expect("with the restyle off, the same focused link shows Poetry's ring and no outline") do
  plain["words"] == "release notes" && plain["style"] == "none" && plain["shadow"] != "none"
end
restyled.call(true)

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
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-css-link [data-slot="link"]' ]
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
expect("with motion reduced a link's underline thickens at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.2s" ]
end
