# frozen_string_literal: true

# The first card: its buttons move the number by their value, Decrease
# stops where the next step would pass min:, and a slider tunes the spring
# and shows the setting beside its label.
number = "#rolling-number-spring"
shown = -> { attr(number, "data-community--cult-ui-rolling-number-value-value").to_f }

expect("the number starts at 1,000") { shown.call == 1000 }
click text: "Increase"
expect("Increase adds its 500") { shown.call == 1500 }
4.times { click text: "Decrease" }
expect("four Decreases take 300 each") { shown.call == 300 }
expect("Decrease is disabled where another step would pass the minimum of 200") do
  js(%(document.querySelector('[commandfor="rolling-number-spring"][command="--decrement"]').disabled))
end
click text: "Increase"
expect("and is enabled again once there is room") do
  !js(%(document.querySelector('[commandfor="rolling-number-spring"][command="--decrement"]').disabled))
end

mass = 'output[data-cult-ui-rolling-number-spring="mass"]'
expect("the mass reads 1 beside its label") { text(mass) == "1" }
focus '[role="slider"]'
press "ArrowRight"
expect("a step of the mass slider shows as 1.1") { text(mass) == "1.1" }
expect("and reaches the number's spring") { attr(number, "data-community--cult-ui-rolling-number-mass-value").to_f == 1.1 }
