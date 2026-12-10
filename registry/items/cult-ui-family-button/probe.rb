# frozen_string_literal: true

# The button starts closed: a plus, content hidden. A press opens the
# panel and shows the music player's tabs, the toggle now an X named Close
# player; Spotify's tab shows its panel; a press on the X closes it and
# hides the content; Enter on the focused toggle opens it again.
root = "#demo [data-slot=\"cult-ui-family-button\"]"
toggle = "#{root} [data-slot=\"cult-ui-family-button-toggle\"]"
box = "#{root} [data-slot=\"cult-ui-family-button-box\"]"
size = ->(what) { js("Math.round(document.querySelector(#{box.to_json}).getBoundingClientRect().#{what})") }

expect("the button is closed at load, with one toggle named Open player") do
  attr(toggle, "aria-expanded") == "false" && attr(toggle, "aria-label") == "Open player" && count(toggle) == 1
end
expect("it is 72 px square with the player hidden") { size.call(:width) == 64 && size.call(:height) == 64 && !visible?(text: "Spotify") }

click toggle
expect("a press opens it and the toggle reads Close player") do
  attr(toggle, "aria-expanded") == "true" && attr(toggle, "aria-label") == "Close player" && attr(root, "data-state") == "expanded"
end
expect("the box is 196 by 250") { size.call(:width) == 196 && size.call(:height) == 250 }
expect("the player's tabs are shown") { visible?(text: "Apple") && visible?(text: "Spotify") }
expect("with the Apple Music logo first") { visible?("#{root} svg[aria-label=\"Apple Music\"]") }
expect("the open toggle shows the X and the plus is gone") do
  js("getComputedStyle(document.querySelector(#{(toggle + " [data-slot=\"cult-ui-family-button-close\"]").to_json})).display") == "block" &&
    js("getComputedStyle(document.querySelector(#{(toggle + " [data-slot=\"cult-ui-family-button-plus\"]").to_json})).display") == "none"
end

click text: "Spotify"
expect("Spotify's tab is chosen and its logo shows") do
  visible?("#{root} svg[aria-label=\"Spotify\"]") && !visible?("#{root} svg[aria-label=\"Apple Music\"]")
end

click toggle
expect("a press on the X closes it") { attr(toggle, "aria-expanded") == "false" && attr(root, "data-state") == "collapsed" }
expect("the content is hidden and the box 64 px square again") do
  !visible?(text: "Spotify") && size.call(:width) == 64 && size.call(:height) == 64
end

focus toggle
press "Enter"
expect("Enter on the focused toggle opens it") { attr(toggle, "aria-expanded") == "true" && visible?(text: "Apple") }
expect("and the toggle keeps the focus") { active.include?("cult-ui-family-button-toggle") }
press "Space"
expect("Space closes it") { attr(toggle, "aria-expanded") == "false" }
