# frozen_string_literal: true

# The destructive badge is filled with the destructive colour under white
# text, and keeps that in the dark scheme at 60% of the fill.
badge = %([data-slot="badge"][data-variant="destructive"])
style = ->(property) { js(%(getComputedStyle(document.querySelector(#{badge.to_json}))[#{property.to_json}])) }
swatch = lambda do |value|
  js(<<~JS)
    (() => {
      const swatch = document.createElement("div");
      swatch.style.backgroundColor = #{value.to_json};
      document.body.append(swatch);
      const colour = getComputedStyle(swatch).backgroundColor;
      swatch.remove();
      return colour;
    })()
  JS
end
solid = swatch.call("var(--destructive)")
js(%(document.documentElement.classList.remove("dark")))
expect("the destructive badge's fill is the destructive colour") { style.call("backgroundColor") == solid }
expect("its text is white") { style.call("color") == "rgb(255, 255, 255)" }
note("light fill", style.call("backgroundColor"))
js(%(document.documentElement.classList.add("dark")))
expect("in the dark scheme its fill is 60% of the destructive colour") { style.call("backgroundColor").end_with?("/ 0.6)") }
expect("its text stays white in the dark scheme") { style.call("color") == "rgb(255, 255, 255)" }
note("dark fill", style.call("backgroundColor"))
js(%(document.documentElement.classList.remove("dark")))
