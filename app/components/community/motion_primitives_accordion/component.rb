# frozen_string_literal: true

module Community
  module MotionPrimitivesAccordion
    # An accordion that keeps one section open at a time and lets the open
    # one close again. A panel opens by growing its height while its content
    # fades in (effect: :fade, the original's default variants), or fades in
    # while scaling up from 70% (effect: :scale, the original's custom
    # variants demo); closing runs the same motion back. The chevron points
    # up while closed and turns down when its section opens. variants: and
    # transition: take the original's own: the collapsed look and the
    # transition become custom properties the item's keyframes read (a
    # spring as a linear() easing over its settling time), for the panel's
    # height and its content alike. title: takes markup, the original's
    # rich triggers, and indicator: false drops the chevron for one of the
    # host's own.
    #
    # It composes Poetry's accordion (type: :single, collapsible: true), so
    # the open-set machine, the measured height, keyboard roving and the
    # region labelling are Poetry's; this item adds the fade and scale on
    # the panel's content and the chevron's direction. Reduced motion keeps
    # the open and closed states and drops the fade and scale.
    #
    # Adapted from Motion-Primitives' accordion (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example Three sections, the first open
    #   <%= motion_primitives_accordion(open: "getting-started") do |accordion| %>
    #     <% accordion.with_item(value: "getting-started", title: "Getting Started") do %>
    #       <p class="text-muted-foreground">Install and set up.</p>
    #     <% end %>
    #     <% accordion.with_item(value: "advanced", title: "Advanced Usage") { "Variants and transitions." } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_accordion

      EFFECTS = %i[fade scale].freeze

      AGENT_RULES = [
        "Items via with_item(value:, title:) { panel content }; value is the open-state key.",
        "One section is open at a time and its own trigger closes it again; open: names the section " \
        "rendered open on load.",
        "effect: :fade grows the height and fades the content in; :scale also scales it up from 70%.",
        "variants: { expanded:, collapsed: } (opacity, scale, x, y, rotate, filter) and transition: (duration and ease, or " \
        "type: \"spring\" with stiffness and damping or bounce) take the original's motion values.",
        "title: takes markup (an icon beside the text); indicator: false drops the chevron, and " \
        "group-aria-expanded/accordion-trigger: turns the host's own."
      ].freeze

      # The required slot, stated statically so checks can flag it unrendered.
      REQUIRED_SLOTS = { item: "at least one item" }.freeze

      renders_many :items,
                   doc: "One section: value: (its open-state key), title: (the trigger's text) and a block " \
                        "of panel content; class: lands on the section.",
                   renders: lambda { |value:, title:, **attrs, &block|
                     sections << { value: value.to_s, title: title, attrs: attrs, body: block }
                     nil
                   }

      option :open, ActiveModel::Type::Value.new, doc: "The value of the section rendered open on load; " \
                                                       "none by default."
      option :effect, :symbol, default: :fade, doc: "How a panel enters and leaves: :fade (height and " \
                                                    "opacity) or :scale (height, opacity and scale)."
      option :variants, ActiveModel::Type::Value.new,
             doc: "The original's variants, { expanded: { opacity: 1, scale: 1 }, collapsed: { opacity: 0, scale: 0.7 } }: " \
                  "the content leaves for collapsed and comes back to its own style (opacity, scale, x, y, rotate, " \
                  "filter). Replaces effect:."
      option :transition, ActiveModel::Type::Value.new,
             doc: "The original's transition for the height and the content: { duration: 0.2, ease: \"easeInOut\" } or " \
                  "{ type: \"spring\", stiffness: 120, damping: 20 }; 0.2 s eased in and out when left out."
      option :indicator, :boolean, default: true, doc: "Shows Poetry's chevron; false for a trigger that draws its own."

      validates :effect, inclusion: { in: EFFECTS }
      validate :motion_shape

      part "motion-primitives-accordion", "The wrapper around Poetry's accordion; its data-effect picks " \
                                          "the panel motion",
           states: { "data-effect" => { condition: "always - the panel motion", values: %w[fade scale variants] },
                     "data-indicator" => "false when indicator: false hides the chevron" },
           vars: { "--motion-primitives-accordion-duration" => "the transition's length (a spring's settling time)",
                   "--motion-primitives-accordion-easing" => "the transition's timing function (a spring as linear())",
                   "--motion-primitives-accordion-delay" => "the transition's delay",
                   "--motion-primitives-accordion-opacity" => "collapsed opacity (variants:)",
                   "--motion-primitives-accordion-scale" => "collapsed scale (variants:)",
                   "--motion-primitives-accordion-translate" => "collapsed x and y (variants:)",
                   "--motion-primitives-accordion-rotate" => "collapsed rotation (variants:)",
                   "--motion-primitives-accordion-filter" => "collapsed filter (variants:)" }

      # Enforces at least one item.
      # @api private
      def before_render
        raise ArgumentError, "MotionPrimitivesAccordion requires at least one with_item" unless items?
      end

      # The root's attributes: the effect hook over the core default.
      def root_attributes
        attributes = super({ "data-effect" => variants.present? ? "variants" : effect.to_s,
                             "data-indicator" => (indicator ? nil : "false") }.compact)
        attributes["style"] = [ motion_style, attributes["style"] ].compact_blank.join("; ").presence
        attributes.compact
      end

      private

      # The section definitions in declaration order.
      def sections
        @sections ||= []
      end

      VAR = "--motion-primitives-accordion"
      # The collapsed look's keys this port reads; height is Poetry's.
      LOOKS = %w[opacity scale scaleX scaleY x y rotate filter height].freeze

      # The variants and transition as the custom properties the stylesheet reads.
      def motion_style
        vars = {}
        if transition.present?
          seconds, easing, delay = motion_timing(camelized(transition))
          vars.merge!("duration" => "#{seconds}s", "easing" => easing, "delay" => "#{delay}s")
        end
        if variants.present?
          look = { "opacity" => 0 }.merge(camelized(variants)["collapsed"] || {})
          scale = look["scale"] || 1
          vars["opacity"] = look["opacity"]
          vars["scale"] = "#{look.fetch("scaleX", scale)} #{look.fetch("scaleY", scale)}"
          vars["translate"] = "#{length(look["x"])} #{length(look["y"])}"
          vars["rotate"] = look["rotate"].is_a?(Numeric) ? "#{look["rotate"]}deg" : (look["rotate"] || "0deg")
          vars["filter"] = look["filter"] || "none"
        end
        vars.map { |name, value| "#{VAR}-#{name}: #{value}" }.join("; ").presence
      end

      def length(value) = value.is_a?(Numeric) ? "#{value}px" : (value || "0px")

      # The original's keys, given in either case: scale_x is scaleX.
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
          unless given && given.keys.all? { %w[expanded collapsed].include?(_1) } && given.values.all?(Hash) &&
                 given.values.flat_map(&:keys).all? { LOOKS.include?(_1) || _1 == "transition" }
            errors.add(:variants, "must be { expanded:, collapsed: } of #{LOOKS.join(", ")}")
          end
        end
        return if transition.nil?

        motion_timing(camelized(transition)) if transition.is_a?(Hash)
        errors.add(:transition, "must be a hash") unless transition.is_a?(Hash)
      rescue KeyError, NoMethodError
        errors.add(:transition, "takes duration and ease (#{MotionTiming::EASES.keys.join(", ")} or four numbers), " \
                                "or type: \"spring\" with stiffness, damping and mass or bounce and duration")
      end

      def motion_timing(transition) = MotionTiming.timing(transition)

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

      # The open value as the list Poetry's accordion takes.
      def open_values
        Array(open).first(1).map(&:to_s)
      end

      # Poetry's accordion, single and collapsible, with every section.
      def accordion
        bodies = sections.map { |section| section[:body] ? capture(&section[:body]) : "" }
        render(Poetry::Ui::Accordion::Component.new(type: :single, collapsible: true, open: open_values,
                                                     class: css(:accordion))) do |list|
          sections.each_with_index do |section, index|
            attrs = section[:attrs].dup
            list.with_item(value: section[:value], title: section[:title],
                           class: css(:item, class: attrs.delete(:class)), **attrs) { bodies[index] }
          end
        end
      end
    end
  end
end
