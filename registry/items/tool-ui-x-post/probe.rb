# frozen_string_literal: true

# The original's colours, as the theme's tokens: the verified mark is blue
# (info), Share's hover is the same blue over a tenth of it, and Like's
# hover is the pink a liked post's Like wears. A screenshot is taken at
# rest, so only a hover shows these.
share = '[data-tool-ui-id="x2"] button[aria-label="Share"]'
like = '[data-tool-ui-id="x2"] button[aria-label="Like"]'
liked = '[data-tool-ui-id="x1"] button[aria-label="Like"]'
badge = '[data-tool-ui-id="x1"] svg[aria-label="Verified account"]'
color = ->(target, property = "color") { js(%(getComputedStyle(document.querySelector(#{target.to_json})).#{property})) }
# The colour a class or a style paints, read off a scratch element that wears it.
painted = lambda do |klass, property, style = nil|
  js(<<~JS)
    (() => {
      const sample = document.createElement("span");
      sample.className = #{klass.to_json};
      if (#{style.to_json}) sample.style.backgroundColor = #{style.to_json};
      document.body.append(sample);
      const value = getComputedStyle(sample).#{property};
      sample.remove();
      return value;
    })()
  JS
end

info = painted.call("text-info", "color")
note("info", info)
expect("the verified mark is the info blue") { color.call(badge) == info }
expect("Share at rest is not") { color.call(share) != info }
hover share
wait 0.4
expect("Share's hover is the info blue over a tenth of it") do
  color.call(share) == info && color.call(share, "backgroundColor") == painted.call("", "backgroundColor", "color-mix(in oklab, var(--color-info) 10%, transparent)")
end
hover like
wait 0.4
expect("Like's hover is the pink a liked post's Like wears") do
  color.call(like) == color.call(liked) && color.call(like) != info && color.call(like) != color.call(share)
end
