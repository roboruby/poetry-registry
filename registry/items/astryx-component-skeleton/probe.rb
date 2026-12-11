# frozen_string_literal: true

# The restyle is held by what the browser computes: the pulse is the
# port's keyframes (not Poetry's pulse) over 550ms, played up and back,
# each index steps the delay by 100ms, every radius class gives its
# corner, the default is the container corner, and motion stops under
# reduced motion.
read = lambda do |selector|
  js(<<~JS)
    (() => {
      const el = document.querySelector(#{selector.to_json});
      const s = getComputedStyle(el);
      return [s.animationName, s.animationDuration, s.animationDirection, s.animationDelay, s.animationTimingFunction, s.borderTopLeftRadius, el.getAttribute("aria-hidden")].join("|");
    })()
  JS
end
radius = ->(name) { read.call("#astryx-component-skeleton-radius-#{name}").split("|")[5] }

media = ->(motion) { @page.command("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: motion } ]) }
reduced = read.call("#astryx-component-skeleton-avatar").split("|")
expect("under reduced motion the skeleton runs no animation") { reduced[0] == "none" }
media.call("no-preference")
avatar = read.call("#astryx-component-skeleton-avatar").split("|")
expect("the pulse is the port's keyframes, not Poetry's") { avatar[0] == "community-astryx-component-skeleton-fade" }
expect("the pulse lasts 550ms, up and back, linear") { avatar[1] == "0.55s" && avatar[2] == "alternate" && avatar[4] == "linear" }
expect("index 0 waits 1000ms") { avatar[3] == "1s" }
expect("index 3 waits 1300ms") { read.call("#astryx-component-skeleton-stagger-3").split("|")[3] == "1.3s" }
expect("a skeleton is hidden from assistive technology") { avatar[6] == "true" }

# Radii in px, from the theme's own tokens.
token = lambda do |name|
  js(%((() => { const d = document.createElement("div"); d.style.borderRadius = "var(#{name})"; document.body.append(d); const r = getComputedStyle(d).borderTopLeftRadius; d.remove(); return r; })()))
end
expect("none and 0 are square") { radius.call("none") == "0px" && radius.call("0") == "0px" }
expect("1 is the inner corner") { radius.call("1") == token.call("--radius-sm") }
expect("2 is the element corner") { radius.call("2") == token.call("--radius-md") }
expect("3 and 4 are the container corner") { radius.call("3") == token.call("--radius-xl") && radius.call("4") == radius.call("3") }
expect("the default is the container corner") { radius.call("default") == token.call("--radius-xl") }
expect("rounded is a pill") { radius.call("rounded").to_f > 1000 }

expect("a size utility beats the 100% default") { js(%(document.querySelector("#astryx-component-skeleton-radius-2").getBoundingClientRect().width)).to_f == 56.0 }

media.call("reduce")
note("frozen opacity", js(%(getComputedStyle(document.querySelector("#astryx-component-skeleton-avatar")).opacity)))
