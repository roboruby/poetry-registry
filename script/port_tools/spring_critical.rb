# frozen_string_literal: true

# Converts a duration spring with bounce 0 (critically damped) to
# stiffness and damping as motion's findSpring resolves it (adapted here:
# mass 1, velocity 0), for script/spring_easing to turn into a CSS easing.
#   ruby script/port_tools/spring_critical.rb DURATION_SECONDS
SAFE_MIN = 1e-3

duration = Float(ARGV[0]).clamp(0.01, 10.0)
envelope = ->(freq) { -SAFE_MIN + (Math.exp(-freq * duration) * ((freq * duration) + 1)) }
derivative = ->(freq) { Math.exp(-freq * duration) * (-freq * duration * duration) }
freq = 5 / duration
12.times { freq -= envelope.call(freq) / derivative.call(freq) }
stiffness = freq * freq
puts format("stiffness %.1f damping %.2f", stiffness, 2 * Math.sqrt(stiffness))
