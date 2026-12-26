# frozen_string_literal: true

# The restyle is held by what the browser computes as well as by clicks:
# the fill is the theme's primary, the three heights are 28, 32 and 36px
# with 8px by 12px of padding, a disabled button sits at half opacity and
# takes no click, a busy one keeps its width and its full strength, and
# keyboard focus, never a click, draws a 2px outline 3px off the button,
# in the destructive colour on a destructive button.
look = lambda do |id|
  js(<<~JS)
    (() => {
      const button = document.getElementById(#{id.to_json});
      const style = getComputedStyle(button);
      const box = button.getBoundingClientRect();
      return {
        background: style.backgroundColor, image: style.backgroundImage, color: style.color,
        height: box.height, width: box.width, padding: style.padding, gap: style.columnGap,
        radius: style.borderTopLeftRadius, border: style.borderTopWidth, shadow: style.boxShadow,
        opacity: style.opacity, transition: style.transitionProperty, duration: style.transitionDuration,
        outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
      };
    })()
  JS
end
# What a token resolves to in the demo's own scheme, read off a probe element.
token = lambda do |property, value|
  js(<<~JS)
    (() => {
      const probe = document.createElement("div");
      probe.style.setProperty(#{property.to_json}, #{value.to_json});
      document.querySelector(".astryx-component-button").append(probe);
      const answer = getComputedStyle(probe).getPropertyValue(#{property.to_json});
      probe.remove();
      return answer;
    })()
  JS
end

primary = look.call("astryx-component-button-primary")
expect("the primary's fill is the theme's primary") { primary["background"] == token.call("background-color", "var(--primary)") }
expect("its words are the primary's foreground") { primary["color"] == token.call("color", "var(--primary-foreground)") }
expect("a medium button is 32px tall, padded 8px by 12px, with an 8px gap") do
  primary["height"] == 32 && primary["padding"] == "8px 12px" && primary["gap"] == "8px"
end
expect("its corners are 8px, with no border and no shadow") do
  primary["radius"] == "8px" && primary["border"] == "0px" && primary["shadow"] == "none"
end
expect("it moves background, colour, opacity and transform, at once with motion reduced") do
  %w[background-color background-image color opacity transform].all? { primary["transition"].include?(_1) } && primary["duration"] == "0s"
end
expect("a small button is 28px tall and a large one 36px") do
  look.call("astryx-component-button-small")["height"] == 28 && look.call("astryx-component-button-large")["height"] == 36
end
expect("the square icon buttons are 28 and 36px on a side") do
  small = look.call("astryx-component-button-icon-small")
  large = look.call("astryx-component-button-icon-large")
  [ small["width"], small["height"], large["width"], large["height"] ] == [ 28, 28, 36, 36 ]
end
expect("a large button's icon is 20px") do
  js(%(document.querySelector("#astryx-component-button-icon-large svg").getBoundingClientRect().width)) == 20
end
expect("the destructive fill is the theme's destructive") do
  look.call("astryx-component-button-destructive")["background"] == token.call("background-color", "var(--destructive)")
end

# Hover paints the 5% tint over the fill; a disabled button takes none.
hover "#astryx-component-button-secondary"
expect("hover layers a tint over the secondary's fill") do
  look.call("astryx-component-button-secondary")["image"].start_with?("linear-gradient")
end
js(<<~JS)
  (() => {
    window.astryxComponentButtonClicks = { primary: 0, disabled: 0 };
    document.getElementById("astryx-component-button-primary").addEventListener("click", () => window.astryxComponentButtonClicks.primary++);
    document.getElementById("astryx-component-button-disabled").addEventListener("click", () => window.astryxComponentButtonClicks.disabled++);
    return true;
  })()
JS
disabled = look.call("astryx-component-button-disabled")
expect("a disabled button sits at half opacity") { disabled["opacity"] == "0.5" }
click "#astryx-component-button-disabled"
expect("clicking it does nothing") { js("window.astryxComponentButtonClicks.disabled").zero? }
expect("and hovering it paints no tint") { look.call("astryx-component-button-disabled")["image"] == "none" }

# A click focuses the button without the outline; the keyboard draws it.
click "#astryx-component-button-primary"
expect("an enabled button takes its click") { js("window.astryxComponentButtonClicks.primary") == 1 }
expect("a click draws no focus outline") { look.call("astryx-component-button-primary")["outline"][0] == "none" }
press "Tab"
expect("Tab moves to the secondary button") { attr(":focus", "id") == "astryx-component-button-secondary" }
ring = look.call("astryx-component-button-secondary")["outline"]
expect("keyboard focus draws a 2px solid outline 3px off, in the ring colour") do
  ring == [ "solid", "2px", "3px", token.call("color", "var(--ring)") ]
end
press "Tab"
press "Tab"
expect("the destructive button's outline is the destructive colour") do
  attr(":focus", "id") == "astryx-component-button-destructive" &&
    look.call("astryx-component-button-destructive")["outline"][3] == token.call("color", "var(--destructive)")
end

# Loading keeps the width and the strength, and centres the spinner.
busy = look.call("astryx-component-button-loading")
expect("a busy button keeps the width of its words") { busy["width"] == primary["width"] }
expect("and is not dimmed") { busy["opacity"] == "1" }
expect("its words are hidden") do
  js(%(getComputedStyle(document.querySelector('#astryx-component-button-loading [data-slot="label"]')).color)) == "rgba(0, 0, 0, 0)"
end
expect("its spinner sits in the middle, in the button's text colour") do
  js(<<~JS)
    (() => {
      const button = document.getElementById("astryx-component-button-loading");
      const ring = button.querySelector('[data-slot="spinner"] svg');
      const outer = button.getBoundingClientRect();
      const inner = ring.getBoundingClientRect();
      const middle = (box) => [box.left + box.width / 2, box.top + box.height / 2];
      const [a, b] = [middle(outer), middle(inner)];
      return Math.abs(a[0] - b[0]) < 0.5 && Math.abs(a[1] - b[1]) < 0.5 &&
        getComputedStyle(ring).color === getComputedStyle(button).color;
    })()
  JS
end

# In dark the destructive's words take the page's dark, as the original's do.
js(%(document.documentElement.classList.add("dark"), true))
expect("in dark the destructive's words are the page's background") do
  look.call("astryx-component-button-destructive")["color"] == token.call("color", "var(--background)")
end
js(%(document.documentElement.classList.remove("dark"), true))

# A button that is a tooltip's trigger wears the same look as a plain one of
# its variant and size, outline included, and its tooltip still opens.
tipped_look = lambda do |id|
  js(<<~JS)
    (() => {
      const style = getComputedStyle(document.getElementById(#{id.to_json}));
      return {
        height: style.height, radius: style.borderTopLeftRadius, background: style.backgroundColor,
        weight: style.fontWeight, outline: [style.outlineStyle, style.outlineWidth, style.outlineOffset, style.outlineColor]
      };
    })()
  JS
end
tipped_text = tipped_look.call("astryx-component-button-tip-text")
plain_text = tipped_look.call("astryx-component-button-secondary")
expect("a secondary button with a tooltip has the plain secondary's height, corners, fill and weight") do
  tipped_text.slice("height", "radius", "background", "weight") == plain_text.slice("height", "radius", "background", "weight")
end
expect("a ghost icon button with a tooltip is 32px tall with the 8px corners, a clear fill and a medium weight") do
  tipped_icon = tipped_look.call("astryx-component-button-tip-icon")
  tipped_icon["height"] == "32px" && tipped_icon["radius"] == "8px" && tipped_icon["background"] == "rgba(0, 0, 0, 0)" && tipped_icon["weight"] == "500"
end
js(%(document.getElementById("astryx-component-button-tip-text").focus(), true))
expect("keyboard focus on a tooltip's button draws the plain button's outline") do
  attr(":focus", "id") == "astryx-component-button-tip-text" &&
    tipped_look.call("astryx-component-button-tip-text")["outline"] == [ "solid", "2px", "3px", token.call("color", "var(--ring)") ]
end
hover "#astryx-component-button-tip-icon"
expect("hovering a tooltip's button still opens its tooltip") do
  js(%(document.getElementById("astryx-component-button-tip-icon").hasAttribute("data-popup-open")))
end

# A pressed-state toggle that is a tooltip's trigger is not a button: it keeps
# off the button's primary fill, while a tooltip trigger without aria-pressed
# still takes it.
guard = lambda do |pressed|
  js(<<~JS)
    (() => {
      const host = document.querySelector(".astryx-component-button");
      const probe = document.createElement("button");
      probe.setAttribute("data-slot", "tooltip-trigger");
      probe.setAttribute("data-variant", "default");
      if (#{pressed}) probe.setAttribute("aria-pressed", "false");
      host.append(probe);
      const fill = getComputedStyle(probe).backgroundColor;
      probe.remove();
      return fill;
    })()
  JS
end
primary_fill = look.call("astryx-component-button-primary")["background"]
expect("a tooltip trigger carrying aria-pressed does not take the primary fill") { guard.call(true) != primary_fill }
expect("a tooltip trigger without aria-pressed still takes the primary fill") { guard.call(false) == primary_fill }

# A toast trigger (a button stamping a toast) takes the button look of its
# variant: a secondary one has the plain secondary's fill.
toast_fill = js(<<~JS)
  (() => {
    const host = document.querySelector(".astryx-component-button");
    const probe = document.createElement("button");
    probe.setAttribute("data-slot", "toast-trigger");
    probe.setAttribute("data-variant", "secondary");
    host.append(probe);
    const fill = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return fill;
  })()
JS
expect("a toast trigger takes the secondary fill") do
  toast_fill == look.call("astryx-component-button-secondary")["background"] && toast_fill != "rgba(0, 0, 0, 0)"
end
