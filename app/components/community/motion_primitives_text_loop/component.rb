# frozen_string_literal: true

module Community
  module MotionPrimitivesTextLoop
    # A line of text that swaps through a list of phrases in place. The
    # items are server-rendered and stacked in one cell by poetry_word_rotate,
    # so the first shows before any script runs and the line never reflows.
    # variants: and transition: take the original's own: the initial,
    # animate and exit looks become custom properties the item's stylesheet
    # gives a waiting, showing and leaving phrase, eased by the transition
    # (a spring as a linear() easing over its settling time). mode: :wait
    # holds the next phrase until the last has left, trigger: false keeps
    # the first phrase still, and each turn dispatches
    # community--motion-primitives-text-loop:change with { index }, the
    # original's onIndexChange.
    #
    # Adapted from motion-primitives/text-loop (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # swaps one child in and out with a presence animation; this composes
    # poetry-motion's word rotate, which slides the items with CSS.
    #
    # @example Items with markup of their own
    #   <%= motion_primitives_text_loop do |loop| %>
    #     <% loop.with_item { safe_join([poetry_icon(name: :zap), "Fast"]) } %>
    #     <% loop.with_item { safe_join([poetry_icon(name: :feather), "Simple"]) } %>
    #   <% end %>
    # @example
    #   <%= motion_primitives_text_loop(items: ["Fast", "Simple"], class: "font-medium") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_loop

      MODES = %i[pop_layout sync wait].freeze
      VAR = "--motion-primitives-text-loop"
      # The looks this port reads, in the original's keys.
      LOOKS = %w[opacity x y scale scaleX scaleY rotate rotateX rotateY filter].freeze
      # The original's looks and transition, once either is given.
      LOOK = {
        "initial" => { "y" => 20, "opacity" => 0 },
        "animate" => { "y" => 0, "opacity" => 1 },
        "exit" => { "y" => -20, "opacity" => 0 }
      }.freeze

      AGENT_RULES = [
        "The first item is what renders and what a screen reader hears; order the items so the page reads right with only it.",
        "It loops forever, so use it as decoration, never for content a reader must catch.",
        "with_item takes markup in place of items:. It is drawn aria-hidden, so no links or buttons in it; label: is " \
        "what a screen reader hears when the first one's text does not say it.",
        "variants: { initial:, animate:, exit: } (opacity, x, y, scale, rotate, rotateX, rotateY, filter) and transition: " \
        "(duration and ease, or type: \"spring\" with stiffness and damping) take the original's motion values; " \
        "listen for community--motion-primitives-text-loop:change (detail index) where the original took onIndexChange."
      ].freeze

      renders_many :phrases,
                   doc: "The items as markup, in place of items:: with_item (label: what a screen reader hears; other " \
                        "options go on the item).",
                   types: {
                     item: {
                       renders: lambda { |**options, &block|
                         entries << { options: options, content: capture(&block) }
                         nil
                       },
                       as: :item
                     }
                   }

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-text-loop" do
            register
          end
        end
      end

      option :items, :list, default: [], doc: "The phrases, the first one first (at least two); or give each its markup with with_item."
      option :interval, :float, default: 2, doc: "Seconds each phrase shows."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's variants, { initial:, animate:, exit: }, each a look in opacity, x, y, scale, rotate, " \
                  "rotateX, rotateY and filter: a waiting phrase rests at initial, the showing one at animate, the leaving " \
                  "one runs to exit. Left out with transition: given, the original's rise and fade of 20px."
      option :transition, ActiveModel::Type::Value.new,
             doc: "The original's transition: { duration: 0.3 } (its default once variants: is given), an ease, or " \
                  "{ type: \"spring\", stiffness: 900, damping: 80, mass: 10 }."
      option :mode, :symbol, default: :pop_layout,
             doc: "pop_layout or sync: the next phrase comes in as the last leaves; wait: it comes in once the last has left."
      option :trigger, :boolean, default: true, doc: "Whether it loops; false keeps the first phrase still."

      validates :mode, inclusion: { in: MODES }
      validate :motion_shape

      part "motion-primitives-text-loop", "The inline wrapper",
           states: { "data-variants" => "variants: or transition: given: the item's stylesheet runs the phrases",
                     "data-mode" => "wait when the next phrase waits for the last to leave" },
           vars: { "#{VAR}-duration" => "the transition's length (a spring's settling time)",
                   "#{VAR}-easing" => "the transition's timing function (a spring as linear())",
                   "#{VAR}-delay" => "the transition's delay",
                   "#{VAR}-initial-opacity" => "a waiting phrase's opacity; likewise translate, scale, transform and " \
                                                "filter, and the animate- and exit- looks" }

      def rotating_items
        rotate = Poetry::Motion::WordRotate::Component.new(words: items, interval: (interval * 1000).round, rounds: 0,
                                                           animate: trigger)
        return render(rotate) unless phrases?

        render(rotate) do |words|
          entries.each { |entry| words.with_word(**entry[:options]) { entry[:content] } }
        end
      end

      def root_attributes
        motion = variants.present? || transition.present?
        attributes = super({ "data-variants" => (motion ? "" : nil), "data-mode" => (mode == :wait ? "wait" : nil) }.compact)
        attributes["style"] = [ (motion_style if motion), attributes["style"] ].compact_blank.join("; ").presence
        attributes.compact
      end

      private

      # What with_item gave, in order.
      def entries
        @entries ||= []
      end

      # The looks and the transition as the custom properties the stylesheet reads.
      def motion_style
        given = camelized(variants || {})
        seconds, easing, delay = MotionTiming.timing(camelized(transition || { duration: 0.3 }))
        vars = { "duration" => "#{seconds}s", "easing" => easing, "delay" => "#{delay}s" }
        LOOK.each { |state, default| vars.merge!(look(state, given.key?(state) ? given[state] : default)) }
        vars.map { |name, value| "#{VAR}-#{name}: #{value}" }.join("; ")
      end

      def look(state, values)
        scale = values.fetch("scale", 1)
        turns = { "rotateX" => values["rotateX"], "rotateY" => values["rotateY"], "rotateZ" => values["rotate"] }.compact
        {
          "#{state}-opacity" => values.fetch("opacity", 1),
          "#{state}-translate" => "#{length(values["x"])} #{length(values["y"])}",
          "#{state}-scale" => "#{values.fetch("scaleX", scale)} #{values.fetch("scaleY", scale)}",
          "#{state}-transform" => turns.map { |turn, angle| "#{turn}(#{angle.is_a?(Numeric) ? "#{angle}deg" : angle})" }.join(" ").presence || "none",
          "#{state}-filter" => values["filter"] || "none"
        }
      end

      def length(value) = value.is_a?(Numeric) ? "#{value}px" : (value || "0px")

      # The original's keys, given in either case: rotate_x is rotateX.
      def camelized(value)
        case value
        when Hash then value.to_h { |key, inner| [ key.to_s.camelize(:lower), camelized(inner) ] }
        when Array then value.map { camelized(_1) }
        else value
        end
      end

      def motion_shape
        if variants.present?
          given = variants.is_a?(Hash) && camelized(variants)
          unless given && given.keys.all? { LOOK.key?(_1) } && given.values.all?(Hash) &&
                 given.values.flat_map(&:keys).all? { LOOKS.include?(_1) }
            errors.add(:variants, "must be { initial:, animate:, exit: } of #{LOOKS.join(", ")}")
          end
        end
        return if transition.nil?
        return errors.add(:transition, "must be a hash") unless transition.is_a?(Hash)

        MotionTiming.timing(camelized(transition))
      rescue KeyError, NoMethodError
        errors.add(:transition, "takes duration and ease (#{MotionTiming::EASES.keys.join(", ")} or four numbers), " \
                                "or type: \"spring\" with stiffness, damping and mass or bounce and duration")
      end

      # The original's transition as a CSS duration and timing function: a
      # tween's duration and named or cubic ease, or a spring (stiffness,
      # damping and mass; bounce with duration or visualDuration) sampled
      # into linear() over the time it takes to settle within a thousandth.
      # Unset values are the original's defaults: 0.3 s eased out, a spring
      # of 100 and 10, or 0.8 s with a bounce of 0.3.
      module MotionTiming
        EASES = {
          "linear" => "linear", "easeIn" => "cubic-bezier(0.42, 0, 1, 1)", "easeOut" => "cubic-bezier(0, 0, 0.58, 1)",
          "easeInOut" => "cubic-bezier(0.42, 0, 0.58, 1)", "circIn" => "cubic-bezier(0, 0.65, 0.55, 1)",
          "circOut" => "cubic-bezier(0.55, 0, 1, 0.45)", "backIn" => "cubic-bezier(0.31, 0.01, 0.66, -0.59)",
          "backOut" => "cubic-bezier(0.33, 1.53, 0.69, 0.99)"
        }.freeze

        module_function

        # [seconds, timing function, delay seconds] for a transition hash with string keys.
        def timing(transition)
          delay = transition.fetch("delay", 0).to_f
          return [ *spring(transition), delay ] if transition["type"] == "spring"

          ease = transition.fetch("ease", "easeOut")
          curve = ease.is_a?(Array) ? "cubic-bezier(#{ease.join(", ")})" : EASES.fetch(ease.to_s)
          [ transition.fetch("duration", 0.3).to_f, curve, delay ]
        end

        def spring(transition)
          if %w[stiffness damping mass].any? { transition.key?(_1) }
            stiffness = transition.fetch("stiffness", 100).to_f
            damping = transition.fetch("damping", 10).to_f
            mass = transition.fetch("mass", 1).to_f
          elsif transition.key?("visualDuration")
            stiffness = (2 * Math::PI / (transition["visualDuration"].to_f * 1.2))**2
            damping = 2 * (1 - transition.fetch("bounce", 0.3).to_f).clamp(0.05, 1) * Math.sqrt(stiffness)
            mass = 1.0
          elsif %w[duration bounce].any? { transition.key?(_1) }
            stiffness, damping = find(transition.fetch("duration", 0.8).to_f, transition.fetch("bounce", 0.3).to_f)
            mass = 1.0
          else
            stiffness, damping, mass = 100.0, 10.0, 1.0
          end
          curve(stiffness, damping, mass)
        end

        # Stiffness and damping for a spring that settles in duration seconds with this bounce.
        def find(duration, bounce)
          ratio = (1 - bounce).clamp(0.05, 1.0)
          duration = duration.clamp(0.01, 10.0)
          safe = 0.001
          if ratio < 1
            root = Math.sqrt(1 - ratio**2)
            envelope = ->(f) { safe - (f * ratio / (f * root)) * Math.exp(-f * ratio * duration) }
            slope = lambda do |f|
              factor = -envelope.(f) + safe > 0 ? -1 : 1
              factor * (-(ratio**2) * f**2 * duration * Math.exp(-f * ratio * duration)) / (f**2 * root)
            end
          else
            envelope = ->(f) { -safe + Math.exp(-f * duration) * (f * duration + 1) }
            slope = ->(f) { Math.exp(-f * duration) * -f * duration**2 }
          end
          frequency = 5 / duration
          11.times { frequency -= envelope.(frequency) / slope.(frequency) }
          return [ 100.0, 10.0 ] unless frequency.finite?

          stiffness = frequency**2
          [ stiffness, ratio * 2 * Math.sqrt(stiffness) ]
        end

        # The spring from 0 to 1 as [seconds until it settles within a thousandth, linear()].
        def curve(stiffness, damping, mass)
          natural = Math.sqrt(stiffness / mass)
          ratio = damping / (2 * Math.sqrt(stiffness * mass))
          at = lambda do |seconds|
            if ratio < 1
              damped = natural * Math.sqrt(1 - ratio**2)
              1 - Math.exp(-ratio * natural * seconds) * (Math.cos(damped * seconds) + (ratio * natural / damped) * Math.sin(damped * seconds))
            elsif ratio == 1
              1 - Math.exp(-natural * seconds) * (1 + natural * seconds)
            else
              slow = -natural * (ratio - Math.sqrt(ratio**2 - 1))
              fast = -natural * (ratio + Math.sqrt(ratio**2 - 1))
              1 - (fast * Math.exp(slow * seconds) - slow * Math.exp(fast * seconds)) / (fast - slow)
            end
          end
          step = 0.001
          settled = ((0..10_000).reverse_each.find { (1 - at.(_1 * step)).abs > 0.001 }.to_i + 1) * step
          stops = (0..40).map { at.(settled * _1 / 40).round(4) }
          stops[-1] = 1
          [ settled.round(3), "linear(#{stops.join(", ")})" ]
        end
      end
    end
  end
end
