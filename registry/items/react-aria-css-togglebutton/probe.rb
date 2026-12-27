# frozen_string_literal: true

# Quiet is the original's third variant, here the item's class on the
# default toggle. At rest it has no face: no fill, and a ring that is clear.
# Under the pointer it takes a pale tint in a ring of the same colour.
# Pressed, by the pointer or from the keyboard, it wears the primary face's
# fill, as the original's selected quiet button does, and a second press
# takes it off. A disabled one stays bare and does nothing.
quiet = '[data-slot="toggle"].react-aria-css-togglebutton-quiet'
clear = "rgba(0, 0, 0, 0)"
# A toggle's fill, text colour, shadow and outline, by the words on it.
face = lambda do |words|
  js(<<~JS)
    (() => {
      const toggle = Array.from(document.querySelectorAll('[data-slot="toggle"]')).find((one) => one.textContent.trim() === #{words.to_json});
      const style = getComputedStyle(toggle);
      return [style.backgroundColor, style.color, style.boxShadow, style.outlineStyle];
    })()
  JS
end
pressed = ->(nth = 0) { [ attr(quiet, "aria-pressed", nth: nth), attr(quiet, "data-pressed", nth: nth) ] }

expect("the demo shows three quiet toggles: unpressed, pressed and disabled") do
  count(quiet) == 3 && pressed.call(0) == [ "false", nil ] && pressed.call(1) == [ "true", "" ] && !attr(quiet, "disabled", nth: 2).nil?
end
rest = face.call("Quiet")
expect("at rest a quiet toggle has no face: no fill, a clear ring, the page's text colour") do
  rest[0] == clear && rest[2] == "#{clear} 0px 0px 0px 1px" && rest[1] == js("getComputedStyle(document.body).color")
end
expect("a pressed quiet toggle wears the primary face's pressed fill, text and edge") do
  face.call("Quiet pressed") == face.call("Pressed") && face.call("Quiet pressed")[0] != clear
end

hover text: "Quiet"
wait 0.4
hovered = face.call("Quiet")
expect("under the pointer it takes a tint, in a ring of the same colour") do
  hovered[0] != clear && hovered[0] != face.call("Unpressed")[0] && hovered[2] == "#{hovered[0]} 0px 0px 0px 1px"
end

click text: "Quiet"
wait 0.4
expect("a click presses it: aria-pressed and data-pressed say so") { pressed.call(0) == [ "true", "" ] }
expect("and pressed it wears the primary's fill, the pointer still on it") { face.call("Quiet") == face.call("Pressed") }
click text: "Quiet"
wait 0.4
expect("a second click takes the press off, back to the tint under the pointer") do
  pressed.call(0) == [ "false", nil ] && face.call("Quiet") == hovered
end

# Off the toggles, then the keyboard: Space and Enter each toggle it, and
# Tab moves on to the next one with the focus ring drawn.
hover text: "Disabled"
focus '[data-slot="toggle"][data-variant="outline"][data-pressed]'
press "Tab"
wait 0.4
expect("Tab from the toggle before it reaches the quiet one: the focus ring, and still no face") do
  active == "button toggle Quiet" && face.call("Quiet") == [ clear, rest[1], "#{clear} 0px 0px 0px 1px", "solid" ]
end
press " "
wait 0.4
expect("Space presses the focused quiet toggle") { pressed.call(0) == [ "true", "" ] }
expect("and under the focus ring it wears the primary's pressed fill and edge, as one pressed by a click") do
  face.call("Quiet") == face.call("Pressed")[0..2] + [ "solid" ]
end
press "Enter"
wait 0.4
expect("Enter takes the press off, and it is bare again") { pressed.call(0) == [ "false", nil ] && face.call("Quiet")[0] == clear }
press "Tab"
expect("Tab moves to the next quiet toggle, which shows the focus ring") do
  active == "button toggle Quiet pressed" && face.call("Quiet pressed")[3] == "solid"
end

click text: "Quiet disabled"
wait 0.4
bare = face.call("Quiet disabled")
expect("a disabled quiet toggle takes no press and keeps no fill and no ring") do
  attr(quiet, "aria-pressed", nth: 2) == "false" && bare[0] == clear && bare[2] == "none"
end
expect("where a disabled toggle of the primary face is filled") { face.call("Disabled")[0] != clear }

# The dark scheme's pressed rule outweighs the plain disabled one, so a
# disabled toggle is told again there to drop its edge: pressed or not, of
# either face, it is flat, and the quiet ones keep no fill.
js(%(document.documentElement.classList.add("dark")))
wait 0.4
expect("in the dark scheme a disabled pressed toggle is as flat as a disabled one") do
  face.call("Disabled pressed")[0..2] == face.call("Disabled")[0..2] && face.call("Disabled")[2] == "none"
end
expect("and the quiet toggles hold there: bare at rest and disabled, the primary's fill pressed") do
  face.call("Quiet")[0] == clear && face.call("Quiet disabled")[0] == clear && face.call("Quiet disabled")[2] == "none" &&
    face.call("Quiet pressed")[0..2] == face.call("Pressed")[0..2]
end
js(%(document.documentElement.classList.remove("dark")))
# The probe runs with motion reduced: nothing takes time then, unless the page says data-motion="full".
parts_that_move = [ '.react-aria-css-togglebutton [data-slot="toggle"]' ]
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
expect("with motion reduced a toggle's press lands at once, and over the original's time under data-motion=\"full\"") do
  lengths.call(nil) == [ "0s" ] && lengths.call("full") == [ "0.2s" ]
end
