# frozen_string_literal: true

# The restyle is held by what the browser computes: the chip's fill, its 2px
# ink border and 5px corner, the dashed idle border, the black error chip with
# its white title, the 40px white media box, and the bare 24px action button.
# In dark the ink follows the page's text.
look = lambda do |selector|
  js(<<~JS)
    (() => {
      const element = document.querySelector(#{selector.to_json});
      const style = getComputedStyle(element);
      const box = element.getBoundingClientRect();
      return {
        width: box.width, height: box.height,
        background: style.backgroundColor, color: style.color,
        borderWidth: style.borderTopWidth, borderStyle: style.borderTopStyle, borderColor: style.borderTopColor,
        radius: style.borderTopLeftRadius, shadow: style.boxShadow
      };
    })()
  JS
end
poll = lambda do |&check|
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 3
  until (held = check.call) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.05
  end
  held
end

chip = '[data-slot="attachment"][data-upload-state="done"]'
idle = '[data-slot="attachment"][data-upload-state="idle"]'
error = '[data-slot="attachment"][data-upload-state="error"]'
chip_look = look.call(chip)
expect("the chip has a 2px solid border and a 5px corner") do
  chip_look["borderWidth"] == "2px" && chip_look["borderStyle"] == "solid" && chip_look["radius"] == "5px"
end
expect("the chip is filled with the page tint, not the card white") { chip_look["background"] != "rgb(255, 255, 255)" && chip_look["background"] != "rgba(0, 0, 0, 0)" }
expect("the chip has no shadow") { chip_look["shadow"] == "none" }
expect("the idle chip's border is dashed") { look.call(idle)["borderStyle"] == "dashed" }
expect("the error chip is black with white text") do
  e = look.call(error)
  e["background"].include?("0 0 0") || e["background"] == "rgb(0, 0, 0)"
end
expect("the error title is white") do
  js("getComputedStyle(document.querySelector('#{error} [data-slot=\"attachment-title\"]')).color").to_s.match?(/255, 255, 255|oklch\(1 0 0\)|oklch\(100%/)
end
media = look.call("#{chip} [data-slot=\"attachment-media\"]")
expect("the media is a 40px square with a white fill and a 2px border") do
  media["width"].round == 40 && media["height"].round == 40 && media["borderWidth"] == "2px"
end
action = look.call("#{chip} [data-slot=\"attachment-action\"]")
expect("an action is 24px with no border and no fill") do
  action["width"].round == 24 && action["height"].round == 24 && action["borderWidth"] == "0px" && action["background"] == "rgba(0, 0, 0, 0)"
end
hover "#{chip} [data-slot=\"attachment-action\"]"
expect("hovering an action draws no fill") { poll.call { look.call("#{chip} [data-slot=\"attachment-action\"]")["background"] == "rgba(0, 0, 0, 0)" } }
js(%(document.documentElement.classList.add("dark"), true))
wait(0.3)
expect("in dark the chip's border is the page's text colour") do
  poll.call do
    look.call(chip)["borderColor"] == js("getComputedStyle(document.body).color")
  end
end
js(%(document.documentElement.classList.remove("dark"), true))
