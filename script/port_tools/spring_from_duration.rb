# frozen_string_literal: true

# Converts a duration/bounce spring to stiffness and damping the way the
# motion library resolves it (its findSpring, adapted here: mass 1,
# velocity 0), for script/spring_easing to turn into a CSS easing. It
# returns NaN at bounce 0: use spring_critical.rb beside it for that.
#   ruby script/port_tools/spring_from_duration.rb DURATION_SECONDS BOUNCE
SAFE_MIN = 1e-3

def angular(freq, ratio) = freq * Math.sqrt(1 - (ratio * ratio))

def find_spring(duration, bounce)
  ratio = [ 1 - bounce, 0.05 ].max
  duration = duration.clamp(0.01, 10.0)
  envelope = lambda do |freq|
    decay = freq * ratio
    SAFE_MIN - (decay / angular(freq, ratio) * Math.exp(-decay * duration))
  end
  derivative = lambda do |freq|
    decay = freq * ratio
    e = ratio * ratio * freq * freq * duration
    f = Math.exp(-decay * duration)
    g = angular(freq * freq, ratio)
    factor = (-envelope.call(freq) + SAFE_MIN).positive? ? -1 : 1
    factor * -e * f / g
  end
  freq = 5 / duration
  11.times { freq -= envelope.call(freq) / derivative.call(freq) }
  stiffness = freq * freq
  [ stiffness, ratio * 2 * Math.sqrt(stiffness) ]
end

stiffness, damping = find_spring(Float(ARGV[0]), Float(ARGV[1]))
puts format("stiffness %.1f damping %.2f", stiffness, damping)
