# frozen_string_literal: true

# The value reads in the locale's number format: the server writes it from
# the host's I18n (the pilot host's English: 100%, 0°), and the controller
# writes each new value from the same separator and percentage format,
# which it is handed as values. Handed a German format, a key press on the
# alpha slider reads "99 %".
slider = %(Array.from(document.querySelectorAll('[data-slot="react-aria-css-colorslider"]')).find((root) => root.textContent.includes("Red opacity")))
output = -> { js(%((#{slider}).querySelector('[data-slot="react-aria-css-colorslider-output"]').textContent)) }
valuetext = -> { js(%((#{slider}).querySelector('input[type="range"]').getAttribute("aria-valuetext"))) }
prefix = "data-community--react-aria-css-colorslider"

expect("the server writes the hue and the alpha in the host's format") do
  js(%(document.querySelector('[data-slot="react-aria-css-colorslider-output"]').textContent)) == "0°" && output.call == "100%"
end
expect("it hands the controller the locale's separator and percentage format") do
  js(%((#{slider}).getAttribute("#{prefix}-separator-value"))) == "." && js(%((#{slider}).getAttribute("#{prefix}-percent-value"))) == "%n%"
end
js(%((#{slider}).setAttribute("#{prefix}-percent-value", "%n %")))
js(%((#{slider}).querySelector('input[type="range"]').focus()))
press "ArrowLeft"
expect("a key press writes the new value in the format it was handed") { output.call == "99 %" && valuetext.call == "99 %" }
